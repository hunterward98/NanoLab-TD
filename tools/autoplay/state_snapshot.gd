extends RefCounted

## Serializable snapshot of game state for MCTS rollouts.
## Captures enough state to resume a simulation from a given point.

const _Self := preload("res://tools/autoplay/state_snapshot.gd")


var grid: Array[int] = []
var gold: int = 0
var battery: float = 0.0
var battery_max: float = 0.0
var lives: int = 0
var lives_max: int = 0
var current_wave: int = 0
var current_group: int = 0
var enemies_spawned: int = 0
var spawning_active: bool = false
var wave_delay_timer: float = 0.0
var spawn_timer: float = 0.0
var enemies_alive: int = 0
var enemies_killed: int = 0
var phase: int = 0
var breach_count: int = 0

## Tower positions and types (for rebuilding)
var towers: Array[Dictionary] = []  ## [{type, gx, gy, tier}]

## Enemy positions and state (simplified)
var enemies: Array[Dictionary] = []  ## [{type, pos, path_index, hp, distance, waypoint}]


static func capture(gs: GameState) -> RefCounted:
	var snap: RefCounted = _Self.new()
	snap.grid = gs.grid.duplicate()
	snap.gold = gs.gold
	snap.battery = gs.battery
	snap.battery_max = gs.battery_max
	snap.lives = gs.lives
	snap.lives_max = gs.lives_max
	snap.current_wave = gs.current_wave
	snap.current_group = gs.current_group
	snap.enemies_spawned = gs.enemies_spawned
	snap.spawning_active = gs.spawning_active
	snap.wave_delay_timer = gs.wave_delay_timer
	snap.spawn_timer = gs.spawn_timer
	snap.enemies_alive = gs.enemies_alive
	snap.enemies_killed = gs.enemies_killed
	snap.phase = gs.phase
	snap.breach_count = gs.breach_count

	for tower in gs.get_towers():
		snap.towers.append({
			"type": tower.tower_type,
			"gx": tower.grid_x,
			"gy": tower.grid_y,
			"tier": tower.tier,
		})

	for enemy in gs.get_enemies():
		if enemy.is_queued_for_deletion():
			continue
		snap.enemies.append({
			"type": enemy.enemy_type,
			"pos": enemy.position,
			"path_index": enemy.path_index,
			"hp": enemy.current_hp,
			"distance": enemy.distance_traveled,
			"waypoint": enemy.waypoint_index,
		})

	return snap


func restore(gs: GameState) -> void:
	## Restore scalar state
	gs.grid = grid.duplicate()
	gs.gold = gold
	gs.battery = battery
	gs.battery_max = battery_max
	gs.lives = lives
	gs.lives_max = lives_max
	gs.current_wave = current_wave
	gs.current_group = current_group
	gs.enemies_spawned = enemies_spawned
	gs.spawning_active = spawning_active
	gs.wave_delay_timer = wave_delay_timer
	gs.spawn_timer = spawn_timer
	gs.enemies_alive = enemies_alive
	gs.enemies_killed = enemies_killed
	gs.phase = phase
	gs.breach_count = breach_count

	## Clear existing entities
	for child in gs.tower_container.get_children():
		gs.tower_container.remove_child(child)
		child.free()
	for child in gs.enemy_container.get_children():
		gs.enemy_container.remove_child(child)
		child.free()

	## Rebuild towers
	for t in towers:
		TowerActions.place_tower(gs, t.type, t.gx, t.gy)
		if t.tier > 0:
			TowerActions.upgrade_tower(gs, t.gx, t.gy, t.tier)

	## Rebuild enemies
	for e in enemies:
		var enemy := GameSystems.spawn_enemy_at(gs, e.type, e.pos,
			e.path_index, e.distance)
		enemy.current_hp = e.hp
		enemy.waypoint_index = e.waypoint

	## Fix enemies_alive (spawn functions increment it)
	gs.enemies_alive = enemies_alive
