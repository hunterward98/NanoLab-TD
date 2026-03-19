class_name TowerMechanics
extends RefCounted

## Extracted from game_systems.gd — tower mechanic match arms + new mechanics

static func update(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, eff_fire_rate: float, eff_range: float,
		dt: float) -> void:
	match tdef.mechanic:
		Enums.TowerMechanic.PASSIVE_AOE:
			_passive_aoe(gs, tower, tdef, eff_damage, eff_range, dt)
		Enums.TowerMechanic.TARGETED_CONE:
			_targeted_cone(gs, tower, tdef, eff_damage, eff_fire_rate, eff_range, dt)
		Enums.TowerMechanic.KNOCKBACK_AURA:
			_knockback_aura(gs, tower, tdef, eff_fire_rate, eff_range, dt)
		Enums.TowerMechanic.LOCK_ON_BEAM:
			_lock_on_beam(gs, tower, tdef, eff_damage, eff_range, dt)
		Enums.TowerMechanic.BURST_AOE:
			_burst_aoe(gs, tower, tdef, eff_damage, eff_fire_rate, eff_range, dt)
		Enums.TowerMechanic.ZONE_DROP:
			_zone_drop(gs, tower, tdef, eff_damage, eff_fire_rate, eff_range, dt)
		Enums.TowerMechanic.SLOW_AURA:
			_slow_aura(gs, tower, tdef, eff_range, dt)
		Enums.TowerMechanic.DIRECTIONAL:
			_directional(gs, tower, tdef, eff_damage, eff_range, dt)
		Enums.TowerMechanic.DART_SHOOTER:
			_dart_shooter(gs, tower, tdef, eff_damage, eff_fire_rate, eff_range, dt)
		Enums.TowerMechanic.BATTERY_GEN:
			pass  # Handled in tower_update
		Enums.TowerMechanic.CHAIN_LIGHTNING:
			_chain_lightning(gs, tower, tdef, eff_damage, eff_fire_rate, eff_range, dt)
		Enums.TowerMechanic.DEPLOY_SWARM:
			_deploy_swarm(gs, tower, tdef, eff_damage, eff_fire_rate, eff_range, dt)
		Enums.TowerMechanic.TETHER_BEAM:
			_tether_beam(gs, tower, tdef, eff_damage, eff_range, dt)

static func _passive_aoe(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, eff_range: float, dt: float) -> void:
	# Skip Steam Pipeline
	if tower.tower_type == Enums.TowerType.AUTOCLAVE \
			and tower.tier == Enums.UPGRADE_PATH_B:
		return
	for enemy in gs.get_enemies():
		if tower.position.distance_to(enemy.position) <= eff_range:
			var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
			var dmg := Damage.calc_damage(eff_damage * dt, tdef.dmg_cat,
				enemy.current_hp, enemy.armor, edef, enemy.status, dt)
			Damage.apply_damage_shielded(gs, enemy, dmg)
			if tdef.special_param2 > 0:
				enemy.status.sterilized = true
				enemy.status.sterilize_timer = 2.0

static func _targeted_cone(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, eff_fire_rate: float, eff_range: float,
		dt: float) -> void:
	tower.attack_timer -= dt
	if tower.attack_timer > 0:
		return
	var target := GameSystems._find_target(gs, tower.position, eff_range, Enums.TargetMode.FIRST)
	if not target:
		return
	var dir: Vector2 = (target.position - tower.position).normalized()
	var cone_angle: float = tdef.special_param if tdef.special_param > 0 else 0.5
	gs.events.append({"type": Enums.GameEventType.TOWER_FIRED,
		"pos": tower.position, "pos2": target.position, "color": tdef.color})
	for enemy in gs.get_enemies():
		var dist := tower.position.distance_to(enemy.position)
		if dist > eff_range:
			continue
		var to_e: Vector2 = (enemy.position - tower.position).normalized()
		if dir.dot(to_e) >= cos(cone_angle):
			var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
			var dmg := Damage.calc_damage(eff_damage, tdef.dmg_cat,
				enemy.current_hp, enemy.armor, edef, enemy.status)
			Damage.apply_damage_shielded(gs, enemy, dmg)
	tower.attack_timer = eff_fire_rate

