extends RefCounted

## Scoring and analysis utilities for the heuristic bot.

const _BotAction := preload("res://tools/autoplay/bot_action.gd")

## Maps DamageCategory to preferred tower types (cheapest first)
const COUNTER_TOWERS: Dictionary = {
	Enums.DamageCategory.HEAT: [
		Enums.TowerType.HALOGEN_LAMP,
		Enums.TowerType.BUNSEN_BURNER,
		Enums.TowerType.AUTOCLAVE,
	],
	Enums.DamageCategory.CHEMICAL: [
		Enums.TowerType.DISINFECTANT_SPRAYER,
		Enums.TowerType.PIPETTE_DROPPER,
		Enums.TowerType.PH_MODULATOR,
	],
	Enums.DamageCategory.COLD: [
		Enums.TowerType.CRYO_JET,
		Enums.TowerType.CRYOGENIC_COOLER,
	],
	Enums.DamageCategory.LIGHT: [
		Enums.TowerType.MICROSCOPE_LASER,
		Enums.TowerType.UV_C_STERILIZER,
		Enums.TowerType.PHOTOCATALYTIC_OXIDIZER,
	],
	Enums.DamageCategory.PHYSICAL: [
		Enums.TowerType.CENTRIFUGE,
		Enums.TowerType.MAGNETIC_STIRRER,
		Enums.TowerType.SONIC_DISRUPTOR,
		Enums.TowerType.ELECTROPORATION_ARRAY,
	],
	Enums.DamageCategory.BIO: [
		Enums.TowerType.ANTIBODY_INJECTOR,
		Enums.TowerType.PHAGE_DEPLOYER,
		Enums.TowerType.ENZYME_SPRAYER,
	],
}

## Broad set of general-purpose DPS towers, ordered by cost-effectiveness
const GENERAL_TOWERS: Array = [
	Enums.TowerType.DISINFECTANT_SPRAYER,  # 80g  CHEMICAL cone
	Enums.TowerType.PIPETTE_DROPPER,       # 90g  CHEMICAL zone
	Enums.TowerType.CRYO_JET,              # 90g  COLD dart+slow
	Enums.TowerType.ENZYME_SPRAYER,        # 90g  BIO cone
	Enums.TowerType.HALOGEN_LAMP,          # 100g HEAT passive AOE
	Enums.TowerType.BUNSEN_BURNER,         # 100g HEAT directional
	Enums.TowerType.PHAGE_DEPLOYER,        # 100g BIO swarm
	Enums.TowerType.PH_MODULATOR,          # 100g CHEMICAL zone
	Enums.TowerType.CENTRIFUGE,            # 120g PHYSICAL knockback
	Enums.TowerType.ANTIBODY_INJECTOR,     # 120g BIO darts
	Enums.TowerType.MICROSCOPE_LASER,      # 150g LIGHT lock-on beam
]

## Double-wide towers that occupy 2x1 cells
const DOUBLE_WIDE: Array = [
	Enums.TowerType.SONIC_DISRUPTOR,
	Enums.TowerType.PHOTOCATALYTIC_OXIDIZER,
	Enums.TowerType.ELECTROPORATION_ARRAY,
	Enums.TowerType.AUTOCLAVE,
]

## Towers that drain battery
const BATTERY_DRAIN_TOWERS: Array = [
	Enums.TowerType.HALOGEN_LAMP,
	Enums.TowerType.MICROSCOPE_LASER,
	Enums.TowerType.UV_C_STERILIZER,
	Enums.TowerType.PHOTOCATALYTIC_OXIDIZER,
	Enums.TowerType.ELECTROPORATION_ARRAY,
]

## Continuous damage mechanics — these deal damage*dt per frame.
## With the armor_scale fix, they work against armor but have lower burst.
const CONTINUOUS_MECHANICS: Array = [
	Enums.TowerMechanic.PASSIVE_AOE,
	Enums.TowerMechanic.DIRECTIONAL,
	Enums.TowerMechanic.LOCK_ON_BEAM,
	Enums.TowerMechanic.TETHER_BEAM,
]

