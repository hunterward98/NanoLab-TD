extends RefCounted

## Headless game simulation wrapper for automated play.
## Creates a GameState and steps it frame-by-frame using GameSystems.
## Pattern from tools/balance/balance_verify.gd.

const _SimMetrics := preload("res://tools/autoplay/sim_metrics.gd")
const _BotAction := preload("res://tools/autoplay/bot_action.gd")

var gs: GameState
var metrics: RefCounted  ## SimMetrics
var level_num: int = 0
var frame_count: int = 0
var _parent: Node  ## Must be set before init — containers need a parent in the tree

## Track wave transitions for bot callbacks
var _last_wave: int = -1
var _last_spawning: bool = false
var _wave_start_frame: int = 0


func init_level(parent: Node, lnum: int) -> void:
	_parent = parent
	level_num = lnum
	frame_count = 0
	_last_wave = -1
	_last_spawning = false
	_wave_start_frame = 0

	var level: LevelDef = LevelDB.get_level(lnum)
	gs = GameState.new()
	gs.enemy_container = Node2D.new()
	gs.tower_container = Node2D.new()
	gs.zone_container = Node2D.new()
	_parent.add_child(gs.enemy_container)
	_parent.add_child(gs.tower_container)
	_parent.add_child(gs.zone_container)

	GameSystems.game_init(gs, level)
	metrics = _SimMetrics.new()
	metrics.snapshot_wave_start(gs)


func step(dt: float) -> void:
	if is_done():
		return

	## Detect wave transitions
	if gs.current_wave != _last_wave or (gs.spawning_active and not _last_spawning):
		if gs.spawning_active:
			_wave_start_frame = frame_count
			metrics.snapshot_wave_start(gs)
		_last_wave = gs.current_wave
		_last_spawning = gs.spawning_active

	## Track breaches via events
	for evt in gs.events:
		if evt.type == Enums.GameEventType.ENEMY_BREACH:
			metrics.record_breach(gs.current_wave, evt.get("iparam", 0),
				int(evt.get("param", 1.0)))
		elif evt.type == Enums.GameEventType.ENEMY_DEATH:
			var etype: int = evt.get("iparam", 0)
			metrics.enemy_kills_by_type[etype] = \
				metrics.enemy_kills_by_type.get(etype, 0) + 1

	gs.events.clear()

	var start_us := Time.get_ticks_usec()
	GameSystems.game_update(gs, dt)
	var elapsed_us := Time.get_ticks_usec() - start_us

	## In headless mode, queue_free() doesn't process automatically.
	## Manually free queued nodes so child counts stay in sync.
	_flush_queued_frees(gs.enemy_container)
	_flush_queued_frees(gs.tower_container)
	_flush_queued_frees(gs.zone_container)

	frame_count += 1
	metrics.total_frames = frame_count
	if elapsed_us > 16000:
		metrics.slow_frames += 1

	## Track wave clear times
	if _last_spawning and not gs.spawning_active and gs.enemies_alive <= 0:
		var clear_time := (frame_count - _wave_start_frame) * dt
		metrics.wave_clear_times.append(clear_time)


func execute_action(action: RefCounted) -> bool:
	match action.type:
		_BotAction.Type.PLACE:
			var placed := TowerActions.place_tower(gs, action.tower_type,
				action.grid_x, action.grid_y)
			if placed:
				metrics.record_placement(action.tower_type,
					action.grid_x, action.grid_y, gs.current_wave)
			return placed
		_BotAction.Type.UPGRADE:
			var tower := _find_tower(action.grid_x, action.grid_y)
			var from_tier: int = tower.tier if tower else -1
			var upgraded := TowerActions.upgrade_tower(gs,
				action.grid_x, action.grid_y, action.target_tier)
			if upgraded:
				metrics.record_upgrade(tower.tower_type if tower else -1,
					from_tier, action.target_tier, gs.current_wave)
			return upgraded
		_BotAction.Type.SELL:
			var tower := _find_tower(action.grid_x, action.grid_y)
			if tower:
				metrics.record_sell(tower.tower_type, tower.tier,
					action.grid_x, action.grid_y, gs.current_wave)
			TowerActions.sell_tower(gs, action.grid_x, action.grid_y)
			return tower != null
		_BotAction.Type.SKIP:
			return true
	return false


func is_done() -> bool:
	return gs.phase == Enums.GamePhase.WON or gs.phase == Enums.GamePhase.LOST


func is_wave_boundary() -> bool:
	return gs.phase == Enums.GamePhase.PREP or \
		(not gs.spawning_active and gs.enemies_alive <= 0 \
		and gs.current_wave < gs.wave_defs.size())


func get_result() -> Dictionary:
	metrics.finalize(gs)
	return {
		"level": level_num,
		"won": gs.phase == Enums.GamePhase.WON,
		"stars": gs.star_rating,
		"gold_left": gs.gold,
		"lives_left": gs.lives,
		"enemies_killed": gs.enemies_killed,
		"frames": frame_count,
		"metrics": metrics.to_dict(),
	}


func cleanup() -> void:
	for container in [gs.enemy_container, gs.tower_container, gs.zone_container]:
		if is_instance_valid(container):
			for child in container.get_children():
				container.remove_child(child)
				child.free()
			container.queue_free()


func _flush_queued_frees(container: Node2D) -> void:
	if not is_instance_valid(container):
		return
	for child in container.get_children():
		if child.is_queued_for_deletion():
			container.remove_child(child)
			child.free()


func _find_tower(gx: int, gy: int) -> Node2D:
	for tower in gs.get_towers():
		if tower.grid_x == gx and tower.grid_y == gy:
			return tower
	return null
