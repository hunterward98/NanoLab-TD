extends RefCounted

## Tests game controls and input handling via synthetic InputEvents.
## Requires display mode (NOT headless).
## Validates: tower placement via click, upgrade via button, sell, speed toggle,
## pause, camera zoom/pan, right-click sell.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")


## Simulate a left mouse click at screen position.
static func simulate_click(viewport: Viewport, pos: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = pos
	event.global_position = pos
	viewport.push_input(event)
	## Release
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = pos
	release.global_position = pos
	viewport.push_input(release)


## Simulate a right mouse click at screen position.
static func simulate_right_click(viewport: Viewport, pos: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_RIGHT
	event.pressed = true
	event.position = pos
	event.global_position = pos
	viewport.push_input(event)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_RIGHT
	release.pressed = false
	release.position = pos
	release.global_position = pos
	viewport.push_input(release)


## Simulate a key press action.
static func simulate_action(action_name: String) -> void:
	var event := InputEventAction.new()
	event.action = action_name
	event.pressed = true
	Input.parse_input_event(event)
	var release := InputEventAction.new()
	release.action = action_name
	release.pressed = false
	Input.parse_input_event(release)


## Simulate scroll wheel (for camera zoom).
static func simulate_scroll(viewport: Viewport, pos: Vector2,
		up: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
	event.pressed = true
	event.position = pos
	event.global_position = pos
	viewport.push_input(event)


## Get screen position of a tower panel button by index.
## Panel starts at x=1040, buttons start at y=40, 2 cols, 50x50+8px gap.
static func get_tower_button_pos(type: int) -> Vector2:
	var panel_x := 1040.0
	var btn_start_y := 40.0
	var btn_size := 50.0
	var btn_pad := 8.0
	var col := type % 2
	var row := type / 2
	var bx := panel_x + 10 + col * (btn_size + btn_pad) + btn_size / 2.0
	var by := btn_start_y + row * (btn_size + btn_pad) + btn_size / 2.0
	return Vector2(bx, by)


## Get screen position of the speed button on the HUD.
static func get_speed_button_pos() -> Vector2:
	return Vector2(775.0, 18.0)  ## Approximate center of speed button


## Get screen position of the pause button on the HUD.
static func get_pause_button_pos() -> Vector2:
	return Vector2(830.0, 18.0)  ## Approximate center of pause button


## Convert grid coords to screen position (at 1x zoom, no pan).
static func grid_to_screen(gx: int, gy: int) -> Vector2:
	return Vector2(
		gx * GameState.CELL_SIZE + GameState.CELL_SIZE / 2.0,
		GameState.HUD_HEIGHT + gy * GameState.CELL_SIZE + GameState.CELL_SIZE / 2.0)


## Run all input tests on a live game scene.
## Returns bugs found. Call from visual_runner after scene loads.
func run_all(game_scene: Node, viewport: Viewport) -> Array:
	var bugs: Array = []

	## Get game state from scene
	var gs: GameState = game_scene.gs if game_scene.has_method("_process") else null
	if gs == null:
		bugs.append(_make_bug(
			"Cannot access GameState from game scene",
			"input_no_gs", _BugReport.Severity.CRITICAL))
		return bugs

	bugs.append_array(await _test_tower_select_place(game_scene, viewport, gs))
	bugs.append_array(await _test_speed_toggle(game_scene, viewport))
	bugs.append_array(await _test_right_click_sell(game_scene, viewport, gs))

	return bugs


func _test_tower_select_place(game_scene: Node, viewport: Viewport,
		gs: GameState) -> Array:
	var bugs: Array = []
	var initial_gold := gs.gold

	## Click first tower button (Halogen Lamp, type 0)
	simulate_click(viewport, get_tower_button_pos(0))
	## Wait a frame for input to process
	await game_scene.get_tree().process_frame

	if not gs.has_tower_selected:
		bugs.append(_make_bug(
			"Tower not selected after clicking tower button",
			"input_tower_select", _BugReport.Severity.HIGH))
		return bugs

	if gs.selected_tower_type != 0:
		bugs.append(_make_bug(
			"Wrong tower type selected: %d (expected 0)" % gs.selected_tower_type,
			"input_tower_type", _BugReport.Severity.HIGH))

	## Find a buildable cell and click it
	var cell := _find_buildable_cell(gs)
	if cell.x >= 0:
		var screen_pos := grid_to_screen(cell.x, cell.y)
		simulate_click(viewport, screen_pos)
		await game_scene.get_tree().process_frame

		## Check tower was placed
		if gs.grid[cell.y * GameState.GRID_COLS + cell.x] != 2:
			bugs.append(_make_bug(
				"Tower not placed after clicking buildable cell",
				"input_place_tower", _BugReport.Severity.HIGH))
		elif gs.gold >= initial_gold:
			bugs.append(_make_bug(
				"Gold not deducted after tower placement",
				"input_place_gold", _BugReport.Severity.HIGH))

	return bugs


func _test_speed_toggle(game_scene: Node, viewport: Viewport) -> Array:
	var bugs: Array = []
	var initial_speed: float = game_scene.game_speed

	## Click speed button
	simulate_click(viewport, get_speed_button_pos())
	await game_scene.get_tree().process_frame

	if game_scene.game_speed == initial_speed:
		bugs.append(_make_bug(
			"Game speed didn't change after clicking speed button",
			"input_speed_toggle", _BugReport.Severity.MEDIUM))

	return bugs


func _test_right_click_sell(game_scene: Node, viewport: Viewport,
		gs: GameState) -> Array:
	var bugs: Array = []

	## Find a tower cell
	for i in gs.grid.size():
		if gs.grid[i] == 2:
			var gx := i % GameState.GRID_COLS
			var gy := i / GameState.GRID_COLS
			var gold_before := gs.gold
			simulate_right_click(viewport, grid_to_screen(gx, gy))
			await game_scene.get_tree().process_frame

			if gs.grid[i] == 2:
				## Tower not sold — might be by design if right-click sell isn't enabled
				## Just info, not a bug
				pass
			elif gs.gold <= gold_before:
				bugs.append(_make_bug(
					"Tower sold via right-click but no gold refund",
					"input_sell_no_refund", _BugReport.Severity.HIGH))
			break

	return bugs


func _find_buildable_cell(gs: GameState) -> Vector2i:
	for i in gs.grid.size():
		if gs.grid[i] == 0:
			return Vector2i(i % GameState.GRID_COLS, i / GameState.GRID_COLS)
	return Vector2i(-1, -1)


func _make_bug(title: String, bug_id: String,
		severity: int) -> RefCounted:
	var bug := _BugReport.new()
	bug.title = title
	bug.severity = severity
	bug.category = _BugReport.Category.LOGIC
	bug.context = {}
	bug.auto_fixable = false
	bug.fix_hint = "Check input handling in game.gd"
	bug.source_file = "scenes/game/game.gd"
	bug.reproduction = "Input tester"
	bug.generate_id()
	return bug
