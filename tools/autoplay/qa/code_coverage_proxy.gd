extends RefCounted

## Feature-level coverage tracking proxy.
## Since GDScript has no code coverage tool, tracks feature usage instead.
## Records which towers, enemies, abilities, mechanics, and events have been
## exercised across bot runs.

## Feature categories
var tower_types_placed: Dictionary = {}     ## {tower_type: count}
var tower_tiers_exercised: Dictionary = {}  ## {"type_tier": count}
var enemy_types_encountered: Dictionary = {}  ## {enemy_type: count}
var enemy_abilities_triggered: Dictionary = {}  ## {ability_flag: count}
var tower_mechanics_fired: Dictionary = {}  ## {mechanic_name: count}
var game_events_generated: Dictionary = {}  ## {event_type: count}
var ui_states_entered: Dictionary = {}      ## {state_name: count}
var scene_transitions_seen: Dictionary = {} ## {"from_to": count}
var visual_checks_passed: Dictionary = {}   ## {check_name: bool}
var abilities_used: Dictionary = {}         ## {ability_type: count}


func reset() -> void:
	tower_types_placed.clear()
	tower_tiers_exercised.clear()
	enemy_types_encountered.clear()
	enemy_abilities_triggered.clear()
	tower_mechanics_fired.clear()
	game_events_generated.clear()
	ui_states_entered.clear()
	scene_transitions_seen.clear()
	visual_checks_passed.clear()
	abilities_used.clear()


## --- Recording Methods ---


func record_tower_placed(tower_type: int) -> void:
	tower_types_placed[tower_type] = tower_types_placed.get(tower_type, 0) + 1


func record_tower_tier(tower_type: int, tier: int) -> void:
	var key := "%d_%d" % [tower_type, tier]
	tower_tiers_exercised[key] = tower_tiers_exercised.get(key, 0) + 1


func record_enemy_encountered(enemy_type: int) -> void:
	enemy_types_encountered[enemy_type] = \
		enemy_types_encountered.get(enemy_type, 0) + 1


func record_enemy_ability(ability_flag: int) -> void:
	enemy_abilities_triggered[ability_flag] = \
		enemy_abilities_triggered.get(ability_flag, 0) + 1


func record_tower_mechanic(mechanic_name: String) -> void:
	tower_mechanics_fired[mechanic_name] = \
		tower_mechanics_fired.get(mechanic_name, 0) + 1


func record_game_event(event_type: String) -> void:
	game_events_generated[event_type] = \
		game_events_generated.get(event_type, 0) + 1


func record_ui_state(state_name: String) -> void:
	ui_states_entered[state_name] = ui_states_entered.get(state_name, 0) + 1


func record_scene_transition(from_scene: String, to_scene: String) -> void:
	var key := "%s->%s" % [from_scene, to_scene]
	scene_transitions_seen[key] = scene_transitions_seen.get(key, 0) + 1


func record_visual_check(check_name: String, passed: bool) -> void:
	visual_checks_passed[check_name] = passed


func record_ability_used(ability_type: int) -> void:
	abilities_used[ability_type] = abilities_used.get(ability_type, 0) + 1


## --- Snapshot from game state ---


func snapshot_from_game(gs: GameState) -> void:
	## Record all currently active towers
	for tower in gs.get_towers():
		if tower.is_queued_for_deletion():
			continue
		record_tower_placed(tower.tower_type)
		record_tower_tier(tower.tower_type, tower.tier)

	## Record all currently alive enemies
	for enemy in gs.get_enemies():
		if enemy.is_queued_for_deletion():
			continue
		record_enemy_encountered(enemy.enemy_type)

	## Record events
	for event in gs.events:
		var etype: String = event.get("type", "")
		if etype:
			record_game_event(etype)


## --- Coverage Metrics ---


func get_tower_coverage() -> Dictionary:
	var total: int = Enums.TowerType.COUNT
	var placed: int = tower_types_placed.size()
	return {"placed": placed, "total": total,
		"percent": _pct(placed, total)}


func get_tower_tier_coverage() -> Dictionary:
	var total: int = Enums.TowerType.COUNT * 5  ## 20 towers x 5 tiers
	var exercised: int = tower_tiers_exercised.size()
	return {"exercised": exercised, "total": total,
		"percent": _pct(exercised, total)}


func get_enemy_coverage() -> Dictionary:
	var total: int = Enums.EnemyType.COUNT
	var seen: int = enemy_types_encountered.size()
	return {"seen": seen, "total": total,
		"percent": _pct(seen, total)}


