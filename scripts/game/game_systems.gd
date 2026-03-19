class_name GameSystems
extends RefCounted

## 9-phase game update loop, translated from game_session.cpp
## Tower mechanics extracted to TowerMechanics class.
## Enemy abilities extracted to EnemyAbilities class.

# --- Initialization ---
static func game_init(gs: GameState, level: LevelDef) -> void:
	gs.init_grid()
	_build_paths(gs, level.paths)
	_mark_path_cells(gs)

	# Apply blocked cells
	for bc in level.blocked_cells:
		var bx: int = bc[0]
		var by: int = bc[1]
		if GameState.grid_in_bounds(bx, by) and gs.grid[by * GameState.GRID_COLS + bx] == 0:
			gs.grid[by * GameState.GRID_COLS + bx] = 3

	gs.wave_defs = level.waves
	gs.current_wave = 0
	gs.current_group = 0
	gs.enemies_spawned = 0
	gs.spawn_timer = 0.0
	gs.wave_delay_timer = level.waves[0].delay if not level.waves.is_empty() else 0.0
	gs.spawning_active = false
	gs.enemies_alive = 0

	gs.gold = SaveManager.save.apply_gold_bonus(level.starting_gold)
	var battery_cap: float = SaveManager.save.apply_battery_bonus(level.battery_capacity)
	gs.battery = battery_cap
	gs.battery_max = battery_cap
	gs.lives = level.starting_lives
	gs.lives_max = level.starting_lives

	gs.phase = Enums.GamePhase.PREP
	gs.prep_timer = gs.wave_delay_timer
	gs.has_tower_selected = false
	gs.selected_tower_type = Enums.TowerType.HALOGEN_LAMP
	gs.hover_gx = -1
	gs.hover_gy = -1
	gs.hover_valid = false
	gs.enemies_killed = 0
	gs.total_waves = level.waves.size()
	gs.star_rating = 0
	gs.breach_count = 0
	gs.events.clear()

# --- Main Update ---
static func game_update(gs: GameState, dt: float) -> void:
	if gs.phase == Enums.GamePhase.WON or gs.phase == Enums.GamePhase.LOST:
		return
	wave_update(gs, dt)
	path_update(gs, dt)
	EnemyAbilities.update(gs, dt)
	tower_update(gs, dt)
	tower_buff_update(gs, dt)
	steam_pipeline_update(gs, dt)
	zone_update(gs, dt)
	status_update(gs, dt)
	death_update(gs, dt)

# --- Path Setup ---
static func _build_paths(gs: GameState, path_defs: Array) -> void:
	gs.paths.clear()
	for pdef in path_defs:
		var path := {"waypoints": [] as Array[Vector2], "segment_lengths": [] as Array[float], "total_length": 0.0}
		for wp in pdef:
			path.waypoints.append(GameState.grid_to_world(wp[0], wp[1]))
		var total := 0.0
		for i in range(path.waypoints.size() - 1):
			var seg_len: float = path.waypoints[i].distance_to(path.waypoints[i + 1])
			path.segment_lengths.append(seg_len)
			total += seg_len
		path.total_length = total
		gs.paths.append(path)

static func _mark_path_cells(gs: GameState) -> void:
	for path in gs.paths:
		for i in range(path.waypoints.size() - 1):
			var a: Vector2 = path.waypoints[i]
			var b: Vector2 = path.waypoints[i + 1]
			var seg_len: float = a.distance_to(b)
			var steps := int(seg_len / (GameState.CELL_SIZE * 0.25)) + 2
			for s in range(steps + 1):
				var t := float(s) / float(steps)
				var p := a.lerp(b, t)
				var gc := GameState.world_to_grid(p)
				if GameState.grid_in_bounds(gc.x, gc.y):
					gs.grid[gc.y * GameState.GRID_COLS + gc.x] = 1

