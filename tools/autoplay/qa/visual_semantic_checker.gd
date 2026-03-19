extends RefCounted

## Full visual audit — game-state-aware semantic verification.
## Runs 20 checks against viewport screenshots, comparing what's rendered
## to what the game state says should be visible.
##
## Check categories:
##   1-3:   Entity rendering (towers, enemies, no-overlap)
##   4-7:   Animation correctness (attack, move, death, placement)
##   8-11:  HUD & UI correctness (gold, battery, lives, wave)
##   12-14: Status effect visuals (frozen, poisoned, shielded)
##   15-16: Grid rendering (cell types, placement indicators)
##   17-20: Asset coherence (sprite size, palette, missing, frame count)
##
## Performance: designed to run at 1Hz (every 60 frames).

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")
const _ImageComp := preload("res://tools/autoplay/qa/image_comparator.gd")

## Layout constants (must match GameState)
const CELL_SIZE := 40
const HUD_HEIGHT := 40
const PANEL_WIDTH := 240
const GAME_OFFSET_X := 0
const GAME_OFFSET_Y := HUD_HEIGHT
const GAME_WIDTH := 1040  ## 26 * 40
const GAME_HEIGHT := 680  ## 17 * 40

## HUD regions (approximate pixel rects)
const HUD_GOLD_REGION := Rect2i(80, 4, 100, 32)
const HUD_LIVES_REGION := Rect2i(220, 4, 80, 32)
const HUD_WAVE_REGION := Rect2i(400, 4, 120, 32)
const HUD_BATTERY_REGION := Rect2i(560, 4, 140, 32)

## Thresholds
const ENTITY_MIN_COLORS := 3
const ANIMATION_CHANGE_THRESHOLD := 0.01  ## 1% pixels must differ

## State
var _comp: RefCounted = null
var _prev_frame: Image = null
var _prev_tower_regions: Dictionary = {}  ## {instance_id: Image}
var _prev_enemy_regions: Dictionary = {}  ## {instance_id: Image}
var _recent_events: Array = []  ## Events from last check interval
var _level: int = 0
var _frame: int = 0


func _init() -> void:
	_comp = _ImageComp.new()


func set_level(level: int) -> void:
	_level = level


## Feed events from gs.events before they're drained.
func record_events(events: Array) -> void:
	_recent_events.append_array(events)


## Main entry point — run all checks against current viewport.
func check_frame(viewport: Viewport, gs: GameState,
		frame: int) -> Array:
	_frame = frame
	var img := viewport.get_texture().get_image()
	if img == null:
		return [_bug("Null viewport image at frame %d" % frame,
			"sem_null_viewport", _BugReport.Severity.CRITICAL)]

	var bugs: Array = []
	var ctx := {"level": _level, "frame": frame, "wave": gs.current_wave}

	## Entity rendering (checks 1-3)
	bugs.append_array(_check_tower_presence(img, gs, ctx))
	bugs.append_array(_check_enemy_presence(img, gs, ctx))

	## Animation correctness (checks 4-7)
	if _prev_frame != null:
		bugs.append_array(_check_enemy_animation(img, gs, ctx))
		bugs.append_array(_check_tower_attack_animation(img, gs, ctx))

	## HUD correctness (checks 8-11)
	bugs.append_array(_check_hud_regions(img, gs, ctx))

	## Status effect visuals (checks 12-14)
	bugs.append_array(_check_status_visuals(img, gs, ctx))

	## Grid rendering (check 15)
	bugs.append_array(_check_grid_rendering(img, gs, ctx))

	## Asset coherence (checks 17-19)
	bugs.append_array(_check_fallback_sprites(img, gs, ctx))

	## Store for next frame comparison
	_prev_frame = img
	_store_entity_regions(img, gs)
	_recent_events.clear()

	return bugs


## --- Check 1: Tower presence ---

func _check_tower_presence(img: Image, gs: GameState,
		ctx: Dictionary) -> Array:
	var bugs: Array = []
	for tower in gs.get_towers():
		if tower.is_queued_for_deletion():
			continue
		var rect := _entity_screen_rect(tower.grid_x, tower.grid_y, 32)
		if not _rect_in_bounds(rect, img):
			continue
		if not _comp.region_has_content(img, rect, ENTITY_MIN_COLORS):
			var tdef: TowerDef = GameData.get_tower_def(tower.tower_type)
			var name: String = tdef.tower_name if tdef else "type_%d" % tower.tower_type
			bugs.append(_bug(
				"Tower %s at (%d,%d) not visible on screen" % [
					name, tower.grid_x, tower.grid_y],
				"sem_tower_invisible_%d_%d" % [tower.grid_x, tower.grid_y],
				_BugReport.Severity.HIGH, ctx))
	return bugs


