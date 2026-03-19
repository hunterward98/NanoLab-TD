extends Node

## Main entry point for the automated QA system.
## Run: godot --headless --path ~/games --scene res://tools/autoplay/runner/autoplay_runner.tscn
##   -- --mode=heuristic --levels=all
##   -- --mode=genetic --level=15 --generations=100
##   -- --mode=mcts --level=15 --iterations=200
##   -- --mode=qa --output=tools/autoplay/results/latest.json
##   -- --mode=full --levels=all --output=tools/autoplay/results/

const _SimHarness := preload("res://tools/autoplay/sim_harness.gd")
const _HeuristicBot := preload("res://tools/autoplay/heuristic/heuristic_bot.gd")
const _InvariantChecker := preload("res://tools/autoplay/qa/invariant_checker.gd")
const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")
const _BugDetector := preload("res://tools/autoplay/bugs/bug_detector.gd")
const _GeneticBot := preload("res://tools/autoplay/genetic/genetic_bot.gd")
const _MCTSBot := preload("res://tools/autoplay/mcts/mcts_bot.gd")
const _StateVerifier := preload("res://tools/autoplay/qa/state_verifier.gd")
const _CoverageTracker := preload("res://tools/autoplay/qa/state_coverage_tracker.gd")
const _StateModel := preload("res://tools/autoplay/qa/state_machine_model.gd")

var _mode: String = "heuristic"
var _levels: Array[int] = []
var _output_dir: String = "res://tools/autoplay/results"
var _generations: int = 100
var _population: int = 50
var _iterations: int = 200
var _unlock_all: bool = true  ## Unlock all towers/upgrades for testing
var _debug_bot: bool = false


func _ready() -> void:
	_parse_args()
	if _unlock_all:
		_unlock_all_research()
	print("=== NanoLab TD Automated QA ===")
	print("Mode: %s | Levels: %s" % [_mode, _format_levels()])

	match _mode:
		"heuristic":
			_run_heuristic()
		"genetic":
			_run_genetic()
		"mcts":
			_run_mcts()
		"qa":
			_run_qa()
		"state-verify":
			_run_state_verify()
		"full":
			_run_heuristic()
			_run_qa()
		_:
			print("Unknown mode: %s" % _mode)
			print("Valid modes: heuristic, genetic, mcts, qa, state-verify, full")

	get_tree().quit()


func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--mode="):
			_mode = arg.substr(7)
		elif arg.begins_with("--levels="):
			_levels = _parse_levels(arg.substr(9))
		elif arg.begins_with("--level="):
			_levels = [int(arg.substr(8))]
		elif arg.begins_with("--output="):
			_output_dir = arg.substr(9)
		elif arg.begins_with("--generations="):
			_generations = int(arg.substr(14))
		elif arg.begins_with("--population="):
			_population = int(arg.substr(13))
		elif arg.begins_with("--iterations="):
			_iterations = int(arg.substr(13))
		elif arg == "--no-unlock":
			_unlock_all = false
		elif arg == "--debug":
			_debug_bot = true

	if _levels.is_empty():
		for i in range(1, 101):
			_levels.append(i)


func _parse_levels(s: String) -> Array[int]:
	var result: Array[int] = []
	if s == "all":
		for i in range(1, 101):
			result.append(i)
		return result
	if "-" in s:
		var parts := s.split("-")
		if parts.size() == 2:
			for i in range(int(parts[0]), int(parts[1]) + 1):
				result.append(i)
			return result
	result.append(int(s))
	return result


func _unlock_all_research() -> void:
	## Unlock all towers, upgrades, and abilities for balance testing.
	var sd: SaveData = SaveManager.save
	for i in SaveData.MAX_TOWERS:
		sd.tower_unlocked[i] = true
		sd.tower_tier2[i] = true
		sd.tower_path[i] = [true, true, true]
	for i in SaveData.MAX_ABILITIES:
		sd.ability_unlocked[i] = true
	## Global research bonuses — max out for full balance testing
	sd.battery_upgrades = 4
	sd.gold_upgrades = 4
	sd.range_upgrades = 4
	sd.reward_upgrades = 4
	print("[Autoplay] All towers, upgrades, and abilities unlocked")


