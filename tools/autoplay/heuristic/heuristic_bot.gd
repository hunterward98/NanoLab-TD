extends "res://tools/autoplay/bot_base.gd"

## Rule-based heuristic bot for automated playtesting.
## Uses multi-wave threat analysis, coverage-aware placement,
## resistance awareness, and utility towers for crowd control.

const _Helpers := preload("res://tools/autoplay/heuristic/heuristic_helpers.gd")

## How many utility (slow) towers have been placed this game
var _utility_count: int = 0
## Cached avg armor for current decision (used by cell scoring)
var _avg_armor: float = 0.0


func get_actions(gs: GameState, _metrics: RefCounted) -> Array:
	var actions: Array = []

	## 1. Analyze threats across ALL remaining waves
	var threats: Dictionary = _Helpers.analyze_remaining_threats(gs)
	var weakness_counts: Dictionary = threats["weakness_counts"]
	var resistance_counts: Dictionary = threats["resistance_counts"]
	var avg_armor: float = threats.get("avg_armor", 0.0)
	var max_armor: float = threats.get("max_armor", 0.0)
	_avg_armor = avg_armor

	if _debug:
		print("  [bot] gold=%d towers=%d avg_armor=%.1f weak=%s" % [
			gs.gold, gs.get_towers().size(), avg_armor, str(weakness_counts)])

	## 2. Battery support if urgently needed (don't waste gold early)
	if _Helpers.has_battery_drain(gs) and not _Helpers.has_solar_cell(gs):
		## Only place solar if battery is running low (< 30% of max)
		if gs.battery < gs.battery_max * 0.3:
			var solar_action := _try_place_solar(gs)
			if solar_action:
				actions.append(solar_action)
				return actions

	## 3. Upgrade existing towers first when coverage is decent
	##    Upgrades are critical against high-armor enemies (breaks armor threshold)
	var coverage := _Helpers.estimate_coverage(gs)
	var upgrade_threshold := 0.4
	var min_towers := 3
	if avg_armor >= 5:
		## Against armored enemies, place a few towers then upgrade for DPS spike
		## Coverage will be low since towers are clustered — that's intentional
		upgrade_threshold = 0.05
		min_towers = 3
	if coverage >= upgrade_threshold and gs.get_towers().size() >= min_towers:
		var action := _try_upgrade(gs, weakness_counts)
		if action:
			actions.append(action)
			return actions

	## 4. Place DPS / counter tower
	if gs.gold > 0:
		var ttype := _Helpers.best_counter_type(
			weakness_counts, gs, resistance_counts, avg_armor, max_armor)
		if _debug and ttype >= 0:
			print("    [counter] type=%d" % ttype)
		var action := _try_place_counter(
			gs, weakness_counts, resistance_counts, avg_armor, max_armor)
		if action:
			actions.append(action)
			return actions

	## 5. Place utility (slow) tower after we have enough DPS
	if _utility_count < _desired_utility(gs):
		var action := _try_place_utility(gs)
		if action:
			actions.append(action)
			return actions

	## 6. If still have gold and coverage is low, place cheapest DPS
	if gs.gold >= 80 and coverage < 0.6:
		var action := _try_place_cheapest_dps(gs, resistance_counts, max_armor)
		if action:
			actions.append(action)
			return actions

	## 7. Upgrade again if nothing else to do (even with low coverage)
	if gs.get_towers().size() >= 1 and gs.gold >= 100:
		var action := _try_upgrade(gs, weakness_counts)
		if action:
			actions.append(action)
			return actions

	return actions


func on_wave_start(_gs: GameState, _wave_num: int) -> void:
	pass


func on_game_end(_gs: GameState, _won: bool) -> void:
	_utility_count = 0
	_avg_armor = 0.0


## --- Utility Tower Placement ---

func _desired_utility(gs: GameState) -> int:
	## Utility only for levels with 4+ waves and after 3+ DPS towers.
	if gs.wave_defs.size() <= 3:
		return 0
	var dps := _Helpers.count_dps_towers(gs)
	if dps < 3:
		return 0
	return clampi(dps / 5 + 1, 1, 2)


func _try_place_utility(gs: GameState) -> RefCounted:
	for ttype in _Helpers.UTILITY_TOWERS:
		if not _Helpers._is_tower_available(ttype):
			continue
		var tdef: TowerDef = GameData.get_tower_def(ttype)
		if gs.gold < tdef.gold_cost:
			continue
		var cell := _find_best_cell_for_tower(gs, ttype)
		if cell.x < 0:
			continue
		_utility_count += 1
		return _BotAction.place(ttype, cell.x, cell.y)
	return null


## --- Counter Tower Placement ---

func _try_place_counter(
		gs: GameState, weakness_counts: Dictionary,
		resistance_counts: Dictionary,
		avg_armor: float = 0.0, max_armor: float = 0.0) -> RefCounted:
	var ttype := _Helpers.best_counter_type(
		weakness_counts, gs, resistance_counts, avg_armor, max_armor)
	if ttype < 0:
		return null

	var tdef: TowerDef = GameData.get_tower_def(ttype)
	if gs.gold < tdef.gold_cost:
		return null

	var cell := _find_best_cell_for_tower(gs, ttype)
	if cell.x < 0:
		return null

	return _BotAction.place(ttype, cell.x, cell.y)


## --- Cheapest DPS Fallback ---

