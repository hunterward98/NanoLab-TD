extends Node

## Full visual regression test runner.
## Plays levels via heuristic bot, captures reference screenshots at checkpoints,
## runs visual semantic checks every 60 frames, and compares against references.
##
## Modes:
##   --capture-reference    Capture golden reference screenshots
##   --visual-regression    Compare against saved references
##   --update-reference     Overwrite existing references
##
## Run:
##   ~/.local/bin/godot --path ~/games \
##     --scene res://tools/autoplay/runner/regression_runner.tscn \
##     -- --capture-reference --levels=1-10

const _HeuristicBot := preload("res://tools/autoplay/heuristic/heuristic_bot.gd")
const _BotAction := preload("res://tools/autoplay/bot_action.gd")
const _InputBridge := preload("res://tools/autoplay/runner/bot_input_bridge.gd")
const _VisualRef := preload("res://tools/autoplay/qa/visual_reference.gd")
const _SemanticChecker := preload("res://tools/autoplay/qa/visual_semantic_checker.gd")
const _AssetChecker := preload("res://tools/autoplay/qa/asset_coherence_checker.gd")
const _StateVerifier := preload("res://tools/autoplay/qa/state_verifier.gd")
const _CoverageTracker := preload("res://tools/autoplay/qa/state_coverage_tracker.gd")
const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

## Config (parsed from CLI args)
var _mode: String = "visual-regression"
var _levels: Array[int] = [1]
var _output_dir: String = "res://tools/autoplay/results/regression"

## Runtime
var _bot: RefCounted = null
var _bridge: RefCounted = null
var _visual_ref: RefCounted = null
var _semantic: RefCounted = null
var _verifier: RefCounted = null
var _coverage: RefCounted = null
var _game_scene: Node = null
var _current_level_idx: int = 0
var _frame_count: int = 0
var _phase: int = 0  ## 0=loading, 1=playing, 2=done_level, 3=all_done
var _last_decision_wave: int = -1
var _all_bugs: Array = []
var _level_results: Array = []  ## [{level, bugs, checkpoints_hit}]

## Checkpoint tracking
var _checkpoint_hit: Dictionary = {}
var _wave_1_timer: float = 0.0
const SEMANTIC_CHECK_INTERVAL := 60
const DECISION_INTERVAL := 60
var _frames_since_decision: int = 0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_parse_args()

	print("=== Visual Regression Runner ===")
	print("Mode: %s | Levels: %s" % [_mode, str(_levels)])

	## Run asset coherence check first
	var asset_checker := _AssetChecker.new()
	var asset_bugs: Array = asset_checker.check_all()
	if not asset_bugs.is_empty():
		print("\nAsset coherence issues: %d" % asset_bugs.size())
		for bug in asset_bugs:
			print("  [%s] %s" % [
				_severity_name(bug.severity), bug.title])
		_all_bugs.append_array(asset_bugs)

	## Unlock all towers for testing
	_unlock_all_research()

	## Start first level
	_start_level(_levels[_current_level_idx])


func _process(dt: float) -> void:
	_frame_count += 1

	if _phase == 0 and _frame_count > 15:
		if _game_scene and is_instance_valid(_game_scene) \
				and _game_scene.get("gs") != null:
			_phase = 1
			_on_level_started()

	if _phase == 1:
		_bot_frame(dt)

	if _phase == 1 and _game_scene:
		var gs: GameState = _game_scene.gs
		if gs.phase == Enums.GamePhase.WON or gs.phase == Enums.GamePhase.LOST:
			_phase = 2
			_on_level_ended()


