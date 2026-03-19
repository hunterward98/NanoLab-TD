extends RefCounted

## Runtime state machine verification engine.
## Checks invariants, validates transitions, and reports violations.
## Integrates with the existing bug reporting system.

const _Model := preload("res://tools/autoplay/qa/state_machine_model.gd")
const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

## Previous state per layer for transition tracking
var _prev_phase: int = -1
var _prev_wave: int = -1
var _prev_enemy_states: Dictionary = {}  ## enemy_ref -> int
var _prev_tower_states: Dictionary = {}  ## tower_ref -> int

var _violations: Array = []  ## Array of BugReport
var _seen_ids: Dictionary = {}

## Coverage tracker reference (optional, set externally)
var coverage_tracker: RefCounted = null


func verify_frame(gs: GameState, level: int, wave: int, frame: int) -> void:
	var ctx := {"level": level, "wave": wave, "frame": frame}

	## --- Game Phase Layer ---
	var cur_phase: int = _Model.get_phase_state(gs)
	_check_transition(_Model.Layer.GAME_PHASE, _prev_phase, cur_phase, ctx)
	_check_invariants_phase(gs, ctx)
	_prev_phase = cur_phase

	## --- Wave Spawner Layer ---
	var cur_wave: int = _Model.get_wave_state(gs)
	_check_transition(_Model.Layer.WAVE_SPAWNER, _prev_wave, cur_wave, ctx)
	_check_invariants_wave(gs, ctx)
	_prev_wave = cur_wave

	## --- Enemy Entity Layer ---
	_check_enemies(gs, ctx)

	## --- Tower Entity Layer ---
	_check_towers(gs, ctx)


func _check_transition(layer: int, prev: int, cur: int,
		ctx: Dictionary) -> void:
	if prev < 0 or prev == cur:
		## First frame or no change — record for coverage only
		if coverage_tracker and cur >= 0:
			coverage_tracker.record_state(layer, cur)
		return

	## Record transition for coverage
	if coverage_tracker:
		coverage_tracker.record_transition(layer, prev, cur)
		coverage_tracker.record_state(layer, cur)

	## Check forbidden transitions first (CRITICAL)
	if _Model.is_forbidden_transition(layer, prev, cur):
		var from_name := _Model.get_state_name(layer, prev)
		var to_name := _Model.get_state_name(layer, cur)
		var layer_name: String = _Model.LAYER_NAMES[layer]
		_report(
			"Forbidden transition: %s %s->%s" % [layer_name, from_name, to_name],
			"forbidden_%s_%s_%s" % [layer_name.to_lower(), from_name.to_lower(),
				to_name.to_lower()],
			ctx, _BugReport.Severity.CRITICAL, _BugReport.Category.STATE_CORRUPTION,
			false, "Check %s state machine logic" % layer_name,
			"scripts/game/game_systems.gd")
		return

	## Check if transition is in the valid set
	if not _Model.is_valid_transition(layer, prev, cur):
		var from_name := _Model.get_state_name(layer, prev)
		var to_name := _Model.get_state_name(layer, cur)
		var layer_name: String = _Model.LAYER_NAMES[layer]
		_report(
			"Unknown transition: %s %s->%s" % [layer_name, from_name, to_name],
			"unknown_%s_%s_%s" % [layer_name.to_lower(), from_name.to_lower(),
				to_name.to_lower()],
			ctx, _BugReport.Severity.HIGH, _BugReport.Category.LOGIC,
			false, "Add transition to model or fix code path",
			"scripts/game/game_systems.gd")


func _check_invariants_phase(gs: GameState, ctx: Dictionary) -> void:
	var inv_bugs: Array = _Model.check_phase_invariants(gs, ctx)
	for bug_dict: Dictionary in inv_bugs:
		_report(bug_dict.title, bug_dict.bug_id, ctx,
			bug_dict.severity, bug_dict.category,
			false, "Phase invariant violation", "scripts/game/game_systems.gd")


func _check_invariants_wave(gs: GameState, ctx: Dictionary) -> void:
	var inv_bugs: Array = _Model.check_wave_invariants(gs, ctx)
	for bug_dict: Dictionary in inv_bugs:
		_report(bug_dict.title, bug_dict.bug_id, ctx,
			bug_dict.severity, bug_dict.category,
			false, "Wave invariant violation", "scripts/game/game_systems.gd")


func _check_enemies(gs: GameState, ctx: Dictionary) -> void:
	if not is_instance_valid(gs.enemy_container):
		return

	var current_states: Dictionary = {}
	for enemy in gs.get_enemies():
		if enemy.is_queued_for_deletion():
			continue
		var cur_state: int = _Model.get_enemy_state(enemy)
		var enemy_id: int = enemy.get_instance_id()
		current_states[enemy_id] = cur_state

		## Check transition
		if _prev_enemy_states.has(enemy_id):
			var prev_state: int = _prev_enemy_states[enemy_id]
			_check_transition(_Model.Layer.ENEMY, prev_state, cur_state, ctx)
		elif coverage_tracker:
			coverage_tracker.record_state(_Model.Layer.ENEMY, cur_state)

		## Check invariants
		var inv_bugs: Array = _Model.check_enemy_invariants(enemy, ctx)
		for bug_dict: Dictionary in inv_bugs:
			_report(bug_dict.title, bug_dict.bug_id, ctx,
				bug_dict.severity, bug_dict.category,
				false, "Enemy invariant violation",
				"scripts/entities/enemy.gd")

	_prev_enemy_states = current_states


func _check_towers(gs: GameState, ctx: Dictionary) -> void:
	if not is_instance_valid(gs.tower_container):
		return

	var current_states: Dictionary = {}
	for tower in gs.get_towers():
		if tower.is_queued_for_deletion():
			continue
		var cur_state: int = _Model.get_tower_state(tower, gs)
		var tower_id: int = tower.get_instance_id()
		current_states[tower_id] = cur_state

		## Check transition
		if _prev_tower_states.has(tower_id):
			var prev_state: int = _prev_tower_states[tower_id]
			_check_transition(_Model.Layer.TOWER, prev_state, cur_state, ctx)
		elif coverage_tracker:
			coverage_tracker.record_state(_Model.Layer.TOWER, cur_state)

		## Check invariants
		var inv_bugs: Array = _Model.check_tower_invariants(tower, gs, ctx)
		for bug_dict: Dictionary in inv_bugs:
			_report(bug_dict.title, bug_dict.bug_id, ctx,
				bug_dict.severity, bug_dict.category,
				false, "Tower invariant violation",
				"scripts/entities/tower.gd")

	_prev_tower_states = current_states


func _report(title: String, bug_id: String, ctx: Dictionary,
		severity: int, category: int, fixable: bool,
		hint: String, source: String) -> void:
	if _seen_ids.has(bug_id):
		return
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
	_prev_phase = -1
	_prev_wave = -1
	_prev_enemy_states.clear()
	_prev_tower_states.clear()


func get_summary() -> Dictionary:
	var by_severity: Dictionary = {}
	for bug in _violations:
		var sname: String = _BugReport.Severity.keys()[bug.severity]
		by_severity[sname] = by_severity.get(sname, 0) + 1
	return {
		"total": _violations.size(),
		"by_severity": by_severity,
	}