func _try_place_cheapest_dps(
		gs: GameState, resistance_counts: Dictionary,
		avg_armor: float = 0.0) -> RefCounted:
	## When counter towers aren't available, place the cheapest DPS tower
	## that isn't heavily resisted or armor-blocked.
	for ttype in _Helpers.GENERAL_TOWERS:
		if not _Helpers._is_tower_available(ttype):
			continue
		var tdef: TowerDef = GameData.get_tower_def(ttype)
		if gs.gold < tdef.gold_cost:
			continue
		if ttype in _Helpers.BATTERY_DRAIN_TOWERS and not _Helpers.has_solar_cell(gs):
			var drain_count := _Helpers._count_drain_towers(gs)
			var est_drain := (drain_count + 1) * 3.0
			if gs.battery < est_drain * 60.0:
				continue
		## Skip if heavily resisted
		var resist: float = float(resistance_counts.get(tdef.dmg_cat, 0.0))
		if resist > 5.0:
			continue
		## Skip if tower damage can't pierce armor at all
		if avg_armor > 3.0 and tdef.damage > 0 and tdef.damage - avg_armor < 0:
			continue
		var cell := _find_best_cell_for_tower(gs, ttype)
		if cell.x >= 0:
			return _BotAction.place(ttype, cell.x, cell.y)
	return null


## --- Solar Panel Placement ---

func _try_place_solar(gs: GameState) -> RefCounted:
	var tdef: TowerDef = GameData.get_tower_def(
		Enums.TowerType.SOLAR_CELL_ARRAY)
	if gs.gold < tdef.gold_cost:
		return null
	var center := _tower_center(gs)
	var cell := _find_cell_near(gs, center)
	if cell.x < 0:
		return null
	return _BotAction.place(Enums.TowerType.SOLAR_CELL_ARRAY, cell.x, cell.y)


## --- Tower Upgrades ---

func _try_upgrade(gs: GameState, weakness_counts: Dictionary) -> RefCounted:
	var best_tower: Node2D = null
	var best_score := 0.0
	var best_tier := -1

	for tower in gs.get_towers():
		if tower.tier >= Enums.UPGRADE_PATH_A:
			continue  ## Already at max

		var tdef: TowerDef = GameData.get_tower_tier_def(
			tower.tower_type, tower.tier)

		## Determine target tier and get upgraded stats
		var target_tier: int
		if tower.tier == Enums.UPGRADE_BASE:
			target_tier = Enums.UPGRADE_TIER2
		else:
			target_tier = _pick_best_path(tower.tower_type, weakness_counts)

		var cost: int = GameData.get_upgrade_cost(
			tower.tower_type, tower.tier, target_tier)
		if gs.gold < cost or cost <= 0:
			continue

		var next_def: TowerDef = GameData.get_tower_tier_def(
			tower.tower_type, target_tier)
		if not next_def:
			continue

		## Score: damage increase per gold spent
		var dmg_increase := maxf(next_def.damage - tdef.damage, 0.0)
		var range_increase := maxf(next_def.range_radius - tdef.range_radius, 0.0)
		var score := (dmg_increase * 10.0 + range_increase * 0.5) / maxf(cost, 1.0) * 100.0

		## Bonus if tower damage type matches upcoming weakness
		if weakness_counts.has(tdef.dmg_cat):
			score *= 2.0

		## Bonus for base→tier2 (bigger power spike)
		if tower.tier == Enums.UPGRADE_BASE:
			score *= 1.3

		if score > best_score:
			best_tower = tower
			best_score = score
			best_tier = target_tier

	if not best_tower:
		return null
	return _BotAction.upgrade(
		best_tower.grid_x, best_tower.grid_y, best_tier)


func _pick_best_path(tower_type: int, weakness_counts: Dictionary) -> int:
	var num_paths := GameData.get_num_paths(tower_type)
	var best_path := Enums.UPGRADE_PATH_A
	var best_score := -1.0

	for path_idx in range(
			Enums.UPGRADE_PATH_A, Enums.UPGRADE_PATH_A + num_paths):
		var pdef: TowerDef = GameData.get_tower_tier_def(tower_type, path_idx)
		var score := pdef.damage * 10.0 + pdef.range_radius * 0.05
		if weakness_counts.has(pdef.dmg_cat):
			score *= 2.0
		if score > best_score:
			best_score = score
			best_path = path_idx

	return best_path


## --- Cell Scoring ---

func _find_best_cell_for_tower(gs: GameState, tower_type: int) -> Vector2i:
	var cells := _Helpers.find_buildable_cells(gs)
	if cells.is_empty():
		return Vector2i(-1, -1)

	var tdef: TowerDef = GameData.get_tower_def(tower_type)
	var best_cell := Vector2i(-1, -1)
	var best_score := -999.0

	for cell in cells:
		var score := _Helpers.score_cell_for_tower(
			gs, cell.x, cell.y, tdef.range_radius, _avg_armor)
		if score > best_score:
			best_score = score
			best_cell = cell

	return best_cell


func _find_cell_near(gs: GameState, world_pos: Vector2) -> Vector2i:
	var cells := _Helpers.find_buildable_cells(gs)
	if cells.is_empty():
		return Vector2i(-1, -1)

	var best_cell := Vector2i(-1, -1)
	var best_dist := 1e9

	for cell in cells:
		var cell_pos := GameState.grid_to_world(cell.x, cell.y)
		var dist: float = cell_pos.distance_to(world_pos)
		if dist < best_dist:
			best_dist = dist
			best_cell = cell

	return best_cell


func _tower_center(gs: GameState) -> Vector2:
	var towers := gs.get_towers()
	if towers.is_empty():
		return GameState.grid_to_world(
			GameState.GRID_COLS / 2, GameState.GRID_ROWS / 2)
	var sum := Vector2.ZERO
	for tower in towers:
		sum += tower.position
	return sum / float(towers.size())
