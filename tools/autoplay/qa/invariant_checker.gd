extends RefCounted

## Per-frame state integrity assertions for automated QA.
## Checks logic invariants, state corruption, and performance bounds.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

var _violations: Array = []  ## Array of BugReport
var _seen_ids: Dictionary = {}  ## Dedup within a single run
var _slow_frame_streak: int = 0
const SLOW_FRAME_THRESHOLD := 10


func check(gs: GameState, level: int, wave: int, frame: int) -> void:
	var ctx := {"level": level, "wave": wave, "frame": frame}

	## --- Logic Invariants ---
	_assert_gte(gs.gold, 0, "Negative gold: %d" % gs.gold,
		"gold", ctx, _BugReport.Severity.HIGH, _BugReport.Category.LOGIC,
		true, "Add gs.gold = maxi(gs.gold, 0) guard after gold deduction",
		"scripts/game/tower_actions.gd")

	_assert_gte(gs.lives, 0, "Negative lives: %d" % gs.lives,
		"lives", ctx, _BugReport.Severity.HIGH, _BugReport.Category.LOGIC,
		true, "Add gs.lives = maxi(gs.lives, 0) guard",
		"scripts/game/game_systems.gd")

	_assert_gte(int(gs.battery), 0, "Negative battery: %.2f" % gs.battery,
		"battery_neg", ctx, _BugReport.Severity.MEDIUM, _BugReport.Category.LOGIC,
		true, "Add gs.battery = maxf(gs.battery, 0.0) clamp",
		"scripts/game/game_systems.gd")

	if gs.battery > gs.battery_max + 1.0:
		_report("Battery exceeds max: %.1f > %.1f" % [gs.battery, gs.battery_max],
			"battery_over", ctx, _BugReport.Severity.MEDIUM,
			_BugReport.Category.LOGIC, true,
			"Clamp battery to battery_max after generation",
			"scripts/game/game_systems.gd")

	_assert_gte(gs.enemies_alive, 0, "Negative enemies_alive: %d" % gs.enemies_alive,
		"enemies_alive_neg", ctx, _BugReport.Severity.HIGH,
		_BugReport.Category.STATE_CORRUPTION, true,
		"Audit death_update and breach decrement",
		"scripts/game/game_systems.gd")

	## Entity count sync (exclude nodes pending queue_free)
	if is_instance_valid(gs.enemy_container):
		var actual := 0
		for child in gs.enemy_container.get_children():
			if not child.is_queued_for_deletion():
				actual += 1
		if gs.enemies_alive != actual:
			_report("enemies_alive desync: tracked=%d actual=%d" % [
				gs.enemies_alive, actual],
				"enemy_count_sync", ctx, _BugReport.Severity.CRITICAL,
				_BugReport.Category.STATE_CORRUPTION, true,
				"Ensure all enemy removal paths decrement enemies_alive",
				"scripts/game/game_systems.gd")

	## Wave bounds
	if gs.current_wave > gs.wave_defs.size():
		_report("current_wave %d exceeds wave_defs size %d" % [
			gs.current_wave, gs.wave_defs.size()],
			"wave_overflow", ctx, _BugReport.Severity.HIGH,
			_BugReport.Category.LOGIC, true,
			"Clamp current_wave to wave_defs.size()",
			"scripts/game/game_systems.gd")

	## --- Entity Checks ---
	if is_instance_valid(gs.enemy_container):
		for enemy in gs.get_enemies():
			if not enemy.is_queued_for_deletion():
				_check_enemy(enemy, gs, ctx)

	## --- Grid Integrity ---
	_check_grid(gs, ctx)

	## --- Performance ---
	## (slow frame tracking is done in sim_harness, just check entity count)
	if is_instance_valid(gs.enemy_container):
		if gs.enemy_container.get_child_count() > 500:
			_report("Entity explosion: %d enemies" % gs.enemy_container.get_child_count(),
				"entity_explosion", ctx, _BugReport.Severity.HIGH,
				_BugReport.Category.PERFORMANCE, false,
				"Check spawn-on-death chains for infinite loops",
				"scripts/game/game_systems.gd")


