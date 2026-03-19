extends Node

## Headless balance verification tool
## Run: godot --headless --main-pack res://project.godot -s tools/balance/balance_verify_runner.tscn
## Or set as main scene temporarily and run: godot --headless -- --verify-all
##
## Uses the same GameSystems code as the real game. Autoloads are available
## because we run as a scene, not a --script.

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var solutions_dir := "res://tools/balance/solutions"
	var verify_all := false
	var level_num := -1

	for arg in args:
		if arg == "--verify-all":
			verify_all = true
		elif arg.begins_with("--level="):
			level_num = int(arg.substr(8))
		elif arg.begins_with("--solutions="):
			solutions_dir = arg.substr(12)

	if verify_all:
		_verify_all(solutions_dir)
	elif level_num > 0:
		_verify_level(level_num, solutions_dir)
	else:
		print("Usage: godot --headless -- --verify-all")
		print("       godot --headless -- --level=1")
		print("(Set tools/balance/balance_verify.tscn as main scene first)")

	get_tree().quit()

func _verify_all(solutions_dir: String) -> void:
	var passed := 0
	var failed := 0
	var skipped := 0

	for i in range(1, 61):
		var path := "%s/level_%02d.json" % [solutions_dir, i]
		if not FileAccess.file_exists(path):
			skipped += 1
			continue
		if _verify_level(i, solutions_dir):
			passed += 1
		else:
			failed += 1

	print("\n=== Balance Verification ===")
	print("Passed: %d  Failed: %d  Skipped: %d" % [passed, failed, skipped])
	if failed > 0:
		print("FAIL")
	else:
		print("PASS")

func _verify_level(level_num: int, solutions_dir: String) -> bool:
	var path := "%s/level_%02d.json" % [solutions_dir, level_num]
	if not FileAccess.file_exists(path):
		print("Level %d: no solution file" % level_num)
		return false

	var file := FileAccess.open(path, FileAccess.READ)
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		print("Level %d: invalid JSON" % level_num)
		return false
	var solution: Dictionary = json.data
	file.close()

	# Load level
	var level: LevelDef = LevelDB.get_level(level_num)
	var gs := GameState.new()

	# Create mock containers (added to tree so they process)
	gs.enemy_container = Node2D.new()
	gs.tower_container = Node2D.new()
	gs.zone_container = Node2D.new()
	add_child(gs.enemy_container)
	add_child(gs.tower_container)
	add_child(gs.zone_container)

	GameSystems.game_init(gs, level)

	# Apply tower placements from solution
	var placements: Array = solution.get("placements", [])
	for p in placements:
		var tower_type: int = p.get("type", 0)
		var gx: int = p.get("x", 0)
		var gy: int = p.get("y", 0)
		# Force placement (unlimited gold for verification)
		var tdef: TowerDef = GameData.get_tower_def(tower_type)
		gs.gold += tdef.gold_cost
		TowerActions.place_tower(gs, tower_type, gx, gy)

	# Simulate at 60fps for up to 10 minutes
	var dt := 1.0 / 60.0
	var max_frames := 60 * 60 * 10
	for frame in max_frames:
		GameSystems.game_update(gs, dt)
		if gs.phase == Enums.GamePhase.WON or gs.phase == Enums.GamePhase.LOST:
			break

	var expected_result: String = solution.get("result", "win")
	var expected_stars: int = solution.get("min_stars", 1)

	var actual_result := "win" if gs.phase == Enums.GamePhase.WON else "loss"
	var pass_result := actual_result == expected_result
	var pass_stars := gs.star_rating >= expected_stars or expected_result == "loss"

	var status := "PASS" if pass_result and pass_stars else "FAIL"
	print("Level %d: %s (result=%s stars=%d, expected=%s min_stars=%d)" % [
		level_num, status, actual_result, gs.star_rating, expected_result, expected_stars])

	# Cleanup
	gs.enemy_container.queue_free()
	gs.tower_container.queue_free()
	gs.zone_container.queue_free()

	return pass_result and pass_stars