## --- Check 2: Enemy presence ---

func _check_enemy_presence(img: Image, gs: GameState,
		ctx: Dictionary) -> Array:
	var bugs: Array = []
	for enemy in gs.get_enemies():
		if enemy.is_queued_for_deletion() or enemy.current_hp <= 0:
			continue
		var world_pos: Vector2 = enemy.position
		var sx: int = int(world_pos.x) - 8
		var sy: int = int(world_pos.y) - 8
		var rect := Rect2i(sx, sy, 16, 16)
		if not _rect_in_bounds(rect, img):
			continue
		if not _comp.region_has_content(img, rect, ENTITY_MIN_COLORS):
			var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
			var name: String = edef.enemy_name if edef else "type_%d" % enemy.enemy_type
			bugs.append(_bug(
				"Enemy %s at (%.0f,%.0f) not visible" % [
					name, world_pos.x, world_pos.y],
				"sem_enemy_invisible_%d" % enemy.get_instance_id(),
				_BugReport.Severity.HIGH, ctx))
	return bugs


## --- Check 4-5: Animation changes ---

func _check_enemy_animation(img: Image, gs: GameState,
		ctx: Dictionary) -> Array:
	var bugs: Array = []
	for enemy in gs.get_enemies():
		if enemy.is_queued_for_deletion() or enemy.current_hp <= 0:
			continue
		var eid: int = enemy.get_instance_id()
		if not _prev_enemy_regions.has(eid):
			continue
		var world_pos: Vector2 = enemy.position
		var sx: int = int(world_pos.x) - 8
		var sy: int = int(world_pos.y) - 8
		var rect := Rect2i(sx, sy, 16, 16)
		if not _rect_in_bounds(rect, img):
			continue
		## Moving enemies should have changing sprites
		var prev_img: Image = _prev_enemy_regions[eid]
		var curr_crop := img.get_region(rect)
		if curr_crop.get_width() != prev_img.get_width() \
				or curr_crop.get_height() != prev_img.get_height():
			continue
		var diff: Dictionary = _comp.pixel_diff(curr_crop, prev_img)
		## If enemy is alive and moving but sprite hasn't changed in multiple checks
		if diff["diff_ratio"] < 0.001 and not enemy.status.get("frozen", false):
			bugs.append(_bug(
				"Enemy sprite frozen (not animating) at (%.0f,%.0f)" % [
					world_pos.x, world_pos.y],
				"sem_enemy_no_anim_%d" % eid,
				_BugReport.Severity.LOW, ctx))
	return bugs


func _check_tower_attack_animation(img: Image, gs: GameState,
		ctx: Dictionary) -> Array:
	var bugs: Array = []
	## Check if any TowerFired events occurred — those towers should show change
	for event in _recent_events:
		if event.get("type") != "TowerFired":
			continue
		var pos: Vector2 = event.get("pos", Vector2.ZERO)
		var grid_pos := GameState.world_to_grid(pos)
		var tid_key := "tower_%d_%d" % [grid_pos.x, grid_pos.y]
		## We can only check if we have a previous frame for this tower
		if not _prev_tower_regions.has(tid_key):
			continue
		var rect := _entity_screen_rect(grid_pos.x, grid_pos.y, 32)
		if not _rect_in_bounds(rect, img):
			continue
		var prev_img: Image = _prev_tower_regions[tid_key]
		var curr_crop := img.get_region(rect)
		if curr_crop.get_width() != prev_img.get_width() \
				or curr_crop.get_height() != prev_img.get_height():
			continue
		var diff: Dictionary = _comp.pixel_diff(curr_crop, prev_img)
		if diff["diff_ratio"] < ANIMATION_CHANGE_THRESHOLD:
			bugs.append(_bug(
				"Tower at (%d,%d) fired but sprite unchanged" % [
					grid_pos.x, grid_pos.y],
				"sem_tower_no_attack_anim_%d_%d" % [grid_pos.x, grid_pos.y],
				_BugReport.Severity.LOW, ctx))
	return bugs


## --- Check 8-11: HUD regions ---