# --- Spawn ---
static func spawn_enemy(gs: GameState, type: int, path_index: int) -> Node2D:
	var edef: EnemyDef = GameData.get_enemy_def(type)
	var path: Dictionary = gs.paths[path_index]
	var enemy_scene := preload("res://scenes/game/enemy_node.tscn")
	var enemy: Node2D = enemy_scene.instantiate()
	enemy.setup(type, path_index, path.waypoints[0])
	gs.enemy_container.add_child(enemy)
	gs.enemies_alive += 1
	return enemy

static func spawn_enemy_at(gs: GameState, type: int, pos: Vector2,
		path_index: int, path_progress: float) -> Node2D:
	var enemy := spawn_enemy(gs, type, path_index)
	enemy.position = pos
	enemy.distance_traveled = path_progress
	if path_index >= 0 and path_index < gs.paths.size():
		var path: Dictionary = gs.paths[path_index]
		var accum := 0.0
		for i in range(path.segment_lengths.size()):
			accum += path.segment_lengths[i]
			if accum >= path_progress:
				enemy.waypoint_index = i + 1
				break
	return enemy

# --- Phase 1: Wave Update ---
static func wave_update(gs: GameState, dt: float) -> void:
	if gs.phase == Enums.GamePhase.WON or gs.phase == Enums.GamePhase.LOST:
		return
	if gs.current_wave >= gs.wave_defs.size():
		_check_victory(gs)
		return
	var wave: Dictionary = gs.wave_defs[gs.current_wave]
	if not gs.spawning_active:
		_wave_delay(gs, dt)
		return
	_wave_spawn(gs, wave, dt)

static func _check_victory(gs: GameState) -> void:
	if gs.enemies_alive <= 0 and gs.phase == Enums.GamePhase.PLAYING:
		gs.phase = Enums.GamePhase.WON
		if gs.lives >= gs.lives_max:
			gs.star_rating = 3
		elif gs.lives >= gs.lives_max * 3 / 4:
			gs.star_rating = 2
		else:
			gs.star_rating = 1

static func _wave_delay(gs: GameState, dt: float) -> void:
	gs.wave_delay_timer -= dt
	if gs.wave_delay_timer <= 0:
		gs.spawning_active = true
		gs.current_group = 0
		gs.enemies_spawned = 0
		gs.spawn_timer = 0
		if gs.phase == Enums.GamePhase.PREP:
			gs.phase = Enums.GamePhase.PLAYING

static func _wave_spawn(gs: GameState, wave: Dictionary, dt: float) -> void:
	var groups: Array = wave.groups
	if gs.current_group < groups.size():
		var group: Dictionary = groups[gs.current_group]
		gs.spawn_timer -= dt
		if gs.spawn_timer <= 0:
			## Distribute enemies across available paths
			var path_idx: int = gs.enemies_spawned % gs.paths.size()
			spawn_enemy(gs, group.type, path_idx)
			gs.enemies_spawned += 1
			gs.spawn_timer = group.interval
			if gs.enemies_spawned >= group.count:
				gs.current_group += 1
				gs.enemies_spawned = 0
				gs.spawn_timer = 0
	else:
		if gs.enemies_alive <= 0:
			gs.current_wave += 1
			gs.spawning_active = false
			if gs.current_wave < gs.wave_defs.size():
				gs.wave_delay_timer = gs.wave_defs[gs.current_wave].delay

# --- Phase 2: Path Following ---
static func path_update(gs: GameState, dt: float) -> void:
	var enemies := gs.get_enemies()
	var aura_data := _gather_aura_sources(enemies)
	var to_breach: Array = []
	for enemy in enemies:
		_move_enemy(gs, enemy, aura_data, dt, to_breach)
	_process_breaches(gs, to_breach)

static func _gather_aura_sources(enemies: Array) -> Dictionary:
	var data := {"strep_count": 0, "enrage": [] as Array, "speed_buff": [] as Array}
	for enemy in enemies:
		var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
		if enemy.enemy_type == Enums.EnemyType.STREP_CHAIN:
			data.strep_count += 1
		if Enums.has_ability(edef.abilities, Enums.EnemyAbility.ENRAGE_AURA):
			data.enrage.append({"pos": enemy.position, "radius": edef.ability_param})
		if Enums.has_ability(edef.abilities, Enums.EnemyAbility.SPEED_BUFF):
			data.speed_buff.append({"pos": enemy.position, "radius": edef.ability_param,
				"progress": enemy.distance_traveled, "path_index": enemy.path_index})
	return data