func get_event_coverage() -> Dictionary:
	var expected: Array[String] = [
		"EnemyDeath", "EnemyBreach", "TowerFired", "TowerHit",
		"WaveStart", "AbilityUsed", "BossWarning",
	]
	var seen := 0
	for e in expected:
		if game_events_generated.has(e):
			seen += 1
	return {"seen": seen, "total": expected.size(),
		"percent": _pct(seen, expected.size())}


func get_summary() -> Dictionary:
	return {
		"tower_types": get_tower_coverage(),
		"tower_tiers": get_tower_tier_coverage(),
		"enemy_types": get_enemy_coverage(),
		"enemy_abilities": enemy_abilities_triggered.size(),
		"tower_mechanics": tower_mechanics_fired.size(),
		"game_events": get_event_coverage(),
		"ui_states": ui_states_entered.size(),
		"scene_transitions": scene_transitions_seen.size(),
		"visual_checks": visual_checks_passed.size(),
		"abilities_used": abilities_used.size(),
	}


func get_summary_text() -> String:
	var tc := get_tower_coverage()
	var ttc := get_tower_tier_coverage()
	var ec := get_enemy_coverage()
	var evc := get_event_coverage()
	var lines: Array[String] = [
		"=== Feature Coverage ===",
		"  Tower types placed: %d/%d (%.0f%%)" % [tc.placed, tc.total, tc.percent],
		"  Tower tiers exercised: %d/%d (%.0f%%)" % [ttc.exercised, ttc.total, ttc.percent],
		"  Enemy types encountered: %d/%d (%.0f%%)" % [ec.seen, ec.total, ec.percent],
		"  Enemy abilities triggered: %d" % enemy_abilities_triggered.size(),
		"  Tower mechanics fired: %d" % tower_mechanics_fired.size(),
		"  Game events generated: %d/%d (%.0f%%)" % [evc.seen, evc.total, evc.percent],
		"  UI states entered: %d" % ui_states_entered.size(),
		"  Abilities used: %d" % abilities_used.size(),
	]
	return "\n".join(lines)


## --- Persistence ---


func save_to_file(path: String) -> bool:
	var dir := path.get_base_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(_to_dict(), "\t"))
	return true


func load_from_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		return false
	var data: Dictionary = json.data
	_from_dict(data)
	return true


## Merge another proxy's data into this one (cumulative tracking).
func merge(other: RefCounted) -> void:
	_merge_dict(tower_types_placed, other.tower_types_placed)
	_merge_dict(tower_tiers_exercised, other.tower_tiers_exercised)
	_merge_dict(enemy_types_encountered, other.enemy_types_encountered)
	_merge_dict(enemy_abilities_triggered, other.enemy_abilities_triggered)
	_merge_dict(tower_mechanics_fired, other.tower_mechanics_fired)
	_merge_dict(game_events_generated, other.game_events_generated)
	_merge_dict(ui_states_entered, other.ui_states_entered)
	_merge_dict(scene_transitions_seen, other.scene_transitions_seen)
	for k: String in other.visual_checks_passed:
		visual_checks_passed[k] = other.visual_checks_passed[k]
	_merge_dict(abilities_used, other.abilities_used)


## --- Private ---


func _pct(num: int, denom: int) -> float:
	if denom <= 0:
		return 0.0
	return float(num) / float(denom) * 100.0


func _to_dict() -> Dictionary:
	return {
		"timestamp": Time.get_datetime_string_from_system(true),
		"tower_types_placed": tower_types_placed,
		"tower_tiers_exercised": tower_tiers_exercised,
		"enemy_types_encountered": enemy_types_encountered,
		"enemy_abilities_triggered": enemy_abilities_triggered,
		"tower_mechanics_fired": tower_mechanics_fired,
		"game_events_generated": game_events_generated,
		"ui_states_entered": ui_states_entered,
		"scene_transitions_seen": scene_transitions_seen,
		"visual_checks_passed": visual_checks_passed,
		"abilities_used": abilities_used,
	}


func _from_dict(d: Dictionary) -> void:
	tower_types_placed = d.get("tower_types_placed", {})
	tower_tiers_exercised = d.get("tower_tiers_exercised", {})
	enemy_types_encountered = d.get("enemy_types_encountered", {})
	enemy_abilities_triggered = d.get("enemy_abilities_triggered", {})
	tower_mechanics_fired = d.get("tower_mechanics_fired", {})
	game_events_generated = d.get("game_events_generated", {})
	ui_states_entered = d.get("ui_states_entered", {})
	scene_transitions_seen = d.get("scene_transitions_seen", {})
	visual_checks_passed = d.get("visual_checks_passed", {})
	abilities_used = d.get("abilities_used", {})


func _merge_dict(target: Dictionary, source: Dictionary) -> void:
	for k in source:
		target[k] = target.get(k, 0) + source[k]