## Slow/utility towers for crowd control (no battery drain preferred)
const UTILITY_TOWERS: Array = [
	Enums.TowerType.MAGNETIC_STIRRER,   # 110g, 20% slow, no battery
	Enums.TowerType.CONTAINMENT_DRONE,  # 100g, 15% slow+8 dmg, no battery
]


static func find_buildable_cells(gs: GameState) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for gy in GameState.GRID_ROWS:
		for gx in GameState.GRID_COLS:
			if gs.grid[gy * GameState.GRID_COLS + gx] == 0:
				cells.append(Vector2i(gx, gy))
	return cells


static func score_cell(gs: GameState, gx: int, gy: int) -> float:
	## Legacy scoring — use score_cell_for_tower for range-aware scoring.
	return score_cell_for_tower(gs, gx, gy, 100.0)


static func score_cell_for_tower(
		gs: GameState, gx: int, gy: int, tower_range: float,
		avg_armor: float = 0.0) -> float:
	## Score a buildable cell by path coverage, prioritizing gaps and bends.
	## When avg_armor is high, favor stacking towers near bends over spreading.
	var world_pos := GameState.grid_to_world(gx, gy)
	var score := 0.0
	var in_range := 0
	var uncovered_in_range := 0
	var bend_cells_in_range := 0

	for py in GameState.GRID_ROWS:
		for px in GameState.GRID_COLS:
			if gs.grid[py * GameState.GRID_COLS + px] != 1:
				continue
			var path_pos := GameState.grid_to_world(px, py)
			if world_pos.distance_to(path_pos) <= tower_range:
				in_range += 1
				if not _is_path_cell_covered(gs, px, py):
					uncovered_in_range += 1
				## Detect bend: path cell with path neighbors in 2+ directions
				if _is_path_bend(gs, px, py):
					bend_cells_in_range += 1

	## When armor is high, stacking towers in a kill zone is the only
	## viable strategy — spreading gives insufficient per-enemy DPS
	var high_armor := avg_armor >= 6.0

	## Base score from path coverage
	var uncovered_weight := 0.0 if high_armor else 3.0
	var bend_weight := 3.0 if high_armor else 2.5
	score = in_range * 1.0 + uncovered_in_range * uncovered_weight
	score += bend_cells_in_range * bend_weight

	## Strong bonus for cells adjacent to path — critical for range coverage
	var adjacent := 0
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var nx := gx + dx
			var ny := gy + dy
			if GameState.grid_in_bounds(nx, ny):
				if gs.grid[ny * GameState.GRID_COLS + nx] == 1:
					adjacent += 1
	if high_armor:
		## Path proximity is critical for DPS uptime
		score += adjacent * 5.0
		if adjacent == 0:
			score -= 20.0  ## Heavily penalize non-adjacent cells
	else:
		score += adjacent * 0.3

	if high_armor:
		## Massive stacking bonus — kill zone must concentrate all DPS
		for tower in gs.get_towers():
			var dist: float = world_pos.distance_to(tower.position)
			if dist < tower_range * 1.5:
				var proximity: float = 1.0 - dist / (tower_range * 1.5)
				score += 25.0 + proximity * 15.0  ## 25-40 per nearby tower
	else:
		## Light penalty for extreme clustering only
		for tower in gs.get_towers():
			var dist: float = world_pos.distance_to(tower.position)
			if dist < 45.0:
				score -= 1.0

	return score


static func _is_path_bend(gs: GameState, gx: int, gy: int) -> bool:
	## A bend is a path cell where path continues in perpendicular directions.
	## E.g., path cells to the left AND below, or right AND above.
	var has_h := false  ## horizontal neighbor
	var has_v := false  ## vertical neighbor
	for d in [Vector2i(-1, 0), Vector2i(1, 0)]:
		var nx: int = gx + d.x
		var ny: int = gy + d.y
		if GameState.grid_in_bounds(nx, ny) \
				and gs.grid[ny * GameState.GRID_COLS + nx] == 1:
			has_h = true
			break
	for d in [Vector2i(0, -1), Vector2i(0, 1)]:
		var nx: int = gx + d.x
		var ny: int = gy + d.y
		if GameState.grid_in_bounds(nx, ny) \
				and gs.grid[ny * GameState.GRID_COLS + nx] == 1:
			has_v = true
			break
	return has_h and has_v