static func _calc_enemy_speed(gs: GameState, enemy: Node2D, edef: EnemyDef,
		aura_data: Dictionary) -> float:
	var spd := edef.speed
	var status: Dictionary = enemy.status
	if status.get("slow_percent", 0.0) > 0:
		spd *= (1.0 - status.slow_percent)
	if Enums.has_ability(edef.abilities, Enums.EnemyAbility.CHAIN_LINK) and aura_data.strep_count > 1:
		spd *= (1.0 + edef.ability_param * (aura_data.strep_count - 1))
	if Enums.has_ability(edef.abilities, Enums.EnemyAbility.POWER_SCALING) and gs.breach_count > 0:
		spd *= (1.0 + 0.05 * gs.breach_count)
	for src in aura_data.enrage:
		if enemy.position.distance_to(src.pos) <= src.radius:
			spd *= 1.3
			break
	for src in aura_data.speed_buff:
		if enemy.path_index == src.path_index \
				and enemy.distance_traveled < src.progress \
				and enemy.position.distance_to(src.pos) <= src.radius:
			spd *= 1.2
			break
	return maxf(spd, 0.0)

static func _move_enemy(gs: GameState, enemy: Node2D, aura_data: Dictionary,
		dt: float, to_breach: Array) -> void:
	if enemy.path_index < 0 or enemy.path_index >= gs.paths.size():
		return
	var path: Dictionary = gs.paths[enemy.path_index]
	if enemy.status.get("frozen", false):
		return
	var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
	var spd := _calc_enemy_speed(gs, enemy, edef, aura_data)
	var dist_to_move := spd * dt

	while dist_to_move > 0 and enemy.waypoint_index < path.waypoints.size():
		var target: Vector2 = path.waypoints[enemy.waypoint_index]
		var to_target: Vector2 = target - enemy.position
		var dist_to_wp: float = to_target.length()
		if dist_to_move >= dist_to_wp:
			enemy.position = target
			enemy.distance_traveled += dist_to_wp
			dist_to_move -= dist_to_wp
			enemy.waypoint_index += 1
		else:
			enemy.position += to_target.normalized() * dist_to_move
			enemy.distance_traveled += dist_to_move
			dist_to_move = 0

	# Shadow hop
	enemy.shadow_hop_phase += spd * dt * 0.5
	if enemy.shadow_hop_phase > TAU:
		enemy.shadow_hop_phase -= TAU
	var hop_height := (sin(enemy.shadow_hop_phase) + 1.0) * 0.5
	enemy.shadow_scale = 1.0 + hop_height * 0.4

	if enemy.waypoint_index >= path.waypoints.size():
		to_breach.append(enemy)

static func _process_breaches(gs: GameState, to_breach: Array) -> void:
	for enemy in to_breach:
		if not is_instance_valid(enemy):
			continue
		var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
		var life_dmg := edef.life_damage
		if Enums.has_ability(edef.abilities, Enums.EnemyAbility.POWER_SCALING):
			life_dmg = int(life_dmg * (1.0 + 0.10 * gs.breach_count))
		gs.lives -= life_dmg
		gs.breach_count += 1
		gs.enemies_alive -= 1
		gs.events.append({"type": Enums.GameEventType.ENEMY_BREACH,
			"pos": enemy.position, "color": edef.color, "param": float(life_dmg)})
		enemy.queue_free()
		if gs.lives <= 0:
			gs.lives = 0
			gs.phase = Enums.GamePhase.LOST

