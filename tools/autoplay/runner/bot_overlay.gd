extends CanvasLayer

## Full analysis overlay for visual bot playthrough.
## Shows: current action, candidate scores, coverage heatmap,
## threat matrix, decision timeline, and state machine indicators.

const _Model := preload("res://tools/autoplay/qa/state_machine_model.gd")
const _Helpers := preload("res://tools/autoplay/heuristic/heuristic_helpers.gd")

## Overlay detail level: 0=off, 1=minimal, 2=full
var detail_level: int = 2

## Data fed by visual_bot_runner
var current_action_text: String = ""
var current_reasoning: String = ""
var decision_timeline: Array[String] = []
var candidate_scores: Dictionary = {}  ## {Vector2i: float} grid pos -> score
var coverage_cells: Dictionary = {}  ## {Vector2i: float} grid pos -> coverage %
var threat_data: Dictionary = {}  ## {damage_category: {demand, supply}}
var game_scene: Node = null

## Drawing state
var _font: Font = null
const FONT_SIZE := 12
const PANEL_COLOR := Color(0, 0, 0, 0.7)
const TEXT_COLOR := Color(1, 1, 1, 0.9)
const DIM_TEXT := Color(0.7, 0.7, 0.7, 0.7)
const MAX_TIMELINE := 10


func _ready() -> void:
	layer = 50
	_font = ThemeDB.fallback_font
	var draw_node := Node2D.new()
	draw_node.name = "OverlayDraw"
	draw_node.draw.connect(_on_draw.bind(draw_node))
	add_child(draw_node)


func _process(_dt: float) -> void:
	if has_node("OverlayDraw"):
		get_node("OverlayDraw").queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
		detail_level = (detail_level + 1) % 3
		get_viewport().set_input_as_handled()


func add_decision(text: String) -> void:
	var timestamp := "%.1fs" % (Time.get_ticks_msec() / 1000.0)
	decision_timeline.push_front("[%s] %s" % [timestamp, text])
	if decision_timeline.size() > MAX_TIMELINE:
		decision_timeline.resize(MAX_TIMELINE)


func update_threat_analysis(gs: GameState) -> void:
	threat_data.clear()
	if gs == null or gs.wave_defs.is_empty():
		return
	var threats: Dictionary = _Helpers.analyze_remaining_threats(gs)
	var weakness_counts: Dictionary = threats.get("weakness_counts", {})
	for cat: int in weakness_counts:
		var cat_name: String = Enums.DamageCategory.keys()[cat] if cat < 7 else "?"
		threat_data[cat_name] = {
			"demand": weakness_counts[cat],
			"supply": _count_towers_of_category(gs, cat),
		}


func update_coverage_heatmap(gs: GameState) -> void:
	coverage_cells.clear()
	if gs == null:
		return
	for tower in gs.get_towers():
		if tower.is_queued_for_deletion():
			continue
		var tdef: TowerDef = GameData.get_tower_tier_def(
			tower.tower_type, tower.tier)
		if tdef == null:
			continue
		var range_px: float = tdef.range_radius
		var range_cells: int = ceili(range_px / GameState.CELL_SIZE)
		for dy in range(-range_cells, range_cells + 1):
			for dx in range(-range_cells, range_cells + 1):
				var cx: int = tower.grid_x + dx
				var cy: int = tower.grid_y + dy
				if not GameState.grid_in_bounds(cx, cy):
					continue
				var dist: float = Vector2(dx, dy).length() * GameState.CELL_SIZE
				if dist <= range_px:
					var key := Vector2i(cx, cy)
					coverage_cells[key] = coverage_cells.get(key, 0.0) + 1.0


func _on_draw(draw_node: Node2D) -> void:
	if detail_level == 0:
		return
	_draw_action_panel(draw_node)
	if detail_level >= 2:
		_draw_timeline(draw_node)
		_draw_threat_matrix(draw_node)
		_draw_state_badges(draw_node)
		_draw_coverage_overlay(draw_node)
		_draw_candidate_scores(draw_node)


func _draw_action_panel(d: Node2D) -> void:
	## Top-left: current action
	var panel_rect := Rect2(4, 44, 300, 40)
	d.draw_rect(panel_rect, PANEL_COLOR)
	var text := current_action_text if current_action_text else "(idle)"
	d.draw_string(_font, Vector2(8, 60), text, HORIZONTAL_ALIGNMENT_LEFT,
		290, FONT_SIZE, TEXT_COLOR)
	if current_reasoning and detail_level >= 2:
		d.draw_string(_font, Vector2(8, 76), current_reasoning,
			HORIZONTAL_ALIGNMENT_LEFT, 290, FONT_SIZE - 2, DIM_TEXT)