static func _is_path_cell_covered(gs: GameState, gx: int, gy: int) -> bool:
	var cell_pos := GameState.grid_to_world(gx, gy)
	for tower in gs.get_towers():
		var tdef: TowerDef = GameData.get_tower_tier_def(
			tower.tower_type, tower.tier)
		if tdef.range_radius > 0 and \
				cell_pos.distance_to(tower.position) <= tdef.range_radius:
			return true
	return false


static func analyze_wave_threats(gs: GameState) -> Dictionary:
	## Single-wave analysis (backward compatibility).
	return _analyze_waves(gs, gs.current_wave, gs.current_wave + 1)


static func analyze_remaining_threats(gs: GameState) -> Dictionary:
	## Analyze ALL remaining waves with decay weighting.
	return _analyze_waves(gs, gs.current_wave, gs.wave_defs.size())


static func _analyze_waves(
		gs: GameState, from_wave: int, to_wave: int) -> Dictionary:
	var weakness_counts: Dictionary = {}
	var resistance_counts: Dictionary = {}
	var total_hp := 0.0
	var threat := 0.0

	if from_wave >= gs.wave_defs.size():
		return {"weakness_counts": weakness_counts,
			"resistance_counts": resistance_counts,
			"total_hp": 0.0, "threat_score": 0.0,
			"avg_armor": 0.0, "max_armor": 0.0}

	var total_armor := 0.0
	var total_count := 0.0
	var max_armor := 0.0
	var end := mini(to_wave, gs.wave_defs.size())
	for w in range(from_wave, end):
		var weight := 1.0 / (1.0 + (w - from_wave) * 0.2)
		var wave: Dictionary = gs.wave_defs[w]
		for group in wave.groups:
			var etype: int = group.type
			var count: int = group.count
			var edef: EnemyDef = GameData.get_enemy_def(etype)

			total_hp += edef.hp * count * weight
			threat += edef.hp * edef.speed * count * weight
			total_armor += edef.armor * count * weight
			total_count += count * weight
			if edef.armor > max_armor:
				max_armor = edef.armor

			if edef.weakness != Enums.DamageCategory.NONE:
				weakness_counts[edef.weakness] = \
					weakness_counts.get(edef.weakness, 0) + count * weight
			if edef.weakness2 != Enums.DamageCategory.NONE:
				weakness_counts[edef.weakness2] = \
					weakness_counts.get(edef.weakness2, 0) + count * weight
			if edef.resistance != Enums.DamageCategory.NONE:
				resistance_counts[edef.resistance] = \
					resistance_counts.get(edef.resistance, 0) + count * weight

	var avg_armor := total_armor / maxf(total_count, 1.0)
	return {
		"weakness_counts": weakness_counts,
		"resistance_counts": resistance_counts,
		"total_hp": total_hp,
		"threat_score": threat,
		"avg_armor": avg_armor,
		"max_armor": max_armor,
	}


