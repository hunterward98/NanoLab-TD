extends Node2D

## Automated performance stress test.
## Spawns increasing numbers of enemies and measures FPS at each tier.
## Run: ~/.local/bin/godot --headless --path ~/games --scene res://tools/stress_test/stress_test.tscn

const TIERS: Array[int] = [10, 25, 50, 75, 100, 150, 200]
const SETTLE_TIME: float = 2.0
const SAMPLE_FRAMES: int = 60

var _current_tier_idx: int = 0
var _settle_timer: float = 0.0
var _sampling: bool = false
var _frame_times: Array[float] = []
var _enemies: Array[Node2D] = []
var _results: Array[Dictionary] = []
var _enemy_scene: PackedScene = null
var _done: bool = false

func _ready() -> void:
	_enemy_scene = load("res://scenes/game/enemy_node.tscn")
	if _enemy_scene == null:
		_print_error("Could not load enemy scene")
		_finish()
		return
	print("=== NanoLab TD Stress Test ===")
	print("Tiers: %s" % str(TIERS))
	print("")
	_start_tier()

func _process(dt: float) -> void:
	if _done:
		return
	if _sampling:
		_collect_sample(dt)
	else:
		_settle_timer -= dt
		if _settle_timer <= 0:
			_sampling = true
			_frame_times.clear()

func _start_tier() -> void:
	var target_count: int = TIERS[_current_tier_idx]
	_spawn_to_count(target_count)
	_settle_timer = SETTLE_TIME
	_sampling = false
	print("Tier %d: spawning %d enemies..." % [_current_tier_idx + 1, target_count])

func _spawn_to_count(target: int) -> void:
	while _enemies.size() < target:
		var enemy: Node2D = _enemy_scene.instantiate()
		var rand_x: float = randf_range(40.0, 1000.0)
		var rand_y: float = randf_range(80.0, 680.0)
		enemy.position = Vector2(rand_x, rand_y)
		_init_enemy_minimal(enemy)
		add_child(enemy)
		_enemies.append(enemy)

func _init_enemy_minimal(enemy: Node2D) -> void:
	if enemy.has_method("setup"):
		var type: int = randi() % 10  # Use first 10 enemy types
		enemy.setup(type, 0, enemy.position)

func _collect_sample(dt: float) -> void:
	_frame_times.append(dt)
	if _frame_times.size() >= SAMPLE_FRAMES:
		_record_result()
		_advance_tier()

func _record_result() -> void:
	var total: float = 0.0
	var worst: float = 0.0
	for ft in _frame_times:
		total += ft
		if ft > worst:
			worst = ft
	var avg: float = total / _frame_times.size()
	var avg_fps: float = 1.0 / avg if avg > 0 else 0.0
	var worst_fps: float = 1.0 / worst if worst > 0 else 0.0
	var mem_mb: float = OS.get_static_memory_usage() / (1024.0 * 1024.0)
	_results.append({
		"count": _enemies.size(),
		"avg_fps": avg_fps,
		"worst_fps": worst_fps,
		"avg_ms": avg * 1000.0,
		"mem_mb": mem_mb,
	})

func _advance_tier() -> void:
	_current_tier_idx += 1
	if _current_tier_idx >= TIERS.size():
		_print_results()
		_finish()
		return
	_start_tier()

func _print_results() -> void:
	print("")
	print("=== Results ===")
	print("%-10s %-10s %-12s %-10s %-10s" % [
		"Enemies", "Avg FPS", "Worst FPS", "Avg ms", "RAM MB"])
	print("-".repeat(52))
	for r in _results:
		print("%-10d %-10.1f %-12.1f %-10.2f %-10.1f" % [
			r.count, r.avg_fps, r.worst_fps, r.avg_ms, r.mem_mb])
	print("")
	# Pass/fail against targets
	var pass_60: bool = true
	for r in _results:
		if r.count <= 150 and r.avg_fps < 55.0:
			pass_60 = false
	if pass_60:
		print("PASS: 60 FPS maintained at 150 enemies")
	else:
		print("WARN: FPS dropped below 55 at or under 150 enemies")

func _finish() -> void:
	_done = true
	# Clean up
	for enemy in _enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	_enemies.clear()
	# Quit after a short delay so output flushes
	get_tree().create_timer(0.5).timeout.connect(_quit)

func _quit() -> void:
	get_tree().quit()

func _print_error(msg: String) -> void:
	push_error("StressTest: " + msg)
	print("ERROR: " + msg)
