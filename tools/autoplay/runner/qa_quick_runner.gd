extends Node

## Fast pre-commit QA check (~30s).
## Runs script validation, state machine invariant checks on 3 levels,
## and asset coherence. Returns exit code 0 (pass) or 1 (fail).
##
## Run: ~/.local/bin/godot --headless --path ~/games \
##   --scene res://tools/autoplay/runner/qa_quick_runner.tscn

const _HeuristicBot := preload("res://tools/autoplay/heuristic/heuristic_bot.gd")
const _SimHarness := preload("res://tools/autoplay/sim_harness.gd")
const _StateVerifier := preload("res://tools/autoplay/qa/state_verifier.gd")
const _CoverageTracker := preload("res://tools/autoplay/qa/state_coverage_tracker.gd")
const _AssetChecker := preload("res://tools/autoplay/qa/asset_coherence_checker.gd")
const _ScriptValidator := preload("res://tools/autoplay/qa/script_validator.gd")
const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

## Levels to test: early, mid, late
const CHECK_LEVELS: Array[int] = [1, 15, 30]
const MAX_FRAMES := 3000  ## ~50s at 60fps
const DECISION_INTERVAL := 60

var _all_bugs: Array = []
var _start_time: float = 0.0


func _ready() -> void:
	_start_time = Time.get_ticks_msec() / 1000.0
	print("=== Quick QA Check ===")

	## Phase 1: Script validation
	_run_script_validation()

	## Phase 2: Asset coherence
	_run_asset_check()

	## Phase 3: State machine verification on 3 levels
	_run_state_checks()

	## Report
	_print_report()

	## Exit with code
	var has_critical := false
	for bug in _all_bugs:
		if bug.severity <= _BugReport.Severity.HIGH:
			has_critical = true
			break

	var elapsed: float = Time.get_ticks_msec() / 1000.0 - _start_time
	print("\nCompleted in %.1fs" % elapsed)

	if has_critical:
		print("RESULT: FAIL (critical/high bugs found)")
		get_tree().quit(1)
	else:
		print("RESULT: PASS")
		get_tree().quit(0)


func _run_script_validation() -> void:
	print("\n--- Script Validation ---")
	var validator := _ScriptValidator.new()
	var bugs: Array = validator.run_all()
	if bugs.is_empty():
		print("  All scripts valid")
	else:
		print("  Script issues: %d" % bugs.size())
		for bug in bugs:
			print("    [%s] %s" % [_sev(bug.severity), bug.title])
	_all_bugs.append_array(bugs)


func _run_asset_check() -> void:
	print("\n--- Asset Coherence ---")
	var checker := _AssetChecker.new()
	var summary: Dictionary = checker.get_summary()
	print("  Missing: %d | Broken: %d" % [summary.missing, summary.broken])
	if summary.total > 0:
		for bug in summary.bugs:
			if bug.severity <= _BugReport.Severity.MEDIUM:
				print("    [%s] %s" % [_sev(bug.severity), bug.title])
	_all_bugs.append_array(summary.bugs)


func _run_state_checks() -> void:
	print("\n--- State Machine Verification ---")
	for level in CHECK_LEVELS:
		_verify_level(level)


func _verify_level(level: int) -> void:
	print("  Level %d..." % level)

	## Unlock towers
	var sd: SaveData = SaveManager.save
	for i in SaveData.MAX_TOWERS:
		sd.tower_unlocked[i] = true
		sd.tower_tier2[i] = true
		sd.tower_path[i] = [true, true, true]

	var harness := _SimHarness.new()
	harness.init_level(self, level)

	var bot := _HeuristicBot.new()
	var verifier := _StateVerifier.new()
	var coverage := _CoverageTracker.new()
	verifier.coverage_tracker = coverage
	coverage.on_run_start()

	var gs: GameState = harness.gs
	bot.on_wave_start(gs, 0)
	_execute_bot(harness, bot)

	var frame := 0
	var last_wave := -1
	var frames_since := 0

	while frame < MAX_FRAMES:
		harness.step(1.0 / 60.0)
		gs = harness.gs
		frame += 1

		## Verify state
		verifier.verify_frame(gs, level, gs.current_wave, frame)

		## Bot decisions
		if gs.current_wave != last_wave and gs.phase == Enums.GamePhase.PLAYING:
			last_wave = gs.current_wave
			frames_since = 0
			bot.on_wave_start(gs, gs.current_wave)
			_execute_bot(harness, bot)
		elif frames_since >= DECISION_INTERVAL:
			frames_since = 0
			_execute_bot(harness, bot)
		frames_since += 1

		## Game ended?
		if gs.phase == Enums.GamePhase.WON or gs.phase == Enums.GamePhase.LOST:
			break

	coverage.on_run_end()

	var status := "WON" if gs.phase == Enums.GamePhase.WON else \
		"LOST" if gs.phase == Enums.GamePhase.LOST else "TIMEOUT"
	var violations: Array = verifier.get_violations()
	print("    %s (frame %d, violations: %d)" % [status, frame, violations.size()])

	for bug in violations:
		print("      [%s] %s" % [_sev(bug.severity), bug.title])

	_all_bugs.append_array(violations)
	harness.cleanup()


func _execute_bot(harness: RefCounted, bot: RefCounted) -> void:
	var gs: GameState = harness.gs
	for _attempt in 20:
		var actions: Array = bot.get_actions(gs, null)
		if actions.is_empty():
			break
		var any := false
		for action in actions:
			if harness.execute_action(action):
				any = true
		if not any:
			break


func _print_report() -> void:
	print("\n========================================")
	print("  QUICK QA SUMMARY")
	print("========================================")

	var by_sev: Dictionary = {}
	for bug in _all_bugs:
		by_sev[bug.severity] = by_sev.get(bug.severity, 0) + 1

	var sev_names: Array = ["CRITICAL", "HIGH", "MEDIUM", "LOW", "INFO"]
	for sev in range(5):
		var count: int = by_sev.get(sev, 0)
		if count > 0:
			print("  %s: %d" % [sev_names[sev], count])
	print("  Total: %d" % _all_bugs.size())


func _sev(severity: int) -> String:
	var names: Array = ["CRITICAL", "HIGH", "MEDIUM", "LOW", "INFO"]
	if severity >= 0 and severity < names.size():
		return names[severity]
	return "?"