func _bot_frame(dt: float) -> void:
	if _game_scene == null or _game_scene.gs == null:
		return
	var gs: GameState = _game_scene.gs

	## State verification
	_verifier.verify_frame(gs, _levels[_current_level_idx],
		gs.current_wave, _frame_count)

	## Semantic visual checks at 1Hz
	if _frame_count % SEMANTIC_CHECK_INTERVAL == 0:
		_semantic.record_events(gs.events)
		var vp := get_viewport()
		var bugs: Array = _semantic.check_frame(vp, gs, _frame_count)
		_all_bugs.append_array(bugs)

	## Checkpoint detection
	_check_checkpoints(gs)

	## Bot decisions
	if gs.current_wave != _last_decision_wave \
			and gs.phase == Enums.GamePhase.PLAYING:
		_last_decision_wave = gs.current_wave
		_frames_since_decision = 0
		_bot.on_wave_start(gs, gs.current_wave)
		_execute_bot_decisions()
	elif _frames_since_decision >= DECISION_INTERVAL:
		_frames_since_decision = 0
		_execute_bot_decisions()

	_frames_since_decision += 1

	## Track wave 1 combat timer
	if gs.phase == Enums.GamePhase.PLAYING and gs.current_wave >= 1:
		_wave_1_timer += dt


func _check_checkpoints(gs: GameState) -> void:
	var vp := get_viewport()

	## prep_start: first frame of PREP
	if gs.phase == Enums.GamePhase.PREP and not _checkpoint_hit.has("prep_start"):
		_checkpoint_hit["prep_start"] = true
		_all_bugs.append_array(_visual_ref.on_checkpoint("prep_start", vp))

	## wave_1_combat: 3s after wave 1 spawns
	if gs.current_wave >= 1 and _wave_1_timer > 3.0 \
			and not _checkpoint_hit.has("wave_1_combat"):
		_checkpoint_hit["wave_1_combat"] = true
		_all_bugs.append_array(_visual_ref.on_checkpoint("wave_1_combat", vp))

	## mid_game: at wave N/2
	var mid_wave: int = maxi(gs.wave_defs.size() / 2, 1)
	if gs.current_wave >= mid_wave and not _checkpoint_hit.has("mid_game"):
		_checkpoint_hit["mid_game"] = true
		_all_bugs.append_array(_visual_ref.on_checkpoint("mid_game", vp))

	## victory / defeat
	if gs.phase == Enums.GamePhase.WON and not _checkpoint_hit.has("victory"):
		_checkpoint_hit["victory"] = true
		_all_bugs.append_array(_visual_ref.on_checkpoint("victory", vp))
	if gs.phase == Enums.GamePhase.LOST and not _checkpoint_hit.has("defeat"):
		_checkpoint_hit["defeat"] = true
		_all_bugs.append_array(_visual_ref.on_checkpoint("defeat", vp))


func _execute_bot_decisions() -> void:
	if _game_scene == null:
		return
	var gs: GameState = _game_scene.gs
	for _attempt in 20:
		var actions: Array = _bot.get_actions(gs, null)
		if actions.is_empty():
			break
		var any_success := false
		for action in actions:
			var success: bool = _bridge.execute_action(_game_scene, action)
			if success:
				any_success = true
		if not any_success:
			break


func _on_level_started() -> void:
	var level: int = _levels[_current_level_idx]
	print("\n--- Level %d started ---" % level)
	_game_scene.game_speed = 3.0  ## Run fast for regression
	_bot.on_wave_start(_game_scene.gs, 0)
	_execute_bot_decisions()
	_last_decision_wave = 0


func _on_level_ended() -> void:
	var level: int = _levels[_current_level_idx]
	var gs: GameState = _game_scene.gs
	var status := "WON" if gs.phase == Enums.GamePhase.WON else "LOST"
	print("--- Level %d: %s (checkpoints: %d) ---" % [
		level, status, _checkpoint_hit.size()])

	## Collect violations from state verifier
	var violations: Array = _verifier.get_violations()
	_all_bugs.append_array(violations)

	_level_results.append({
		"level": level,
		"status": status,
		"checkpoints": _checkpoint_hit.keys(),
		"bug_count": _all_bugs.size(),
	})

	## Next level or finish
	_current_level_idx += 1
	if _current_level_idx < _levels.size():
		_cleanup_level()
		_start_level(_levels[_current_level_idx])
	else:
		_phase = 3
		_print_final_report()
		get_tree().quit()