static func best_counter_type(
		weakness_counts: Dictionary, gs: GameState,
		resistance_counts: Dictionary = {},
		avg_armor: float = 0.0, max_armor: float = 0.0) -> int:
	## Pick the best affordable damage tower for the dominant weakness.
	## Skips 0-damage, double-wide, armor-ineffective, and resisted types.
	## Uses max_armor for penetration checks (can tower damage toughest enemy?).
	var type_counts := _count_tower_types(gs)

	if not weakness_counts.is_empty():
		var sorted_weak: Array = []
		for cat in weakness_counts:
			sorted_weak.append({"cat": cat, "count": weakness_counts[cat]})
		sorted_weak.sort_custom(func(a, b): return a.count > b.count)

		for entry in sorted_weak:
			var cat: int = entry.cat
			if not COUNTER_TOWERS.has(cat):
				continue
			## Only skip if resisters clearly outnumber weak enemies
			var resist_count: float = resistance_counts.get(cat, 0.0)
			if resist_count > entry.count:
				continue
			## Score towers by effective damage (accounting for armor)
			var candidates: Array = []
			for ttype in COUNTER_TOWERS[cat]:
				if ttype in DOUBLE_WIDE:
					continue
				if not _is_tower_available(ttype):
					continue
				var tdef: TowerDef = GameData.get_tower_def(ttype)
				if tdef.damage <= 0:
					continue
				if type_counts.get(ttype, 0) >= 5:
					continue  ## Max 5 of same type for diversity
				if gs.gold < tdef.gold_cost:
					continue
				## Estimate effective DPS after armor and weakness
				## Use max_armor so we pick towers that can damage the
				## toughest enemy, not just the average
				var armor_check: float = maxf(max_armor, avg_armor)
				var eff_dmg: float = tdef.damage * 1.5 - armor_check
				if eff_dmg < 0 and armor_check > 0:
					continue
				## Per-target effectiveness: how much of theoretical DPS
				## each enemy actually receives during a single traversal.
				## DIRECTIONAL beams are narrow so enemies cross quickly;
				## LOCK_ON_BEAM and PASSIVE_AOE hit for full range.
				var effectiveness := 1.0
				if tdef.mechanic == Enums.TowerMechanic.PASSIVE_AOE:
					effectiveness = 2.0  ## Hits ALL enemies in range
				elif tdef.mechanic == Enums.TowerMechanic.TARGETED_CONE:
					effectiveness = 1.5  ## Cone hits several
				elif tdef.mechanic == Enums.TowerMechanic.LOCK_ON_BEAM:
					effectiveness = 1.2  ## Tracks single target, full uptime
				elif tdef.mechanic == Enums.TowerMechanic.TETHER_BEAM:
					effectiveness = 1.2
				elif tdef.mechanic == Enums.TowerMechanic.DIRECTIONAL:
					var beam_w: float = tdef.special_param \
						if tdef.special_param > 0 else 20.0
					effectiveness = minf(beam_w / (2.0 * tdef.range_radius), 0.3)
				elif tdef.mechanic == Enums.TowerMechanic.BURST_AOE:
					effectiveness = 0.8  ## Discrete bursts, might miss
				candidates.append({"type": ttype,
					"eff_dmg": eff_dmg * effectiveness,
					"cost": tdef.gold_cost})
			## Pick best by effective damage per gold, but skip if best
			## candidate is too weak (fall through to general towers)
			if not candidates.is_empty():
				candidates.sort_custom(func(a, b):
					return a.eff_dmg / maxf(a.cost, 1.0) > b.eff_dmg / maxf(b.cost, 1.0))
				## Minimum effectiveness threshold
				if candidates[0].eff_dmg / maxf(candidates[0].cost, 1.0) > 0.03:
					return candidates[0].type

	return _pick_least_used_general(gs, type_counts, resistance_counts,
		avg_armor, max_armor)


