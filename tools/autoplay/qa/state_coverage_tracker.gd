extends RefCounted

## Tracks state machine coverage across bot runs.
## Records which states have been visited and which transitions exercised.
## Persists cumulative coverage data to JSON for cross-run analysis.

const _Model := preload("res://tools/autoplay/qa/state_machine_model.gd")

## Per-layer coverage: {state_index: visit_count}
var _state_visits: Array[Dictionary] = []

## Per-layer transitions: {"from_to": count}  key = "%d_%d" % [from, to]
var _transition_visits: Array[Dictionary] = []

## Cross-layer combinations: {"combo_key": count}
var _combo_visits: Dictionary = {}

## Run metadata
var _run_count: int = 0
var _current_run_states: Array[Dictionary] = []  ## This run only


func _init() -> void:
	for _i in _Model.Layer.COUNT:
		_state_visits.append({})
		_transition_visits.append({})
		_current_run_states.append({})


func record_state(layer: int, state: int) -> void:
	if layer < 0 or layer >= _Model.Layer.COUNT:
		return
	_state_visits[layer][state] = _state_visits[layer].get(state, 0) + 1
	_current_run_states[layer][state] = true


func record_transition(layer: int, from_state: int, to_state: int) -> void:
	if layer < 0 or layer >= _Model.Layer.COUNT:
		return
	if from_state == to_state:
		return  ## Self-transitions don't count
	var key := "%d_%d" % [from_state, to_state]
	_transition_visits[layer][key] = _transition_visits[layer].get(key, 0) + 1


## Record cross-layer state combination (call once per frame or decision point).
func record_combo(gs: GameState) -> void:
	var phase: int = _Model.get_phase_state(gs)
	var wave: int = _Model.get_wave_state(gs)
	var key := "P%d_W%d" % [phase, wave]
	_combo_visits[key] = _combo_visits.get(key, 0) + 1


func on_run_start() -> void:
	_run_count += 1
	for i in _Model.Layer.COUNT:
		_current_run_states[i].clear()


func on_run_end() -> void:
	pass  ## Coverage persisted incrementally


## --- Coverage Report ---


func get_coverage_report() -> Dictionary:
	var report: Dictionary = {
		"run_count": _run_count,
		"layers": {},
		"cross_layer_combos": _combo_visits.size(),
		"gaps": {},
	}

	for layer in _Model.Layer.COUNT:
		var layer_name: String = _Model.LAYER_NAMES[layer]
		var total_states: int = _Model.get_state_count(layer)
		var visited_states: int = _state_visits[layer].size()
		var total_transitions: int = _Model.get_transition_count(layer)
		var exercised_transitions: int = _transition_visits[layer].size()

		report.layers[layer_name] = {
			"states_visited": visited_states,
			"states_total": total_states,
			"states_pct": _pct(visited_states, total_states),
			"transitions_exercised": exercised_transitions,
			"transitions_total": total_transitions,
			"transitions_pct": _pct(exercised_transitions, total_transitions),
			"unvisited_states": _get_unvisited_states(layer),
			"unexercised_transitions": _get_unexercised_transitions(layer),
		}

		## Record gaps
		var unvisited: Array = _get_unvisited_states(layer)
		var unexercised: Array = _get_unexercised_transitions(layer)
		if not unvisited.is_empty() or not unexercised.is_empty():
			report.gaps[layer_name] = {
				"unvisited_states": unvisited,
				"unexercised_transitions": unexercised,
			}

	return report


func get_coverage_summary() -> String:
	var lines: Array[String] = ["State Machine Coverage:"]
	for layer in _Model.Layer.COUNT:
		var layer_name: String = _Model.LAYER_NAMES[layer]
		var total_states: int = _Model.get_state_count(layer)
		var visited: int = _state_visits[layer].size()
		var total_trans: int = _Model.get_transition_count(layer)
		var exercised: int = _transition_visits[layer].size()
		lines.append("  %s: %d/%d states (%.0f%%), %d/%d transitions (%.0f%%)" % [
			layer_name, visited, total_states, _pct(visited, total_states),
			exercised, total_trans, _pct(exercised, total_trans)])
	lines.append("  Cross-layer combos seen: %d" % _combo_visits.size())
	lines.append("  Total runs: %d" % _run_count)
	return "\n".join(lines)


func _get_unvisited_states(layer: int) -> Array:
	var unvisited: Array = []
	var total: int = _Model.get_state_count(layer)
	for state in total:
		if not _state_visits[layer].has(state):
			unvisited.append(_Model.get_state_name(layer, state))
	return unvisited


func _get_unexercised_transitions(layer: int) -> Array:
	var unexercised: Array = []
	var transitions: Array = _Model._get_transitions(layer)
	for t in transitions:
		var key := "%d_%d" % [t[0], t[1]]
		if not _transition_visits[layer].has(key):
			var from_name := _Model.get_state_name(layer, t[0])
			var to_name := _Model.get_state_name(layer, t[1])
			unexercised.append("%s->%s" % [from_name, to_name])
	return unexercised


static func _pct(num: int, denom: int) -> float:
	if denom <= 0:
		return 0.0
	return (float(num) / float(denom)) * 100.0


## --- Persistence ---


func save_to_file(path: String) -> bool:
	var data := {
		"run_count": _run_count,
		"state_visits": _serialize_layer_dicts(_state_visits),
		"transition_visits": _serialize_layer_dicts(_transition_visits),
		"combo_visits": _combo_visits,
		"report": get_coverage_report(),
		"timestamp": Time.get_datetime_string_from_system(true),
	}

	var dir := path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)

	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		return false
	file.store_string(JSON.stringify(data, "  "))
	file.close()
	return true


func load_from_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		return false
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		file.close()
		return false
	file.close()

	var data: Dictionary = json.data
	_run_count = data.get("run_count", 0)
	_combo_visits = data.get("combo_visits", {})
	_deserialize_layer_dicts(data.get("state_visits", []), _state_visits)
	_deserialize_layer_dicts(data.get("transition_visits", []), _transition_visits)
	return true


func _serialize_layer_dicts(layers: Array[Dictionary]) -> Array:
	var result: Array = []
	for d: Dictionary in layers:
		## Convert int keys to strings for JSON
		var sd: Dictionary = {}
		for key in d:
			sd[str(key)] = d[key]
		result.append(sd)
	return result


func _deserialize_layer_dicts(source: Array, target: Array[Dictionary]) -> void:
	for i in mini(source.size(), target.size()):
		target[i].clear()
		var sd: Dictionary = source[i]
		for key: String in sd:
			## Convert string keys back to ints where possible
			if key.is_valid_int():
				target[i][int(key)] = sd[key]
			else:
				target[i][key] = sd[key]