static func _knockback_aura(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_fire_rate: float, eff_range: float, dt: float) -> void:
	tower.attack_timer -= dt
	if tower.attack_timer > 0:
		return
	var push_force: float = tdef.special_param if tdef.special_param > 0 else 40.0
	for enemy in gs.get_enemies():
		var dist := tower.position.distance_to(enemy.position)
		if dist <= eff_range and dist > 0:
			enemy.distance_traveled -= push_force
			enemy.distance_traveled = maxf(enemy.distance_traveled, 0.0)
			## Recalculate waypoint_index from new distance_traveled
			_recalc_waypoint(gs, enemy)
			if tdef.damage > 0:
				var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
				var dmg := Damage.calc_damage(tdef.damage * 0.1, tdef.dmg_cat,
					enemy.current_hp, enemy.armor, edef, {})
				Damage.apply_damage_shielded(gs, enemy, dmg)
	tower.attack_timer = eff_fire_rate

static func _lock_on_beam(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, eff_range: float, dt: float) -> void:
	var lock_on_time: float = tdef.special_param if tdef.special_param > 0 else 0.3
	if is_instance_valid(tower.current_target):
		if tower.position.distance_to(tower.current_target.position) > eff_range:
			tower.current_target = null
	else:
		tower.current_target = null
	if not tower.current_target:
		tower.current_target = GameSystems._find_target(gs, tower.position, eff_range, Enums.TargetMode.STRONGEST)
		tower.attack_timer = 0
	if not is_instance_valid(tower.current_target):
		return
	tower.attack_timer += dt
	if tower.attack_timer < lock_on_time:
		return
	var drain: float = tdef.battery_drain * (1.0 - tower.drain_reduction)
	gs.battery -= drain * dt
	gs.battery = maxf(gs.battery, 0.0)
	var target: Node2D = tower.current_target
	var edef: EnemyDef = GameData.get_enemy_def(target.enemy_type)
	var dmg := Damage.calc_damage(eff_damage * dt, tdef.dmg_cat,
		target.current_hp, target.armor, edef, target.status, dt)
	Damage.apply_damage_shielded(gs, target, dmg)
	_lock_on_chain(gs, tower, tdef, eff_damage, dt)

static func _lock_on_chain(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, dt: float) -> void:
	var chain_count := int(tdef.special_param2)
	if chain_count <= 0:
		return
	var target: Node2D = tower.current_target
	var chain_dmg := eff_damage * 0.6
	var chained := 0
	for enemy in gs.get_enemies():
		if enemy == target or chained >= chain_count:
			continue
		if target.position.distance_to(enemy.position) <= 80.0:
			var cedef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
			var cd := Damage.calc_damage(chain_dmg * dt, tdef.dmg_cat,
				enemy.current_hp, enemy.armor, cedef, enemy.status, dt)
			Damage.apply_damage_shielded(gs, enemy, cd)
			chained += 1

static func _burst_aoe(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, eff_fire_rate: float, eff_range: float,
		dt: float) -> void:
	# Pressure Chamber continuous damage
	if tdef.special_param > 0:
		for enemy in gs.get_enemies():
			if tower.position.distance_to(enemy.position) <= eff_range:
				var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
				var dmg := Damage.calc_damage(tdef.special_param * dt / 3.0, tdef.dmg_cat,
					enemy.current_hp, enemy.armor, edef, enemy.status, dt)
				Damage.apply_damage_shielded(gs, enemy, dmg)
	tower.attack_timer -= dt
	if tower.attack_timer > 0:
		return
	for enemy in gs.get_enemies():
		if tower.position.distance_to(enemy.position) <= eff_range:
			var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
			var dmg := Damage.calc_damage(eff_damage, tdef.dmg_cat,
				enemy.current_hp, enemy.armor, edef, enemy.status)
			Damage.apply_damage_shielded(gs, enemy, dmg)
	tower.attack_timer = eff_fire_rate