static func _pick_least_used_general(
		gs: GameState, type_counts: Dictionary,
		resistance_counts: Dictionary = {},
		avg_armor: float = 0.0, max_armor: float = 0.0,
		debug: bool = false) -> int:
	var best_type := -1
	var best_score := -999.0

	for ttype in GENERAL_TOWERS:
		if not _is_tower_available(ttype):
			continue
		var tdef: TowerDef = GameData.get_tower_def(ttype)
		if gs.gold < tdef.gold_cost:
			continue
		## Skip battery drainers only if battery would run out too quickly
		if ttype in BATTERY_DRAIN_TOWERS and not has_solar_cell(gs):
			var drain_count := _count_drain_towers(gs)
			var est_drain := (drain_count + 1) * 3.0
			if gs.battery < est_drain * 60.0:
				continue
		## Skip if tower damage can't pierce toughest enemy's armor
		var armor_check: float = maxf(max_armor, avg_armor)
		if armor_check > 0 and tdef.damage > 0:
			var eff_dmg: float = tdef.damage - armor_check
			if eff_dmg < 0:
				continue
		## Penalize tower types whose damage is resisted by many enemies
		## Scale penalty by fraction of enemies that resist, not absolute count
		var resist_raw: float = float(resistance_counts.get(tdef.dmg_cat, 0.0))
		var total_weak: float = 0.0
		for wc in resistance_counts.values():
			total_weak += float(wc)
		var resist_frac: float = resist_raw / maxf(total_weak, 1.0)
		var resist_penalty: float = resist_frac * 10.0  ## 0-10 penalty range
		var existing: int = type_counts.get(ttype, 0)
		## Mechanic effectiveness — DIRECTIONAL beams are narrow,
		## LOCK_ON_BEAM and PASSIVE_AOE deliver full DPS per target
		var mech_mult := 1.0
		if tdef.mechanic == Enums.TowerMechanic.DIRECTIONAL:
			var beam_w: float = tdef.special_param if tdef.special_param > 0 else 20.0
			mech_mult = minf(beam_w / (2.0 * tdef.range_radius), 0.3)
		elif tdef.mechanic == Enums.TowerMechanic.LOCK_ON_BEAM:
			mech_mult = 1.2
		elif tdef.mechanic == Enums.TowerMechanic.PASSIVE_AOE:
			mech_mult = 1.5
		## Score: fewer existing = better, resistance penalty, cheaper = better
		## Bonus for higher effective damage against armored enemies
		var dmg_score: float = maxf(tdef.damage - armor_check, 0.0) * mech_mult * 0.5
		## When armor is high, reduce diversity penalty — duplicating the best
		## DPS tower is optimal since few towers can pierce armor
		var dup_penalty: float = 3.0 if armor_check < 6.0 else 1.0
		var score: float = 10.0 - existing * dup_penalty - resist_penalty - tdef.gold_cost * 0.01 + dmg_score
		if debug:
			print("      [gen] type=%d dmg=%d armor=%.0f mech=%.2f dscore=%.2f resist=%.1f score=%.2f" % [
				ttype, tdef.damage, armor_check, mech_mult, dmg_score, resist_penalty, score])
		if score > best_score:
			best_score = score
			best_type = ttype

	return best_type


static func _count_tower_types(gs: GameState) -> Dictionary:
	var counts: Dictionary = {}
	for tower in gs.get_towers():
		counts[tower.tower_type] = counts.get(tower.tower_type, 0) + 1
	return counts


static func count_dps_towers(gs: GameState) -> int:
	var count := 0
	for tower in gs.get_towers():
		var tdef: TowerDef = GameData.get_tower_tier_def(
			tower.tower_type, tower.tier)
		if tdef.damage > 0:
			count += 1
	return count


static func has_battery_drain(gs: GameState) -> bool:
	for tower in gs.get_towers():
		if tower.tower_type in BATTERY_DRAIN_TOWERS:
			return true
	return false


static func _count_drain_towers(gs: GameState) -> int:
	var count := 0
	for tower in gs.get_towers():
		if tower.tower_type in BATTERY_DRAIN_TOWERS:
			count += 1
	return count


static func has_solar_cell(gs: GameState) -> bool:
	for tower in gs.get_towers():
		if tower.tower_type == Enums.TowerType.SOLAR_CELL_ARRAY:
			return true
	return false


static func estimate_coverage(gs: GameState) -> float:
	var path_cells := 0
	var covered := 0
	for gy in GameState.GRID_ROWS:
		for gx in GameState.GRID_COLS:
			if gs.grid[gy * GameState.GRID_COLS + gx] == 1:
				path_cells += 1
				if _is_path_cell_covered(gs, gx, gy):
					covered += 1
	return float(covered) / maxf(float(path_cells), 1.0)


static func _is_tower_available(ttype: int) -> bool:
	## Check if the tower is unlocked (first 4 always available).
	if ttype < 4:
		return true
	return SaveManager.save.is_tower_available(ttype)