func _draw_timeline(d: Node2D) -> void:
	if decision_timeline.is_empty():
		return
	var x := 4.0
	var y := 90.0
	var h: float = 14.0 * mini(decision_timeline.size(), 8) + 8
	d.draw_rect(Rect2(x, y, 300, h), PANEL_COLOR)
	for i in mini(decision_timeline.size(), 8):
		var alpha: float = 1.0 - float(i) * 0.1
		var color := Color(TEXT_COLOR, alpha)
		d.draw_string(_font, Vector2(x + 4, y + 14 + i * 14),
			decision_timeline[i], HORIZONTAL_ALIGNMENT_LEFT,
			290, FONT_SIZE - 2, color)


func _draw_threat_matrix(d: Node2D) -> void:
	if threat_data.is_empty():
		return
	## Bottom-left panel
	var x := 4.0
	var y := 620.0
	var row_h := 14.0
	var h: float = row_h * (threat_data.size() + 1) + 8
	y = 720.0 - h - 4
	d.draw_rect(Rect2(x, y, 200, h), PANEL_COLOR)
	d.draw_string(_font, Vector2(x + 4, y + 14), "Threat Matrix",
		HORIZONTAL_ALIGNMENT_LEFT, 190, FONT_SIZE, TEXT_COLOR)
	var row := 1
	for cat_name: String in threat_data:
		var data: Dictionary = threat_data[cat_name]
		var demand: int = data.demand
		var supply: int = data.supply
		var color := Color.GREEN if supply >= demand else Color.RED
		var line := "%s: need=%d have=%d" % [cat_name, demand, supply]
		d.draw_string(_font, Vector2(x + 4, y + 14 + row * row_h),
			line, HORIZONTAL_ALIGNMENT_LEFT, 190, FONT_SIZE - 2, color)
		row += 1


func _draw_state_badges(d: Node2D) -> void:
	if game_scene == null:
		return
	var gs: GameState = game_scene.gs
	if gs == null:
		return
	## Right side, below tower panel area
	var x := 1044.0
	var y := 600.0
	d.draw_rect(Rect2(x, y, 232, 116), PANEL_COLOR)
	d.draw_string(_font, Vector2(x + 4, y + 14), "State Machine",
		HORIZONTAL_ALIGNMENT_LEFT, 228, FONT_SIZE, TEXT_COLOR)

	var phase_name: String = _Model.PHASE_STATE_NAMES[gs.phase] \
		if gs.phase < _Model.PHASE_STATE_NAMES.size() else "?"
	var wave_state: int = _Model.get_wave_state(gs)
	var wave_name: String = _Model.WAVE_STATE_NAMES[wave_state] \
		if wave_state < _Model.WAVE_STATE_NAMES.size() else "?"

	var badges: Array[String] = [
		"Phase: %s" % phase_name,
		"Wave: %s" % wave_name,
		"Enemies: %d" % gs.enemies_alive,
		"Towers: %d" % gs.get_towers().size(),
		"Gold: %d" % gs.gold,
		"Lives: %d/%d" % [gs.lives, gs.lives_max],
	]
	for i in badges.size():
		d.draw_string(_font, Vector2(x + 4, y + 28 + i * 14),
			badges[i], HORIZONTAL_ALIGNMENT_LEFT, 228, FONT_SIZE - 2, DIM_TEXT)


func _draw_coverage_overlay(d: Node2D) -> void:
	if coverage_cells.is_empty():
		return
	for key: Vector2i in coverage_cells:
		var count: float = coverage_cells[key]
		var alpha: float = clampf(count * 0.15, 0.05, 0.5)
		var color := Color(0.2, 0.8, 0.2, alpha)
		var rect := GameState.grid_cell_rect(key.x, key.y)
		d.draw_rect(rect, color)


func _draw_candidate_scores(d: Node2D) -> void:
	if candidate_scores.is_empty():
		return
	## Find max score for normalization
	var max_score: float = 0.01
	for key: Vector2i in candidate_scores:
		max_score = maxf(max_score, candidate_scores[key])

	for key: Vector2i in candidate_scores:
		var score: float = candidate_scores[key]
		var norm: float = score / max_score
		var color := Color(1.0 - norm, norm, 0.0, 0.6)
		var center := GameState.grid_to_world(key.x, key.y)
		d.draw_circle(center, 6.0, color)


func _count_towers_of_category(gs: GameState, category: int) -> int:
	var count := 0
	for tower in gs.get_towers():
		if tower.is_queued_for_deletion():
			continue
		var tdef: TowerDef = GameData.get_tower_tier_def(
			tower.tower_type, tower.tier)
		if tdef and tdef.dmg_cat == category:
			count += 1
	return count