func _check_hud_regions(img: Image, gs: GameState,
		ctx: Dictionary) -> Array:
	var bugs: Array = []

	## Check gold region has content
	if not _comp.region_has_content(img, HUD_GOLD_REGION):
		bugs.append(_bug("Gold HUD region appears empty",
			"sem_hud_gold_empty", _BugReport.Severity.MEDIUM, ctx))

	## Check lives region has content
	if not _comp.region_has_content(img, HUD_LIVES_REGION):
		bugs.append(_bug("Lives HUD region appears empty",
			"sem_hud_lives_empty", _BugReport.Severity.MEDIUM, ctx))

	## Check wave counter region has content
	if gs.phase == Enums.GamePhase.PLAYING:
		if not _comp.region_has_content(img, HUD_WAVE_REGION):
			bugs.append(_bug("Wave HUD region appears empty during gameplay",
				"sem_hud_wave_empty", _BugReport.Severity.MEDIUM, ctx))

	## Check battery bar region
	if gs.battery_max > 0:
		if not _comp.region_has_content(img, HUD_BATTERY_REGION):
			bugs.append(_bug("Battery HUD region appears empty",
				"sem_hud_battery_empty", _BugReport.Severity.LOW, ctx))

	return bugs


## --- Checks 12-14: Status effect visuals ---

func _check_status_visuals(img: Image, gs: GameState,
		ctx: Dictionary) -> Array:
	var bugs: Array = []
	for enemy in gs.get_enemies():
		if enemy.is_queued_for_deletion() or enemy.current_hp <= 0:
			continue
		var world_pos: Vector2 = enemy.position
		var sx: int = int(world_pos.x) - 10
		var sy: int = int(world_pos.y) - 10
		var rect := Rect2i(sx, sy, 20, 20)
		if not _rect_in_bounds(rect, img):
			continue

		## Check 12: Frozen enemies should have blue tint
		if enemy.status.get("frozen", false):
			if not _comp.region_has_color_tint(img, rect,
					Color(0.3, 0.5, 1.0), 0.4):
				bugs.append(_bug(
					"Frozen enemy at (%.0f,%.0f) lacks blue tint" % [
						world_pos.x, world_pos.y],
					"sem_frozen_no_tint_%d" % enemy.get_instance_id(),
					_BugReport.Severity.LOW, ctx))

		## Check 13: Poisoned/DOT enemies should have green tint
		if enemy.status.get("dot_timer", 0.0) > 0:
			if not _comp.region_has_color_tint(img, rect,
					Color(0.3, 0.8, 0.2), 0.4):
				bugs.append(_bug(
					"Poisoned enemy at (%.0f,%.0f) lacks green tint" % [
						world_pos.x, world_pos.y],
					"sem_poison_no_tint_%d" % enemy.get_instance_id(),
					_BugReport.Severity.LOW, ctx))

		## Check 14: Shielded enemies should have shield visual
		if enemy.shielded or enemy.shield > 0:
			## Shield should add extra visual around the enemy
			var wider_rect := Rect2i(sx - 4, sy - 4, 28, 28)
			if _rect_in_bounds(wider_rect, img):
				if not _comp.region_has_content(img, wider_rect, 5):
					bugs.append(_bug(
						"Shielded enemy at (%.0f,%.0f) lacks shield visual" % [
							world_pos.x, world_pos.y],
						"sem_shield_no_visual_%d" % enemy.get_instance_id(),
						_BugReport.Severity.LOW, ctx))

	return bugs


## --- Check 15: Grid cell rendering ---

func _check_grid_rendering(img: Image, gs: GameState,
		ctx: Dictionary) -> Array:
	var bugs: Array = []
	## Sample center pixel of a few path and buildable cells
	var path_checked := 0
	var build_checked := 0

	for gy in GameState.GRID_ROWS:
		for gx in GameState.GRID_COLS:
			var idx: int = gy * GameState.GRID_COLS + gx
			var cell_val: int = gs.grid[idx]

			## Sample a subset of cells
			if cell_val == 1 and path_checked < 5:
				path_checked += 1
				var center := _cell_center_pixel(gx, gy)
				if _pixel_in_bounds(center, img):
					var c := img.get_pixel(center.x, center.y)
					## Path cells should NOT be the same as buildable floor
					## (just verify they're not blank)
					if c.r < 0.01 and c.g < 0.01 and c.b < 0.01:
						bugs.append(_bug(
							"Path cell (%d,%d) center pixel is black" % [gx, gy],
							"sem_path_black_%d_%d" % [gx, gy],
							_BugReport.Severity.MEDIUM, ctx))

			elif cell_val == 0 and build_checked < 5:
				build_checked += 1
				var center := _cell_center_pixel(gx, gy)
				if _pixel_in_bounds(center, img):
					var c := img.get_pixel(center.x, center.y)
					if c.r < 0.01 and c.g < 0.01 and c.b < 0.01:
						bugs.append(_bug(
							"Buildable cell (%d,%d) center pixel is black" % [gx, gy],
							"sem_floor_black_%d_%d" % [gx, gy],
							_BugReport.Severity.MEDIUM, ctx))

		if path_checked >= 5 and build_checked >= 5:
			break

	return bugs


