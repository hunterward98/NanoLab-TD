class_name EnemyAbilities
extends RefCounted

## Extracted from game_systems.gd — Phase 3: Enemy Ability Update

static func update(gs: GameState, dt: float) -> void:
	var spawns: Array = []
	for enemy in gs.get_enemies():
		var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
		if enemy.status.get("silenced", false):
			continue
		_process_enemy(gs, enemy, edef, dt, spawns)

	for sr in spawns:
		GameSystems.spawn_enemy_at(gs, sr.type, sr.pos, sr.path_index, sr.progress)

static func _process_enemy(gs: GameState, enemy: Node2D, edef: EnemyDef,
		dt: float, spawns: Array) -> void:
	_mutate_at_half(enemy, edef)
	_toxin_trail(gs, enemy, edef)
	_periodic_shield(enemy, edef, dt)
	_regeneration(enemy, edef, dt)
	_disable_tower(gs, enemy, edef)
	_unkillable(enemy, edef, dt)
	_hemorrhage(enemy, edef, spawns)
	_infect_tower(gs, enemy, edef)
	_create_nodes(enemy, edef, spawns)
	_require_debuff(enemy, edef, dt)
	_phase_shift(enemy, edef, dt, spawns)
	_range_debuff(gs, enemy, edef)

static func _mutate_at_half(enemy: Node2D, edef: EnemyDef) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.MUTATE_AT_HALF):
		return
	if enemy.mutated:
		return
	if enemy.current_hp <= enemy.max_hp * 0.5:
		enemy.mutated = true
		enemy.armor += 5

static func _toxin_trail(gs: GameState, enemy: Node2D, edef: EnemyDef) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.TOXIN_TRAIL):
		return
	for tower in gs.get_towers():
		if enemy.position.distance_to(tower.position) <= edef.ability_param:
			tower.fire_rate_debuff = 0.25
			tower.fire_rate_debuff_timer = 3.0

static func _periodic_shield(enemy: Node2D, edef: EnemyDef, dt: float) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.PERIODIC_SHIELD):
		return
	enemy.ability_timer += dt
	if not enemy.shielded and enemy.ability_timer >= edef.ability_param:
		enemy.shielded = true
		enemy.ability_timer = 0
		enemy.ability_timer2 = 2.0
		## Grant shield HP equal to 30% of max HP
		var shield_hp: float = enemy.max_hp * 0.3
		enemy.shield = shield_hp
		enemy.shield_max = shield_hp
	if enemy.shielded:
		## Clear shield if HP was depleted by damage
		if enemy.shield <= 0:
			enemy.shielded = false
			enemy.shield = 0.0
			enemy.ability_timer = 0
			return
		enemy.ability_timer2 -= dt
		if enemy.ability_timer2 <= 0:
			enemy.shielded = false
			enemy.shield = 0.0
			enemy.ability_timer = 0

static func _regeneration(enemy: Node2D, edef: EnemyDef, dt: float) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.REGENERATION):
		return
	if enemy.current_hp < enemy.max_hp and enemy.current_hp > 0:
		enemy.current_hp += edef.regen_rate * dt
		enemy.current_hp = minf(enemy.current_hp, enemy.max_hp)

static func _disable_tower(gs: GameState, enemy: Node2D, edef: EnemyDef) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.DISABLE_TOWER):
		return
	for tower in gs.get_towers():
		if enemy.position.distance_to(tower.position) <= edef.ability_param:
			tower.active = false

static func _unkillable(enemy: Node2D, edef: EnemyDef, dt: float) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.UNKILLABLE):
		return
	if enemy.status.get("frozen", false):
		enemy.ability_timer += dt
		if enemy.ability_timer >= edef.ability_param:
			enemy.current_hp = 0
	else:
		enemy.ability_timer = 0
		if enemy.current_hp <= 0:
			enemy.current_hp = 1

static func _hemorrhage(enemy: Node2D, edef: EnemyDef, spawns: Array) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.HEMORRHAGE):
		return
	var interval: float = edef.ability_param
	while enemy.last_hp_milestone - enemy.current_hp >= interval and enemy.current_hp > 0:
		enemy.last_hp_milestone -= interval
		spawns.append({"type": edef.spawn_type, "pos": enemy.position,
			"path_index": enemy.path_index, "progress": enemy.distance_traveled})

static func _infect_tower(gs: GameState, enemy: Node2D, edef: EnemyDef) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.INFECT_TOWER):
		return
	for tower in gs.get_towers():
		if enemy.position.distance_to(tower.position) <= edef.ability_param:
			tower.active = false

static func _create_nodes(enemy: Node2D, edef: EnemyDef, spawns: Array) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.CREATE_NODES):
		return
	var interval: float = edef.ability_param
	while enemy.distance_traveled - enemy.distance_milestone >= interval:
		enemy.distance_milestone += interval
		spawns.append({"type": Enums.EnemyType.POX_NODE, "pos": enemy.position,
			"path_index": enemy.path_index, "progress": enemy.distance_traveled})

static func _require_debuff(enemy: Node2D, edef: EnemyDef, dt: float) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.REQUIRE_DEBUFF):
		return
	if not enemy.vulnerable:
		if enemy.status.get("mark_bonus", 0.0) > 0 and enemy.status.get("catalyzed", false):
			enemy.vulnerable = true
			enemy.vulnerable_timer = edef.ability_param
		else:
			if enemy.current_hp < enemy.max_hp * 0.99:
				enemy.current_hp = enemy.max_hp
	else:
		enemy.vulnerable_timer -= dt
		if enemy.vulnerable_timer <= 0:
			enemy.vulnerable = false

static func _phase_shift(enemy: Node2D, edef: EnemyDef, dt: float,
		spawns: Array) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.PHASE_SHIFT):
		return
	var new_phase := 0
	if enemy.current_hp <= enemy.max_hp / 3.0:
		new_phase = 2
	elif enemy.current_hp <= enemy.max_hp * 2.0 / 3.0:
		new_phase = 1
	if new_phase != enemy.phase:
		enemy.phase = new_phase
		if new_phase == 2:
			for i in 3:
				var offset := Vector2((i * 20 - 20), 0)
				spawns.append({"type": Enums.EnemyType.RHINOVIRUS,
					"pos": enemy.position + offset,
					"path_index": enemy.path_index, "progress": enemy.distance_traveled})
	if enemy.phase >= 1 and enemy.current_hp > 0 and enemy.current_hp < enemy.max_hp:
		enemy.current_hp += edef.regen_rate * dt
		enemy.current_hp = minf(enemy.current_hp, enemy.max_hp)


static func _range_debuff(gs: GameState, enemy: Node2D, edef: EnemyDef) -> void:
	if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.RANGE_DEBUFF):
		return
	## Reduce range of towers within ability_param radius
	var radius: float = edef.ability_param
	for tower in gs.get_towers():
		if enemy.position.distance_to(tower.position) <= radius:
			tower.range_debuff = maxf(tower.range_debuff, 60.0)
			tower.range_debuff_timer = 0.5
