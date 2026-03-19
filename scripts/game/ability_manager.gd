class_name AbilityManager
extends RefCounted

## Manages player ability loadout, cooldowns, and activation during gameplay.

const MAX_LOADOUT := 3

## Currently equipped ability types (max 3)
var loadout: Array[int] = []

## Cooldown remaining per ability type (keyed by AbilityType int)
var cooldowns: Dictionary = {}

## Active effect timers for duration-based abilities
var active_effects: Array[Dictionary] = []

func _init() -> void:
	for i in Enums.AbilityType.COUNT:
		cooldowns[i] = 0.0

## Set loadout from save data
func set_loadout(ability_types: Array[int]) -> void:
	loadout.clear()
	for t in ability_types:
		if t >= 0 and t < Enums.AbilityType.COUNT and loadout.size() < MAX_LOADOUT:
			loadout.append(t)

## Tick all cooldowns and active effects (scaled by game speed)
func update(delta: float, speed_mult: float, gs: GameState) -> void:
	var scaled_dt := delta * speed_mult
	for key in cooldowns:
		if cooldowns[key] > 0:
			cooldowns[key] -= scaled_dt
			if cooldowns[key] < 0:
				cooldowns[key] = 0.0
	_update_active_effects(scaled_dt, gs)

## Check if an ability can be used right now
func can_use(type: int, gs: GameState) -> bool:
	if type < 0 or type >= Enums.AbilityType.COUNT:
		return false
	if not loadout.has(type):
		return false
	if cooldowns.get(type, 0.0) > 0:
		return false
	if gs.phase != Enums.GamePhase.PLAYING:
		return false
	return true

## Activate an ability at the given world position
func use_ability(type: int, world_pos: Vector2, gs: GameState) -> bool:
	if not can_use(type, gs):
		return false
	var adef: AbilityDef = GameData.ability_defs[type]
	cooldowns[type] = adef.base_cooldown

	match type:
		Enums.AbilityType.ISO_ALCOHOL_WASH:
			_use_iso_alcohol(world_pos, gs, adef)
		Enums.AbilityType.EMERGENCY_FREEZE:
			_use_emergency_freeze(world_pos, gs, adef)
		Enums.AbilityType.UV_FLASH:
			_use_uv_flash(world_pos, gs, adef)
		Enums.AbilityType.QUARANTINE_BARRIER:
			_use_quarantine_barrier(world_pos, gs, adef)
		Enums.AbilityType.ADRENALINE_SURGE:
			_use_adrenaline_surge(gs, adef)
		Enums.AbilityType.EMERGENCY_POWER:
			_use_emergency_power(gs, adef)

	gs.events.append({
		"type": Enums.GameEventType.ABILITY_USED,
		"pos": world_pos, "color": Color.WHITE,
		"param": 0.0, "iparam": type,
	})
	return true

func get_cooldown_remaining(type: int) -> float:
	return cooldowns.get(type, 0.0)

func get_cooldown_fraction(type: int) -> float:
	if type < 0 or type >= Enums.AbilityType.COUNT:
		return 0.0
	var adef: AbilityDef = GameData.ability_defs[type]
	if adef.base_cooldown <= 0:
		return 0.0
	var remaining: float = cooldowns.get(type, 0.0)
	return clampf(remaining / adef.base_cooldown, 0.0, 1.0)

# --- Ability Implementations ---

func _use_iso_alcohol(pos: Vector2, gs: GameState, adef: AbilityDef) -> void:
	var zone_scene := preload("res://scenes/game/zone_node.tscn")
	var zone: Node2D = zone_scene.instantiate()
	zone.setup(adef.base_damage, adef.base_radius, adef.base_duration,
		adef.dmg_category, Color(0.2, 0.78, 0.31, 0.31))
	zone.position = pos
	gs.zone_container.add_child(zone)
	# Zone handles damage via zone_update; track slow effect separately
	active_effects.append({
		"key": &"iso_alcohol", "timer": adef.base_duration,
		"pos": pos, "radius": adef.base_radius, "slow": adef.slow_percent,
	})

func _use_emergency_freeze(pos: Vector2, gs: GameState, adef: AbilityDef) -> void:
	for enemy in gs.get_enemies():
		var dist: float = pos.distance_to(enemy.position)
		if dist <= adef.base_radius:
			enemy.status.frozen = true
			enemy.status.freeze_timer = adef.base_duration

func _use_uv_flash(pos: Vector2, gs: GameState, adef: AbilityDef) -> void:
	for enemy in gs.get_enemies():
		var dist: float = pos.distance_to(enemy.position)
		if dist <= adef.base_radius:
			var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
			var dmg := Damage.calc_damage(adef.base_damage, adef.dmg_category,
				enemy.current_hp, enemy.armor, edef, enemy.status)
			Damage.apply_damage_shielded(gs, enemy, dmg)
			enemy.status.sterilized = true
			enemy.status.sterilize_timer = 5.0

func _use_quarantine_barrier(pos: Vector2, gs: GameState, adef: AbilityDef) -> void:
	var gc := GameState.world_to_grid(pos)
	var blocked_cells: Array[Vector2i] = []
	# Block the center cell plus adjacent path cells
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			var gx := gc.x + dx
			var gy := gc.y + dy
			if not GameState.grid_in_bounds(gx, gy):
				continue
			var idx := gy * GameState.GRID_COLS + gx
			if gs.grid[idx] == 1:
				gs.grid[idx] = 3
				blocked_cells.append(Vector2i(gx, gy))
	active_effects.append({
		"key": &"barrier", "timer": adef.base_duration,
		"cells": blocked_cells,
	})

func _use_adrenaline_surge(gs: GameState, adef: AbilityDef) -> void:
	for tower in gs.get_towers():
		tower.fire_rate_mult = 1.3
		tower.buff_timer = adef.base_duration
	active_effects.append({
		"key": &"adrenaline", "timer": adef.base_duration,
	})

func _use_emergency_power(gs: GameState, _adef: AbilityDef) -> void:
	gs.battery = gs.battery_max
	for tower in gs.get_towers():
		tower.damage_mult = 1.1
		tower.buff_timer = 5.0

# --- Active Effect Updates ---

func _update_active_effects(dt: float, gs: GameState) -> void:
	var i := active_effects.size() - 1
	while i >= 0:
		var effect: Dictionary = active_effects[i]
		effect.timer -= dt
		# Apply ongoing slow for iso alcohol
		if effect.key == &"iso_alcohol":
			_apply_iso_slow(effect, gs)
		if effect.timer <= 0:
			_expire_effect(effect, gs)
			active_effects.remove_at(i)
		i -= 1

func _apply_iso_slow(effect: Dictionary, gs: GameState) -> void:
	var pos: Vector2 = effect.pos
	var radius: float = effect.radius
	var slow: float = effect.slow
	for enemy in gs.get_enemies():
		var dist: float = pos.distance_to(enemy.position)
		if dist <= radius:
			if enemy.status.get("slow_percent", 0.0) < slow:
				enemy.status.slow_percent = slow
			enemy.status.slow_timer = 0.5

func _expire_effect(effect: Dictionary, gs: GameState) -> void:
	if effect.key == &"barrier":
		var cells: Array = effect.get("cells", [])
		for cell in cells:
			var gx: int = cell.x
			var gy: int = cell.y
			if GameState.grid_in_bounds(gx, gy):
				gs.grid[gy * GameState.GRID_COLS + gx] = 1
