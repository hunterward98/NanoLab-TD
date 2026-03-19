class_name EntityPool
extends RefCounted

## Object pool for pre-instantiated Node2D entities (enemies, projectiles).
## Avoids repeated instantiate()/queue_free() overhead during gameplay.

var _scene: PackedScene
var _pool: Array[Node2D] = []
var _max_size: int = 150
var _container: Node2D = null
var _active_count: int = 0

func _init(scene: PackedScene, container: Node2D, initial_size: int = 30,
		max_size: int = 150) -> void:
	_scene = scene
	_container = container
	_max_size = max_size
	_preallocate(initial_size)

func _preallocate(count: int) -> void:
	for i in range(count):
		var node: Node2D = _scene.instantiate()
		node.visible = false
		node.process_mode = Node.PROCESS_MODE_DISABLED
		_container.add_child(node)
		_pool.append(node)

## Acquire a node from the pool. Returns null if pool is exhausted and at max.
func acquire() -> Node2D:
	# Try to find a free (invisible) node in the pool
	for node in _pool:
		if not node.visible:
			node.visible = true
			node.process_mode = Node.PROCESS_MODE_INHERIT
			_active_count += 1
			return node

	# Pool exhausted — instantiate if under max
	if _pool.size() < _max_size:
		var node: Node2D = _scene.instantiate()
		node.visible = true
		node.process_mode = Node.PROCESS_MODE_INHERIT
		_container.add_child(node)
		_pool.append(node)
		_active_count += 1
		return node

	return null

## Return a node to the pool, resetting its state.
func release(node: Node2D) -> void:
	if not is_instance_valid(node):
		return
	node.visible = false
	node.process_mode = Node.PROCESS_MODE_DISABLED
	node.position = Vector2.ZERO
	_reset_entity(node)
	_active_count -= 1

## Reset entity-specific state so it can be cleanly reused.
func _reset_entity(node: Node2D) -> void:
	if node.has_method("_clear_status"):
		node._clear_status()
	# Reset common enemy properties if they exist
	if "current_hp" in node:
		node.current_hp = 0.0
	if "distance_traveled" in node:
		node.distance_traveled = 0.0
	if "waypoint_index" in node:
		node.waypoint_index = 1

## Number of currently active (visible) entities.
func get_active_count() -> int:
	return _active_count

## Total pool size (active + inactive).
func get_pool_size() -> int:
	return _pool.size()

## Free all pooled nodes. Call when leaving a level.
func clear() -> void:
	for node in _pool:
		if is_instance_valid(node):
			node.queue_free()
	_pool.clear()
	_active_count = 0