func _start_level(level: int) -> void:
	_phase = 0
	_frame_count = 0
	_last_decision_wave = -1
	_frames_since_decision = 0
	_wave_1_timer = 0.0
	_checkpoint_hit.clear()

	_bot = _HeuristicBot.new()
	_bridge = _InputBridge.new()
	_visual_ref = _VisualRef.new()
	_visual_ref.set_level(level)
	_visual_ref.set_mode("capture" if _mode == "capture-reference" else \
		"update" if _mode == "update-reference" else "compare")
	_semantic = _SemanticChecker.new()
	_semantic.set_level(level)
	_verifier = _StateVerifier.new()
	_coverage = _CoverageTracker.new()
	_verifier.coverage_tracker = _coverage
	_coverage.on_run_start()

	get_tree().set_meta("selected_level", level)
	var game_packed := load("res://scenes/game/game.tscn") as PackedScene
	if game_packed:
		_game_scene = game_packed.instantiate()
		add_child.call_deferred(_game_scene)


func _cleanup_level() -> void:
	if _game_scene and is_instance_valid(_game_scene):
		_game_scene.queue_free()
		_game_scene = null


func _print_final_report() -> void:
	print("\n========================================")
	print("  VISUAL REGRESSION REPORT")
	print("========================================")
	print("Mode: %s | Levels tested: %d" % [_mode, _levels.size()])

	## Per-level summary
	for result in _level_results:
		print("\n  Level %d: %s (%d checkpoints)" % [
			result["level"], result["status"],
			result["checkpoints"].size()])

	## Bug summary by severity
	var by_severity: Dictionary = {}
	for bug in _all_bugs:
		var sev: int = bug.severity
		by_severity[sev] = by_severity.get(sev, 0) + 1

	print("\n--- Bugs by severity ---")
	var sev_names: Array = ["CRITICAL", "HIGH", "MEDIUM", "LOW", "INFO"]
	for sev in range(5):
		var count: int = by_severity.get(sev, 0)
		if count > 0:
			print("  %s: %d" % [sev_names[sev], count])
	print("  Total: %d" % _all_bugs.size())

	## Save report JSON
	_save_report()
	print("\nReport saved to %s" % _output_dir)


func _save_report() -> void:
	var global_dir: String = ProjectSettings.globalize_path(_output_dir)
	DirAccess.make_dir_recursive_absolute(global_dir)

	var report := {
		"timestamp": Time.get_datetime_string_from_system(true),
		"mode": _mode,
		"levels": _level_results,
		"total_bugs": _all_bugs.size(),
		"bugs": [],
	}
	for bug in _all_bugs:
		report["bugs"].append(bug.to_dict())

	var path := global_dir + "/regression_report.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(report, "\t"))


func _unlock_all_research() -> void:
	var sd: SaveData = SaveManager.save
	for i in SaveData.MAX_TOWERS:
		sd.tower_unlocked[i] = true
		sd.tower_tier2[i] = true
		sd.tower_path[i] = [true, true, true]
	for i in SaveData.MAX_ABILITIES:
		sd.ability_unlocked[i] = true
	sd.battery_upgrades = 4
	sd.gold_upgrades = 4
	sd.range_upgrades = 4
	sd.reward_upgrades = 4


func _severity_name(sev: int) -> String:
	var names: Array = ["CRITICAL", "HIGH", "MEDIUM", "LOW", "INFO"]
	if sev >= 0 and sev < names.size():
		return names[sev]
	return "?"


func _parse_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--capture-reference":
			_mode = "capture-reference"
		elif arg == "--visual-regression":
			_mode = "visual-regression"
		elif arg == "--update-reference":
			_mode = "update-reference"
		elif arg.begins_with("--levels="):
			_levels = _parse_level_range(arg.substr(9))
		elif arg.begins_with("--output="):
			_output_dir = arg.substr(9)


func _parse_level_range(s: String) -> Array[int]:
	var result: Array[int] = []
	for part in s.split(","):
		if part.contains("-"):
			var ends := part.split("-")
			if ends.size() == 2:
				var start: int = int(ends[0])
				var end: int = int(ends[1])
				for i in range(start, end + 1):
					result.append(i)
		else:
			result.append(int(part))
	return result