func _check_enemy(enemy: Node2D, gs: GameState, ctx: Dictionary) -> void:
	## Zombie check (HP <= 0 but not removed)
	if enemy.current_hp <= 0:
		_report("Zombie enemy: hp=%.1f type=%d" % [enemy.current_hp, enemy.enemy_type],
			"zombie_enemy", ctx, _BugReport.Severity.HIGH,
			_BugReport.Category.LOGIC, true,
			"Ensure death_update processes all dead enemies",
			"scripts/game/game_systems.gd")

	## Path overrun
	if enemy.path_index >= 0 and enemy.path_index < gs.paths.size():
		var path: Dictionary = gs.paths[enemy.path_index]
		if enemy.waypoint_index > path.waypoints.size():
			_report("Enemy path overrun: wp=%d max=%d" % [
				enemy.waypoint_index, path.waypoints.size()],
				"path_overrun", ctx, _BugReport.Severity.MEDIUM,
				_BugReport.Category.LOGIC, true,
				"Clamp waypoint_index to waypoints.size()",
				"scripts/game/game_systems.gd")

	## Status timer underflow
	var s: Dictionary = enemy.status
	var timer_keys: Array[String] = ["slow_timer", "mark_timer", "sterilize_timer",
		"catalyze_timer", "freeze_timer", "armor_reduce_timer", "dot_timer"]
	for key: String in timer_keys:
		if s.get(key, 0.0) < -0.1:
			_report("Status timer underflow: %s=%.3f" % [key, s[key]],
				"timer_underflow_" + key, ctx, _BugReport.Severity.LOW,
				_BugReport.Category.LOGIC, true,
				"Add maxf(%s, 0.0) in status_update" % key,
				"scripts/game/game_systems.gd")

	## Orphaned DOT
	if s.get("dot_damage", 0.0) > 0 and s.get("dot_timer", 0.0) <= 0:
		_report("Orphaned DOT: damage=%.1f timer=%.3f" % [s.dot_damage, s.get("dot_timer", 0.0)],
			"orphaned_dot", ctx, _BugReport.Severity.LOW,
			_BugReport.Category.LOGIC, true,
			"Clear dot_damage when dot_timer expires in _decay_dot",
			"scripts/game/game_systems.gd")


func _check_grid(gs: GameState, ctx: Dictionary) -> void:
	## Grid size
	var expected := GameState.GRID_COLS * GameState.GRID_ROWS
	if gs.grid.size() != expected:
		_report("Grid size mismatch: %d != %d" % [gs.grid.size(), expected],
			"grid_size", ctx, _BugReport.Severity.CRITICAL,
			_BugReport.Category.STATE_CORRUPTION, false,
			"Grid was not initialized correctly", "scripts/game/game_state.gd")
		return

	## Grid value range and tower sync
	var tower_cells: Dictionary = {}
	for tower in gs.get_towers():
		if tower.is_queued_for_deletion():
			continue
		var key: int = tower.grid_y * GameState.GRID_COLS + tower.grid_x
		if tower_cells.has(key):
			_report("Duplicate tower at (%d,%d)" % [tower.grid_x, tower.grid_y],
				"dup_tower", ctx, _BugReport.Severity.CRITICAL,
				_BugReport.Category.STATE_CORRUPTION, false,
				"Check tower placement logic", "scripts/game/tower_actions.gd")
		tower_cells[key] = true
		## Double-wide towers occupy two cells
		var tdef: TowerDef = GameData.get_tower_def(tower.tower_type)
		if tdef and tdef.double_wide:
			var key2: int = tower.grid_y * GameState.GRID_COLS + tower.grid_x + 1
			tower_cells[key2] = true

	for i in gs.grid.size():
		var val: int = gs.grid[i]
		if val < 0 or val > 3:
			_report("Invalid grid value %d at index %d" % [val, i],
				"grid_invalid", ctx, _BugReport.Severity.CRITICAL,
				_BugReport.Category.STATE_CORRUPTION, false,
				"Grid cell set to invalid value", "scripts/game/game_state.gd")
		## Grid says tower but no tower node there
		if val == 2 and not tower_cells.has(i):
			_report("Grid/tower desync: cell %d is 2 but no tower" % i,
				"grid_tower_desync", ctx, _BugReport.Severity.HIGH,
				_BugReport.Category.STATE_CORRUPTION, true,
				"sell_tower may not be resetting grid cell",
				"scripts/game/tower_actions.gd")


func _assert_gte(value: int, minimum: int, msg: String, bug_id: String,
		ctx: Dictionary, severity: int, category: int,
		fixable: bool, hint: String, source: String) -> void:
	if value < minimum:
		_report(msg, bug_id, ctx, severity, category, fixable, hint, source)


func _report(title: String, bug_id: String, ctx: Dictionary,
		severity: int, category: int, fixable: bool,
		hint: String, source: String) -> void:
	if _seen_ids.has(bug_id):
		return  ## Only report once per run
	_seen_ids[bug_id] = true

	var bug := _BugReport.new()
	bug.title = title
	bug.severity = severity
	bug.category = category
	bug.context = ctx.duplicate()
	bug.auto_fixable = fixable
	bug.fix_hint = hint
	bug.source_file = source
	bug.reproduction = "Level %d, Wave %d, Frame %d" % [
		ctx.get("level", 0), ctx.get("wave", 0), ctx.get("frame", 0)]
	bug.generate_id()
	_violations.append(bug)


func get_violations() -> Array:
	return _violations


func get_violations_dicts() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for bug in _violations:
		result.append(bug.to_dict())
	return result


func reset() -> void:
	_violations.clear()
	_seen_ids.clear()
