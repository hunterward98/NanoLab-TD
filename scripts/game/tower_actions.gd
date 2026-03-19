class_name TowerActions
extends RefCounted

## Try to place a tower at grid position; returns true if placed
static func place_tower(gs: GameState, type: int, gx: int, gy: int) -> bool:
	if not GameState.grid_in_bounds(gx, gy):
		return false
	if gs.grid[gy * GameState.GRID_COLS + gx] != 0:
		return false

	var tdef: TowerDef = GameData.get_tower_def(type)

	# Double-wide towers occupy (gx, gy) and (gx+1, gy)
	if tdef.double_wide:
		if gx + 1 >= GameState.GRID_COLS:
			return false
		if gs.grid[gy * GameState.GRID_COLS + gx + 1] != 0:
			return false

	if gs.gold < tdef.gold_cost:
		return false

	gs.gold -= tdef.gold_cost
	gs.grid[gy * GameState.GRID_COLS + gx] = 2
	if tdef.double_wide:
		gs.grid[gy * GameState.GRID_COLS + gx + 1] = 2

	# Create tower node
	var tower_scene := preload("res://scenes/game/tower_node.tscn")
	var tower: Node2D = tower_scene.instantiate()
	tower.tower_type = type
	tower.tier = 0
	tower.grid_x = gx
	tower.grid_y = gy
	tower.position = GameState.grid_to_world(gx, gy)

	# Auto-aim directional towers toward the nearest path point
	if tdef.mechanic == Enums.TowerMechanic.DIRECTIONAL:
		tower.direction_angle = _best_aim_along_path(gs, tower.position)

	gs.tower_container.add_child(tower)
	return true

## Sell a tower at grid position; returns gold refunded
static func sell_tower(gs: GameState, gx: int, gy: int) -> int:
	if not GameState.grid_in_bounds(gx, gy):
		return 0
	if gs.grid[gy * GameState.GRID_COLS + gx] != 2:
		return 0

	var refund := 0
	var to_remove: Node2D = null

	for tower in gs.get_towers():
		if tower.grid_x == gx and tower.grid_y == gy:
			var base_cost: int = GameData.get_tower_def(tower.tower_type).gold_cost
			var total_invested := base_cost
			if tower.tier >= Enums.UPGRADE_TIER2:
				total_invested += GameData.get_tower_tier_def(tower.tower_type, Enums.UPGRADE_TIER2).gold_cost
			if tower.tier >= Enums.UPGRADE_PATH_A:
				total_invested += GameData.get_tower_tier_def(tower.tower_type, tower.tier).gold_cost
			refund = total_invested / 2
			to_remove = tower
			break

	if to_remove:
		to_remove.queue_free()
		gs.grid[gy * GameState.GRID_COLS + gx] = 0
		var sdef: TowerDef = GameData.get_tower_def(to_remove.tower_type)
		if sdef.double_wide and gx + 1 < GameState.GRID_COLS:
			gs.grid[gy * GameState.GRID_COLS + gx + 1] = 0
		gs.gold += refund

	return refund

## Upgrade a tower at grid position; returns true if upgraded
static func upgrade_tower(gs: GameState, gx: int, gy: int, target_tier: int) -> bool:
	if not GameState.grid_in_bounds(gx, gy):
		return false
	if gs.grid[gy * GameState.GRID_COLS + gx] != 2:
		return false

	var tower: Node2D = null
	for t in gs.get_towers():
		if t.grid_x == gx and t.grid_y == gy:
			tower = t
			break

	if not tower:
		return false

	# Validate upgrade path
	if target_tier <= tower.tier:
		return false
	if target_tier > 4:
		return false
	if tower.tier == Enums.UPGRADE_BASE and target_tier != Enums.UPGRADE_TIER2:
		return false
	if tower.tier == Enums.UPGRADE_TIER2 and target_tier < Enums.UPGRADE_PATH_A:
		return false
	if tower.tier >= Enums.UPGRADE_PATH_A:
		return false  # Already at max

	# Check path exists
	var num_paths := GameData.get_num_paths(tower.tower_type)
	if target_tier == Enums.UPGRADE_PATH_C and num_paths < 3:
		return false

	var cost := GameData.get_upgrade_cost(tower.tower_type, tower.tier, target_tier)
	if gs.gold < cost:
		return false

	gs.gold -= cost
	tower.tier = target_tier
	tower.on_upgrade()
	return true

## Rotate a directional tower
static func rotate_tower(gs: GameState, gx: int, gy: int, angle: float) -> void:
	for tower in gs.get_towers():
		if tower.grid_x == gx and tower.grid_y == gy:
			tower.direction_angle = angle
			break


## Find the best angle for a directional tower to maximize beam-path overlap.
## Aims at the nearest point on any path segment with a shallow angle
## so the beam intersects as much path as possible.
static func _best_aim_along_path(gs: GameState, pos: Vector2) -> float:
	var best_dist := 1e9
	var best_target := pos + Vector2.RIGHT * 40.0

	for path in gs.paths:
		var wps: Array = path.waypoints
		for i in range(wps.size() - 1):
			var a: Vector2 = wps[i]
			var b: Vector2 = wps[i + 1]
			var seg: Vector2 = b - a
			var seg_len: float = seg.length()
			if seg_len < 1.0:
				continue
			## Find closest point on this segment
			var t: float = clampf(
				(pos - a).dot(seg) / (seg_len * seg_len), 0.0, 1.0)
			var closest: Vector2 = a + seg * t
			var dist: float = pos.distance_to(closest)
			if dist < best_dist:
				best_dist = dist
				## Offset target along enemy travel direction to create
				## a shallow beam angle that intersects more path
				var seg_dir: Vector2 = seg / seg_len
				best_target = closest + seg_dir * minf(dist * 0.5, 30.0)

	var aim: Vector2 = best_target - pos
	return atan2(aim.y, aim.x)