# --- Phase 4: Tower Update ---
static func tower_update(gs: GameState, dt: float) -> void:
	for tower in gs.get_towers():
		var tdef: TowerDef = GameData.get_tower_tier_def(tower.tower_type, tower.tier)
		if not _tower_battery_check(gs, tower, tdef, dt):
			continue
		var eff_damage: float = tdef.damage * tower.damage_mult
		var eff_fire_rate := tdef.fire_rate
		if tower.fire_rate_mult > 1.0 and eff_fire_rate > 0:
			eff_fire_rate /= tower.fire_rate_mult
		if tower.fire_rate_debuff > 0 and eff_fire_rate > 0:
			eff_fire_rate /= (1.0 - tower.fire_rate_debuff)
		var eff_range: float = SaveManager.save.apply_range_bonus(tdef.range_radius)
		eff_range = maxf(eff_range - tower.range_debuff, 20.0)
		TowerMechanics.update(gs, tower, tdef, eff_damage, eff_fire_rate, eff_range, dt)

static func _tower_battery_check(gs: GameState, tower: Node2D,
		tdef: TowerDef, dt: float) -> bool:
	## Respect disable timer (TOXIC_DEATH)
	if tower.disable_timer > 0:
		tower.disable_timer -= dt
		tower.active = false
		return false
	if tdef.battery_drain > 0 and gs.battery <= 0:
		tower.active = false
		return false
	tower.active = true
	if tdef.battery_drain > 0 and tdef.mechanic != Enums.TowerMechanic.LOCK_ON_BEAM:
		var drain: float = tdef.battery_drain * (1.0 - tower.drain_reduction)
		gs.battery -= drain * dt
		gs.battery = maxf(gs.battery, 0.0)
	if tdef.battery_drain < 0:
		gs.battery += (-tdef.battery_drain) * dt
		gs.battery = minf(gs.battery, gs.battery_max)
		_solar_cell_specials(gs, tower, tdef, dt)
		return false
	return true

static func _solar_cell_specials(gs: GameState, tower: Node2D,
		tdef: TowerDef, dt: float) -> void:
	# Capacitor Bank (Path A)
	if tower.tower_type == Enums.TowerType.SOLAR_CELL_ARRAY \
			and tower.tier == Enums.UPGRADE_PATH_A:
		if tower.ability_active:
			tower.ability_timer -= dt
			var cap_range: float = SaveManager.save.apply_range_bonus(tdef.range_radius)
			for other_tower in gs.get_towers():
				if tower.position.distance_to(other_tower.position) <= cap_range:
					other_tower.fire_rate_mult = 1.5
					other_tower.damage_mult = 1.25
					other_tower.buff_timer = 0.5
			if tower.ability_timer <= 0:
				tower.ability_active = false
		if tower.ability_cooldown > 0:
			tower.ability_cooldown -= dt
	# Wireless Charger (Path B)
	if tower.tower_type == Enums.TowerType.SOLAR_CELL_ARRAY \
			and tower.tier == Enums.UPGRADE_PATH_B:
		var wc_range: float = SaveManager.save.apply_range_bonus(tdef.range_radius)
		for other_tower in gs.get_towers():
			if tower.position.distance_to(other_tower.position) <= wc_range:
				other_tower.drain_reduction = tdef.special_param
				other_tower.drain_reduce_timer = 0.5

# --- Phase 5: Tower Buff Decay ---
static func tower_buff_update(gs: GameState, dt: float) -> void:
	for tower in gs.get_towers():
		if tower.buff_timer > 0:
			tower.buff_timer -= dt
			if tower.buff_timer <= 0:
				tower.fire_rate_mult = 1.0
				tower.damage_mult = 1.0
		if tower.drain_reduce_timer > 0:
			tower.drain_reduce_timer -= dt
			if tower.drain_reduce_timer <= 0:
				tower.drain_reduction = 0.0
		if tower.fire_rate_debuff_timer > 0:
			tower.fire_rate_debuff_timer -= dt
			if tower.fire_rate_debuff_timer <= 0:
				tower.fire_rate_debuff = 0.0
		if tower.range_debuff_timer > 0:
			tower.range_debuff_timer -= dt
			if tower.range_debuff_timer <= 0:
				tower.range_debuff = 0.0