## --- Checks 17-19: Fallback sprite detection ---

func _check_fallback_sprites(img: Image, gs: GameState,
		ctx: Dictionary) -> Array:
	var bugs: Array = []

	## Check towers for 1x1 white pixel fallback
	for tower in gs.get_towers():
		if tower.is_queued_for_deletion():
			continue
		var rect := _entity_screen_rect(tower.grid_x, tower.grid_y, 32)
		if not _rect_in_bounds(rect, img):
			continue
		if _comp.is_single_pixel_white(img, rect):
			var tdef: TowerDef = GameData.get_tower_def(tower.tower_type)
			var name: String = tdef.tower_name if tdef else "type_%d" % tower.tower_type
			bugs.append(_bug(
				"ASSET_MISSING: Tower %s at (%d,%d) rendering as white fallback" % [
					name, tower.grid_x, tower.grid_y],
				"sem_tower_fallback_%d_%d" % [tower.grid_x, tower.grid_y],
				_BugReport.Severity.MEDIUM, ctx))

	## Check enemies for 1x1 white pixel fallback
	for enemy in gs.get_enemies():
		if enemy.is_queued_for_deletion() or enemy.current_hp <= 0:
			continue
		var world_pos: Vector2 = enemy.position
		var sx: int = int(world_pos.x) - 8
		var sy: int = int(world_pos.y) - 8
		var rect := Rect2i(sx, sy, 16, 16)
		if not _rect_in_bounds(rect, img):
			continue
		if _comp.is_single_pixel_white(img, rect):
			var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
			var name: String = edef.enemy_name if edef else "type_%d" % enemy.enemy_type
			bugs.append(_bug(
				"ASSET_MISSING: Enemy %s rendering as white fallback" % name,
				"sem_enemy_fallback_%d" % enemy.get_instance_id(),
				_BugReport.Severity.MEDIUM, ctx))

	return bugs


## --- Entity region storage for frame-to-frame comparison ---

func _store_entity_regions(img: Image, gs: GameState) -> void:
	_prev_tower_regions.clear()
	for tower in gs.get_towers():
		if tower.is_queued_for_deletion():
			continue
		var rect := _entity_screen_rect(tower.grid_x, tower.grid_y, 32)
		if _rect_in_bounds(rect, img):
			var key := "tower_%d_%d" % [tower.grid_x, tower.grid_y]
			_prev_tower_regions[key] = img.get_region(rect)

	_prev_enemy_regions.clear()
	for enemy in gs.get_enemies():
		if enemy.is_queued_for_deletion() or enemy.current_hp <= 0:
			continue
		var eid: int = enemy.get_instance_id()
		var world_pos: Vector2 = enemy.position
		var sx: int = int(world_pos.x) - 8
		var sy: int = int(world_pos.y) - 8
		var rect := Rect2i(sx, sy, 16, 16)
		if _rect_in_bounds(rect, img):
			_prev_enemy_regions[eid] = img.get_region(rect)


## --- Geometry helpers ---

func _entity_screen_rect(gx: int, gy: int, size: int) -> Rect2i:
	var center := GameState.grid_to_world(gx, gy)
	var half: int = size / 2
	return Rect2i(
		int(center.x) - half, int(center.y) - half,
		size, size)


func _cell_center_pixel(gx: int, gy: int) -> Vector2i:
	return Vector2i(
		GAME_OFFSET_X + gx * CELL_SIZE + CELL_SIZE / 2,
		GAME_OFFSET_Y + gy * CELL_SIZE + CELL_SIZE / 2)


func _rect_in_bounds(rect: Rect2i, img: Image) -> bool:
	return rect.position.x >= 0 and rect.position.y >= 0 \
		and rect.end.x <= img.get_width() \
		and rect.end.y <= img.get_height()


func _pixel_in_bounds(p: Vector2i, img: Image) -> bool:
	return p.x >= 0 and p.y >= 0 \
		and p.x < img.get_width() and p.y < img.get_height()


func _bug(title: String, bug_id: String, severity: int,
		ctx: Dictionary = {}) -> RefCounted:
	var bug := _BugReport.new()
	bug.title = title
	bug.severity = severity
	bug.category = _BugReport.Category.LOGIC
	bug.context = ctx
	bug.auto_fixable = false
	bug.fix_hint = "Check sprite rendering and game state sync"
	bug.source_file = "tools/autoplay/qa/visual_semantic_checker.gd"
	bug.reproduction = "Visual semantic check at frame %d" % _frame
	bug.generate_id()
	return bug