static func _zone_drop(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, eff_fire_rate: float, eff_range: float,
		dt: float) -> void:
	tower.attack_timer -= dt
	if tower.attack_timer > 0:
		return
	var target := GameSystems._find_target(gs, tower.position, eff_range, Enums.TargetMode.FIRST)
	if not target:
		return
	var zone_radius: float = tdef.special_param if tdef.special_param > 0 else 35.0
	var zone_duration: float = tdef.special_param2 if tdef.special_param2 > 0 else 3.0
	var zone_scene := preload("res://scenes/game/zone_node.tscn")
	var zone: Node2D = zone_scene.instantiate()
	zone.setup(eff_damage, zone_radius, zone_duration, tdef.dmg_cat,
		Color(tdef.color, 0.31))
	## Catalytic Agent (Pipette Dropper Path B) applies catalyze debuff
	if tower.tower_type == Enums.TowerType.PIPETTE_DROPPER \
			and tower.tier == Enums.UPGRADE_PATH_B:
		zone.catalyze = true
	## Corrosive Reagent (Pipette Dropper Path A) shreds armor
	if tower.tower_type == Enums.TowerType.PIPETTE_DROPPER \
			and tower.tier == Enums.UPGRADE_PATH_A:
		zone.armor_shred = 5.0
	zone.position = target.position
	gs.zone_container.add_child(zone)
	gs.events.append({"type": Enums.GameEventType.TOWER_FIRED,
		"pos": tower.position, "pos2": target.position, "color": tdef.color})
	tower.attack_timer = eff_fire_rate

static func _slow_aura(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_range: float, dt: float) -> void:
	var slow_pct: float = tdef.slow_percent if tdef.slow_percent > 0 else 0.20
	for enemy in gs.get_enemies():
		if tower.position.distance_to(enemy.position) <= eff_range:
			if enemy.status.get("slow_percent", 0.0) < slow_pct:
				enemy.status.slow_percent = slow_pct
			enemy.status.slow_timer = 0.5
	_slow_aura_burst(gs, tower, tdef, eff_range, dt)

static func _slow_aura_burst(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_range: float, dt: float) -> void:
	# Flash Freeze / EMP Pulse
	if (tower.tower_type == Enums.TowerType.CRYOGENIC_COOLER \
			and tower.tier == Enums.UPGRADE_PATH_A and tdef.special_param > 0) \
			or (tower.tower_type == Enums.TowerType.MAGNETIC_STIRRER \
			and tower.tier == Enums.UPGRADE_PATH_A and tdef.special_param > 0):
		tower.attack_timer -= dt
		if tower.attack_timer <= 0:
			for enemy in gs.get_enemies():
				if tower.position.distance_to(enemy.position) <= eff_range:
					enemy.status.frozen = true
					enemy.status.freeze_timer = tdef.special_param
			tower.attack_timer = tdef.fire_rate
			if tower.tower_type == Enums.TowerType.MAGNETIC_STIRRER:
				gs.battery -= tdef.battery_drain
				gs.battery = maxf(gs.battery, 0.0)

static func _directional(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, eff_range: float, dt: float) -> void:
	var angle: float = tower.direction_angle
	var dir := Vector2(cos(angle), sin(angle))
	var beam_width: float = tdef.special_param if tdef.special_param > 0 else 20.0
	var is_cone: bool = tower.tier == Enums.UPGRADE_PATH_A and tdef.special_param > 30.0
	for enemy in gs.get_enemies():
		var to_enemy: Vector2 = enemy.position - tower.position
		var dist: float = to_enemy.length()
		if dist > eff_range or dist < 1.0:
			continue
		var in_area := _check_directional_area(dir, to_enemy, beam_width, is_cone, tdef)
		if in_area:
			var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
			var dmg := Damage.calc_damage(eff_damage * dt, tdef.dmg_cat,
				enemy.current_hp, enemy.armor, edef, enemy.status, dt)
			Damage.apply_damage_shielded(gs, enemy, dmg)
			if tdef.special_param2 > 0 and enemy.status.get("dot_timer", 0.0) <= 0:
				enemy.status.dot_damage = tdef.special_param2
				enemy.status.dot_timer = 3.0
				enemy.status.dot_category = Enums.DamageCategory.HEAT