# --- Phase 6: Steam Pipeline ---
static func steam_pipeline_update(gs: GameState, dt: float) -> void:
	var nodes: Array = []
	for tower in gs.get_towers():
		if tower.tower_type == Enums.TowerType.AUTOCLAVE \
				and tower.tier == Enums.UPGRADE_PATH_B and tower.active:
			var tdef: TowerDef = GameData.get_tower_tier_def(tower.tower_type, tower.tier)
			var sr: float = SaveManager.save.apply_range_bonus(tdef.range_radius)
			nodes.append({"pos": tower.position, "range": sr})
	for i in range(nodes.size()):
		for j in range(i + 1, nodes.size()):
			_steam_link_damage(gs, nodes[i], nodes[j], dt)

static func _steam_link_damage(gs: GameState, n1: Dictionary,
		n2: Dictionary, dt: float) -> void:
	var link_dist: float = n1.pos.distance_to(n2.pos)
	if link_dist > n1.range or link_dist < 1.0:
		return
	var a: Vector2 = n1.pos
	var b: Vector2 = n2.pos
	var ab := b - a
	for enemy in gs.get_enemies():
		var ae: Vector2 = enemy.position - a
		var t: float = ae.dot(ab) / (link_dist * link_dist)
		t = clampf(t, 0.0, 1.0)
		var closest: Vector2 = a + ab * t
		if enemy.position.distance_to(closest) <= 15.0:
			var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
			var dmg := Damage.calc_damage(20.0 * dt, Enums.DamageCategory.HEAT,
				enemy.current_hp, enemy.armor, edef, enemy.status, dt)
			Damage.apply_damage_shielded(gs, enemy, dmg)

# --- Phase 7: Zone Update ---
static func zone_update(gs: GameState, dt: float) -> void:
	for zone in gs.get_zones():
		zone.duration -= dt
		if zone.duration <= 0:
			zone.queue_free()
			continue
		for enemy in gs.get_enemies():
			if zone.position.distance_to(enemy.position) <= zone.zone_radius:
				var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
				var dmg := Damage.calc_damage(zone.damage_per_sec * dt, zone.dmg_cat,
					enemy.current_hp, enemy.armor, edef, enemy.status, dt)
				Damage.apply_damage_shielded(gs, enemy, dmg)
				if zone.catalyze:
					enemy.status.catalyzed = true
					enemy.status.catalyze_timer = 2.0
				if zone.armor_shred > 0:
					enemy.status.armor_reduction = maxf(
						enemy.status.get("armor_reduction", 0.0), zone.armor_shred)
					enemy.status.armor_reduce_timer = 2.0

# --- Phase 8: Status Effect Decay ---
static func status_update(gs: GameState, dt: float) -> void:
	for enemy in gs.get_enemies():
		var s: Dictionary = enemy.status
		_decay_dot(gs, enemy, s, dt)
		_decay_timers(s, dt)

static func _decay_dot(gs: GameState, enemy: Node2D, s: Dictionary,
		dt: float) -> void:
	if s.get("dot_timer", 0.0) <= 0:
		return
	var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
	var dmg := Damage.calc_damage(s.dot_damage * dt, s.dot_category,
		enemy.current_hp, enemy.armor, edef, s, dt)
	Damage.apply_damage_shielded(gs, enemy, dmg)
	s.dot_timer -= dt
	if s.dot_timer <= 0:
		s.dot_damage = 0.0
		s.dot_timer = 0.0