func _run_heuristic() -> void:
	print("\n--- Heuristic Bot ---")
	var bot := _HeuristicBot.new()
	bot._debug = _debug_bot
	var all_results: Array[Dictionary] = []
	var wins := 0
	var total_stars := 0

	for level_num in _levels:
		var result := _run_level_with_bot(level_num, bot)
		all_results.append(result)
		if result.won:
			wins += 1
			total_stars += result.stars
		var status := "%d★" % result.stars if result.won else "LOST"
		print("  Level %d: %s (gold=%d lives=%d kills=%d frames=%d)" % [
			level_num, status, result.gold_left, result.lives_left,
			result.enemies_killed, result.frames])

	print("\nHeuristic Summary: %d/%d won, %d total stars" % [
		wins, _levels.size(), total_stars])
	_write_results("heuristic", all_results)


func _run_level_with_bot(level_num: int, bot: RefCounted) -> Dictionary:
	var harness := _SimHarness.new()
	harness.init_level(self, level_num)

	var checker := _InvariantChecker.new()
	var dt := 1.0 / 60.0
	var max_frames := 60 * 60 * 10  ## 10 minutes at 60fps
	var last_decision_wave := -1
	var frames_since_decision := 0
	const DECISION_INTERVAL := 60  ## Re-evaluate every second

	## Initial decision during PREP — spend as much gold as possible
	bot.on_wave_start(harness.gs, 0)
	_execute_bot_loop(harness, bot)
	last_decision_wave = 0

	for frame in max_frames:
		## Bot decisions at wave boundaries
		if harness.is_wave_boundary() and harness.gs.current_wave != last_decision_wave:
			last_decision_wave = harness.gs.current_wave
			frames_since_decision = 0
			bot.on_wave_start(harness.gs, harness.gs.current_wave)
			_execute_bot_loop(harness, bot)
		elif frames_since_decision >= DECISION_INTERVAL:
			## Periodic re-evaluation (spend accumulated gold)
			frames_since_decision = 0
			_execute_bot_loop(harness, bot)

		harness.step(dt)
		frames_since_decision += 1

		## Check invariants every frame
		checker.check(harness.gs, level_num, harness.gs.current_wave, frame)

		if harness.is_done():
			break

	var result: Dictionary = harness.get_result()
	result["bugs"] = checker.get_violations_dicts()
	bot.on_game_end(harness.gs, result.won)
	harness.cleanup()
	return result


func _execute_bot_loop(harness: RefCounted, bot: RefCounted) -> void:
	## Call bot repeatedly until it has nothing more to do.
	## Each action is executed immediately so state is fresh for the next call.
	for _attempt in 20:  ## Safety limit
		var actions: Array = bot.get_actions(harness.gs, harness.metrics)
		if actions.is_empty():
			break
		var any_succeeded := false
		for action in actions:
			var ok: bool = harness.execute_action(action)
			if _debug_bot:
				print("    %s %s (gold=%d)" % [
					"OK" if ok else "FAIL", action, harness.gs.gold])
			if ok:
				any_succeeded = true
		if not any_succeeded:
			break  ## All actions failed, stop trying


func _run_genetic() -> void:
	print("\n--- Genetic Algorithm ---")
	var bot: RefCounted = _GeneticBot.new()
	bot.population_size = _population
	bot.generations = _generations
	var all_results: Array[Dictionary] = []

	for level_num in _levels:
		print("  Level %d:" % level_num)
		var result: Dictionary = bot.run(self, level_num)
		all_results.append(result)
		var status := "%d★" % result.stars if result.won else "LOST"
		print("  Level %d: %s (fitness=%.0f)" % [level_num, status, result.fitness])

	_write_results("genetic", all_results)


func _run_mcts() -> void:
	print("\n--- Monte Carlo Tree Search ---")
	var all_results: Array[Dictionary] = []

	for level_num in _levels:
		var bot: RefCounted = _MCTSBot.new()
		bot.iterations = _iterations
		print("  Level %d:" % level_num)
		var result: Dictionary = bot.run(self, level_num)
		all_results.append(result)
		var status := "%d★" % result.stars if result.won else "LOST"
		print("  Level %d: %s (decisions=%d)" % [
			level_num, status, result.get("decisions", 0)])

	_write_results("mcts", all_results)


func _run_qa() -> void:
	print("\n--- Quality Tests ---")
	var detector: RefCounted = _BugDetector.new()
	var db_path := ProjectSettings.globalize_path("res://tools/autoplay/bugs.json")
	var results: Dictionary = detector.run_all(self, db_path)

	print("\n  QA Summary:")
	print("    Edge cases: %d bugs" % results.get("edge_cases", 0))
	print("    Save/load: %d bugs" % results.get("save_load", 0))
	print("    Achievements: %d bugs" % results.get("achievements", 0))
	print("    Audio: %d bugs" % results.get("audio", 0))
	print("    Locale: %d bugs" % results.get("locale", 0))
	print("    Scene flow: %d bugs" % results.get("scene_flow", 0))
	print("    Pacing: %d bugs" % results.get("pacing", 0))
	print("    UI logic: %d bugs" % results.get("ui_logic", 0))
	print("    Total: %d bugs" % results.get("total_bugs", 0))
	print("    DB: %s" % results.get("bug_summary", ""))