static func _check_directional_area(dir: Vector2, to_enemy: Vector2,
		beam_width: float, is_cone: bool, tdef: TowerDef) -> bool:
	var n: Vector2 = to_enemy.normalized()
	if is_cone:
		var cone_half := tdef.special_param * PI / 360.0
		return n.dot(dir) >= cos(cone_half)
	else:
		if n.dot(dir) < 0:
			return false
		var perp := absf(dir.x * to_enemy.y - dir.y * to_enemy.x)
		return perp < beam_width

static func _dart_shooter(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, eff_fire_rate: float, eff_range: float,
		dt: float) -> void:
	tower.attack_timer -= dt
	if tower.attack_timer > 0:
		return
	var target := GameSystems._find_target(gs, tower.position, eff_range, Enums.TargetMode.STRONGEST)
	if not target:
		return
	## Deal damage
	var edef: EnemyDef = GameData.get_enemy_def(target.enemy_type)
	var dmg := Damage.calc_damage(eff_damage, tdef.dmg_cat,
		target.current_hp, target.armor, edef, target.status)
	Damage.apply_damage_shielded(gs, target, dmg)
	## Apply mark (bonus damage from other sources)
	target.status.mark_bonus = tdef.special_param if tdef.special_param > 0 else 0.2
	target.status.mark_timer = tdef.special_param2 if tdef.special_param2 > 0 else 4.0
	if tower.tier == Enums.UPGRADE_PATH_B:
		target.status.silenced = true
		target.status.silence_timer = target.status.mark_timer
	gs.events.append({"type": Enums.GameEventType.TOWER_FIRED,
		"pos": tower.position, "pos2": target.position, "color": tdef.color})
	tower.attack_timer = eff_fire_rate

# --- New Mechanic: Chain Lightning ---
static func _chain_lightning(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, eff_fire_rate: float, eff_range: float,
		dt: float) -> void:
	tower.attack_timer -= dt
	if tower.attack_timer > 0:
		return
	var target := GameSystems._find_target(gs, tower.position, eff_range, Enums.TargetMode.FIRST)
	if not target:
		return
	# Hit primary target
	var edef: EnemyDef = GameData.get_enemy_def(target.enemy_type)
	var dmg := Damage.calc_damage(eff_damage, tdef.dmg_cat,
		target.current_hp, target.armor, edef, target.status)
	Damage.apply_damage_shielded(gs, target, dmg)
	gs.events.append({"type": Enums.GameEventType.TOWER_FIRED,
		"pos": tower.position, "pos2": target.position, "color": tdef.color})
	# Chain jumps — special_param = max jumps, special_param2 = damage falloff per jump
	var max_jumps := int(tdef.special_param) if tdef.special_param > 0 else 3
	var falloff: float = tdef.special_param2 if tdef.special_param2 > 0 else 0.7
	_chain_jump(gs, target, tdef, eff_damage, max_jumps, falloff)
	tower.attack_timer = eff_fire_rate

static func _chain_jump(gs: GameState, source: Node2D, tdef: TowerDef,
		base_dmg: float, jumps_left: int, falloff: float) -> void:
	var hit: Array = [source]
	var current: Node2D = source
	var chain_dmg := base_dmg
	for _i in jumps_left:
		chain_dmg *= falloff
		var best: Node2D = null
		var best_dist := 100.0  # Chain jump radius
		for enemy in gs.get_enemies():
			if enemy in hit:
				continue
			var dist: float = current.position.distance_to(enemy.position)
			if dist < best_dist:
				best = enemy
				best_dist = dist
		if not best:
			break
		var edef: EnemyDef = GameData.get_enemy_def(best.enemy_type)
		var dmg := Damage.calc_damage(chain_dmg, tdef.dmg_cat,
			best.current_hp, best.armor, edef, best.status)
		Damage.apply_damage_shielded(gs, best, dmg)
		gs.events.append({"type": Enums.GameEventType.TOWER_HIT,
			"pos": current.position, "pos2": best.position, "color": tdef.color})
		hit.append(best)
		current = best