static func _decay_timers(s: Dictionary, dt: float) -> void:
	if s.get("slow_timer", 0.0) > 0:
		s.slow_timer -= dt
		if s.slow_timer <= 0:
			s.slow_percent = 0.0
			s.slow_timer = 0.0
	if s.get("mark_timer", 0.0) > 0:
		s.mark_timer -= dt
		if s.mark_timer <= 0:
			s.mark_bonus = 0.0
			s.mark_timer = 0.0
	if s.get("sterilize_timer", 0.0) > 0:
		s.sterilize_timer -= dt
		if s.sterilize_timer <= 0:
			s.sterilized = false
	if s.get("catalyze_timer", 0.0) > 0:
		s.catalyze_timer -= dt
		if s.catalyze_timer <= 0:
			s.catalyzed = false
	if s.get("freeze_timer", 0.0) > 0:
		s.freeze_timer -= dt
		if s.freeze_timer <= 0:
			s.frozen = false
	if s.get("silence_timer", 0.0) > 0:
		s.silence_timer -= dt
		if s.silence_timer <= 0:
			s.silenced = false
	if s.get("armor_reduce_timer", 0.0) > 0:
		s.armor_reduce_timer -= dt
		if s.armor_reduce_timer <= 0:
			s.armor_reduction = 0.0

# --- Phase 9: Death ---
static func death_update(gs: GameState, dt: float) -> void:
	var dead: Array = []
	var death_spawns: Array = []
	for enemy in gs.get_enemies():
		if enemy.is_queued_for_deletion():
			continue
		if enemy.current_hp <= 0:
			dead.append(enemy)
			continue
		## Stationary enemies (speed=0) with ability_param as lifespan self-destruct
		var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
		if edef.speed <= 0 and edef.ability_param > 0:
			enemy.ability_timer += dt
			if enemy.ability_timer >= edef.ability_param:
				dead.append(enemy)
	for enemy in dead:
		_process_death(gs, enemy, death_spawns)
	for ds in death_spawns:
		for i in ds.count:
			var offset := Vector2(i * 15 - (ds.count * 7), i * 5)
			spawn_enemy_at(gs, ds.type, ds.pos + offset, ds.path_index, ds.progress)

static func _process_death(gs: GameState, enemy: Node2D,
		death_spawns: Array) -> void:
	if not is_instance_valid(enemy):
		return
	var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
	if Enums.has_ability(edef.abilities, Enums.EnemyAbility.SPLIT_ON_DEATH) and edef.spawn_count > 0:
		death_spawns.append({"type": edef.spawn_type, "pos": enemy.position,
			"path_index": enemy.path_index, "progress": enemy.distance_traveled, "count": edef.spawn_count})
	if Enums.has_ability(edef.abilities, Enums.EnemyAbility.SPAWN_ON_DEATH) and edef.spawn_count > 0:
		death_spawns.append({"type": edef.spawn_type, "pos": enemy.position,
			"path_index": enemy.path_index, "progress": enemy.distance_traveled, "count": edef.spawn_count})
	if Enums.has_ability(edef.abilities, Enums.EnemyAbility.TOXIC_DEATH):
		for tower in gs.get_towers():
			if enemy.position.distance_to(tower.position) <= edef.ability_param:
				tower.disable_timer = 4.0
				tower.active = false
	var reward: int = int(SaveManager.save.apply_reward_bonus(edef.gold_reward))
	gs.events.append({"type": Enums.GameEventType.ENEMY_DEATH,
		"pos": enemy.position, "color": edef.color, "param": 0.0, "iparam": reward})
	gs.gold += reward
	gs.enemies_killed += 1
	gs.enemies_alive -= 1
	enemy.queue_free()

# --- Targeting ---
static func _find_target(gs: GameState, tower_pos: Vector2,
		range_radius: float, mode: int) -> Node2D:
	var best: Node2D = null
	var best_val := -1.0
	for enemy in gs.get_enemies():
		var dist := tower_pos.distance_to(enemy.position)
		if dist > range_radius:
			continue
		var val := 0.0
		match mode:
			Enums.TargetMode.NEAREST:
				val = -dist
			Enums.TargetMode.FIRST:
				val = enemy.distance_traveled
			Enums.TargetMode.STRONGEST:
				val = enemy.current_hp
			Enums.TargetMode.LAST:
				val = -enemy.distance_traveled
		if best == null or val > best_val:
			best = enemy
			best_val = val
	return best