func _run_state_verify() -> void:
	print("\n--- State Machine Verification ---")
	var bot := _HeuristicBot.new()
	var coverage := _CoverageTracker.new()

	## Load cumulative coverage if exists
	var coverage_path := ProjectSettings.globalize_path(
		_output_dir + "/coverage.json")
	coverage.load_from_file(coverage_path)

	var total_violations := 0

	for level_num in _levels:
		var verifier := _StateVerifier.new()
		verifier.coverage_tracker = coverage
		coverage.on_run_start()

		var result := _run_level_with_state_verify(level_num, bot, verifier)
		var vcount: int = verifier.get_violations().size()
		total_violations += vcount
		coverage.on_run_end()

		var status := "%d★" % result.stars if result.won else "LOST"
		var bug_str := " [%d violations]" % vcount if vcount > 0 else ""
		print("  Level %d: %s%s" % [level_num, status, bug_str])

		## Print violations for this level
		for bug in verifier.get_violations():
			var sname: String = _BugReport.Severity.keys()[bug.severity]
			print("    [%s] %s" % [sname, bug.title])

	## Save coverage
	coverage.save_to_file(coverage_path)

	## Print coverage summary
	print("\n" + coverage.get_coverage_summary())
	print("\nTotal violations: %d across %d levels" % [
		total_violations, _levels.size()])


func _run_level_with_state_verify(level_num: int, bot: RefCounted,
		verifier: RefCounted) -> Dictionary:
	var harness := _SimHarness.new()
	harness.init_level(self, level_num)

	var checker := _InvariantChecker.new()
	var dt := 1.0 / 60.0
	var max_frames := 60 * 60 * 10
	var last_decision_wave := -1
	var frames_since_decision := 0
	const DECISION_INTERVAL := 60

	bot.on_wave_start(harness.gs, 0)
	_execute_bot_loop(harness, bot)
	last_decision_wave = 0

	for frame in max_frames:
		if harness.is_wave_boundary() and harness.gs.current_wave != last_decision_wave:
			last_decision_wave = harness.gs.current_wave
			frames_since_decision = 0
			bot.on_wave_start(harness.gs, harness.gs.current_wave)
			_execute_bot_loop(harness, bot)
		elif frames_since_decision >= DECISION_INTERVAL:
			frames_since_decision = 0
			_execute_bot_loop(harness, bot)

		harness.step(dt)
		frames_since_decision += 1

		## State machine verification every frame
		verifier.verify_frame(harness.gs, level_num,
			harness.gs.current_wave, frame)

		## Also record cross-layer combos periodically
		if frame % 60 == 0 and verifier.coverage_tracker:
			verifier.coverage_tracker.record_combo(harness.gs)

		## Existing invariant checks
		checker.check(harness.gs, level_num, harness.gs.current_wave, frame)

		if harness.is_done():
			break

	var result: Dictionary = harness.get_result()
	result["state_violations"] = verifier.get_violations_dicts()
	result["invariant_bugs"] = checker.get_violations_dicts()
	bot.on_game_end(harness.gs, result.won)
	harness.cleanup()
	return result


func _write_results(mode_name: String, results: Array[Dictionary]) -> void:
	var output_path := _output_dir + "/%s_results.json" % mode_name
	## Ensure absolute path for res:// prefix
	if output_path.begins_with("res://"):
		output_path = ProjectSettings.globalize_path(output_path)

	var data := {"mode": mode_name, "results": results,
		"timestamp": Time.get_datetime_string_from_system(true)}
	var json_str := JSON.stringify(data, "  ")

	var dir := output_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)

	var file := FileAccess.open(output_path, FileAccess.WRITE)
	if file:
		file.store_string(json_str)
		file.close()
		print("\nResults written to: %s" % output_path)
	else:
		print("\nWARNING: Could not write results to: %s" % output_path)


func _format_levels() -> String:
	if _levels.size() >= 100:
		return "all (1-100)"
	if _levels.size() == 1:
		return str(_levels[0])
	return "%d-%d" % [_levels[0], _levels[-1]]