# --- New Mechanic: Deploy Swarm ---
static func _deploy_swarm(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, eff_fire_rate: float, eff_range: float,
		dt: float) -> void:
	tower.attack_timer -= dt
	if tower.attack_timer > 0:
		return
	var enemies_in_range: Array = []
	for enemy in gs.get_enemies():
		if tower.position.distance_to(enemy.position) <= eff_range:
			enemies_in_range.append(enemy)
	if enemies_in_range.is_empty():
		return
	# special_param = number of swarm projectiles, special_param2 = damage per projectile multiplier
	var swarm_count := int(tdef.special_param) if tdef.special_param > 0 else 4
	var dmg_mult: float = tdef.special_param2 if tdef.special_param2 > 0 else 0.5
	var per_dmg := eff_damage * dmg_mult
	for i in swarm_count:
		var target: Node2D = enemies_in_range[i % enemies_in_range.size()]
		var edef: EnemyDef = GameData.get_enemy_def(target.enemy_type)
		var dmg := Damage.calc_damage(per_dmg, tdef.dmg_cat,
			target.current_hp, target.armor, edef, target.status)
		Damage.apply_damage_shielded(gs, target, dmg)
	gs.events.append({"type": Enums.GameEventType.TOWER_FIRED,
		"pos": tower.position, "pos2": enemies_in_range[0].position, "color": tdef.color})
	tower.attack_timer = eff_fire_rate

# --- New Mechanic: Tether Beam ---
static func _tether_beam(gs: GameState, tower: Node2D, tdef: TowerDef,
		eff_damage: float, eff_range: float, dt: float) -> void:
	# Find another tower of same type within range to form a tether
	var partner: Node2D = null
	for other in gs.get_towers():
		if other == tower:
			continue
		if other.tower_type != tower.tower_type:
			continue
		if tower.position.distance_to(other.position) <= eff_range:
			partner = other
			break
	if not partner:
		return
	# Damage enemies crossing the line between tower and partner
	var a: Vector2 = tower.position
	var b: Vector2 = partner.position
	var ab := b - a
	var link_dist: float = a.distance_to(b)
	if link_dist < 1.0:
		return
	for enemy in gs.get_enemies():
		var ae: Vector2 = enemy.position - a
		var t: float = ae.dot(ab) / (link_dist * link_dist)
		t = clampf(t, 0.0, 1.0)
		var closest: Vector2 = a + ab * t
		if enemy.position.distance_to(closest) <= 20.0:
			var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
			# Apply slow effect from tether
			if tdef.slow_percent > 0:
				if enemy.status.get("slow_percent", 0.0) < tdef.slow_percent:
					enemy.status.slow_percent = tdef.slow_percent
				enemy.status.slow_timer = 0.5
			var dmg := Damage.calc_damage(eff_damage * dt, tdef.dmg_cat,
				enemy.current_hp, enemy.armor, edef, enemy.status, dt)
			Damage.apply_damage_shielded(gs, enemy, dmg)


## Recalculate waypoint_index after knockback changes distance_traveled
static func _recalc_waypoint(gs: GameState, enemy: Node2D) -> void:
	if enemy.path_index < 0 or enemy.path_index >= gs.paths.size():
		return
	var path: Dictionary = gs.paths[enemy.path_index]
	var accum := 0.0
	for i in range(path.segment_lengths.size()):
		accum += path.segment_lengths[i]
		if accum >= enemy.distance_traveled:
			enemy.waypoint_index = i + 1
			return
	enemy.waypoint_index = path.waypoints.size() - 1
