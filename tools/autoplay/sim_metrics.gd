extends RefCounted

## Collects per-run metrics during automated gameplay simulation.

## Economy snapshots at each wave start
var gold_curve: Array[int] = []
var battery_curve: Array[float] = []
var lives_curve: Array[int] = []

## DPS estimate at each wave start
var dps_curve: Array[float] = []

## Breach timeline: {wave: int, enemy_type: int, lives_lost: int}
var breach_timeline: Array[Dictionary] = []

## Tower actions
var tower_placements: Array[Dictionary] = []   ## {type, tier, gx, gy, wave}
var tower_upgrades: Array[Dictionary] = []     ## {type, from_tier, to_tier, wave}
var tower_sells: Array[Dictionary] = []        ## {type, tier, gx, gy, wave}

## Ability usage
var ability_uses: Array[Dictionary] = []  ## {type, wave, pos_x, pos_y}

## Per-wave timing
var wave_clear_times: Array[float] = []  ## Seconds to clear each wave

## Damage dealt by category
var total_damage_by_type: Dictionary = {}  ## DamageCategory -> float

## Enemy kills by type
var enemy_kills_by_type: Dictionary = {}  ## EnemyType -> int

## Frame counter
var total_frames: int = 0
var slow_frames: int = 0  ## Frames where step took >16ms

## Final result
var won: bool = false
var stars: int = 0
var final_gold: int = 0
var final_lives: int = 0
var enemies_killed: int = 0


func snapshot_wave_start(gs: GameState) -> void:
	gold_curve.append(gs.gold)
	battery_curve.append(gs.battery)
	lives_curve.append(gs.lives)
	dps_curve.append(_estimate_dps(gs))


func record_breach(wave: int, enemy_type: int, lives_lost: int) -> void:
	breach_timeline.append({
		"wave": wave, "enemy_type": enemy_type, "lives_lost": lives_lost,
	})


func record_placement(ttype: int, gx: int, gy: int, wave: int) -> void:
	tower_placements.append({
		"type": ttype, "gx": gx, "gy": gy, "wave": wave,
	})


func record_upgrade(ttype: int, from_tier: int, to_tier: int, wave: int) -> void:
	tower_upgrades.append({
		"type": ttype, "from_tier": from_tier, "to_tier": to_tier, "wave": wave,
	})


func record_sell(ttype: int, tier: int, gx: int, gy: int, wave: int) -> void:
	tower_sells.append({
		"type": ttype, "tier": tier, "gx": gx, "gy": gy, "wave": wave,
	})


func record_ability(atype: int, wave: int, pos: Vector2) -> void:
	ability_uses.append({
		"type": atype, "wave": wave, "pos_x": pos.x, "pos_y": pos.y,
	})


func finalize(gs: GameState) -> void:
	won = gs.phase == Enums.GamePhase.WON
	stars = gs.star_rating
	final_gold = gs.gold
	final_lives = gs.lives
	enemies_killed = gs.enemies_killed


func _estimate_dps(gs: GameState) -> float:
	var total_dps := 0.0
	for tower in gs.get_towers():
		var tdef: TowerDef = GameData.get_tower_tier_def(tower.tower_type, tower.tier)
		if tdef.fire_rate > 0:
			total_dps += tdef.damage / tdef.fire_rate
	return total_dps


func get_tower_type_usage() -> Dictionary:
	var usage: Dictionary = {}
	for p in tower_placements:
		var t: int = p.type
		usage[t] = usage.get(t, 0) + 1
	return usage


func to_dict() -> Dictionary:
	return {
		"won": won, "stars": stars,
		"final_gold": final_gold, "final_lives": final_lives,
		"enemies_killed": enemies_killed,
		"total_frames": total_frames, "slow_frames": slow_frames,
		"gold_curve": gold_curve, "battery_curve": battery_curve,
		"lives_curve": lives_curve, "dps_curve": dps_curve,
		"breach_timeline": breach_timeline,
		"tower_placements": tower_placements,
		"tower_upgrades": tower_upgrades,
		"tower_sells": tower_sells,
		"ability_uses": ability_uses,
		"wave_clear_times": wave_clear_times,
		"total_damage_by_type": total_damage_by_type,
		"enemy_kills_by_type": enemy_kills_by_type,
	}
