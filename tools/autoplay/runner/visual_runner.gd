extends Node

## Runner for visual and input tests. Requires display mode (NOT headless).
## Run: ~/.local/bin/godot --path ~/games --scene res://tools/autoplay/runner/visual_runner.tscn
##   -- --level=1 --screenshots --output=tools/autoplay/results/

const _VisualTester := preload("res://tools/autoplay/qa/visual_tester.gd")
const _InputTester := preload("res://tools/autoplay/qa/input_tester.gd")
const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")
const _BugDB := preload("res://tools/autoplay/bugs/bug_db.gd")

var _level: int = 1
var _take_screenshots: bool = false
var _output_dir: String = "res://tools/autoplay/results"
var _test_phase: int = 0
var _frame_count: int = 0
var _all_bugs: Array = []
var _game_scene: Node = null
var _visual: RefCounted
var _input: RefCounted


func _ready() -> void:
	_parse_args()
	_visual = _VisualTester.new()
	_input = _InputTester.new()

	print("=== NanoLab TD Visual & Input Tests ===")
	print("Level: %d | Screenshots: %s" % [_level, _take_screenshots])

	## Phase 0: Sprite loading checks (no scene needed)
	print("\n--- Sprite Loading Tests ---")
	var sprite_bugs: Array = _visual.check_tower_sprites()
	sprite_bugs.append_array(_visual.check_enemy_sprites())
	_all_bugs.append_array(sprite_bugs)
	print("  Sprite issues: %d" % sprite_bugs.size())

	## Load game scene
	print("\n--- Loading game scene (level %d) ---" % _level)
	get_tree().set_meta("selected_level", _level)
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")
	## Continue in _process once scene loads


func _process(dt: float) -> void:
	_frame_count += 1

	## Wait for game scene to load (a few frames)
	if _test_phase == 0 and _frame_count > 5:
		_game_scene = get_tree().current_scene
		if _game_scene == null:
			return
		_test_phase = 1
		print("  Game scene loaded")

	## Phase 1: Viewport rendering check (after ~10 frames)
	if _test_phase == 1 and _frame_count > 15:
		print("\n--- Viewport Rendering Tests ---")
		var viewport := get_viewport()
		var render_bugs: Array = _visual.check_viewport_not_blank(viewport)

		## Check regions
		render_bugs.append_array(_visual.check_region_has_content(
			viewport, Rect2(0, 0, 1040, 40), "HUD Bar"))
		render_bugs.append_array(_visual.check_region_has_content(
			viewport, Rect2(1040, 0, 240, 720), "Tower Panel"))
		render_bugs.append_array(_visual.check_region_has_content(
			viewport, Rect2(0, 40, 1040, 680), "Game Area"))

		_all_bugs.append_array(render_bugs)
		print("  Rendering issues: %d" % render_bugs.size())

		if _take_screenshots:
			var path := ProjectSettings.globalize_path(
				_output_dir + "/screenshot_level%d_initial.png" % _level)
			_visual.save_screenshot(viewport, path)
			print("  Screenshot: %s" % path)

		_test_phase = 2

	## Phase 2: Input tests (after rendering checks)
	if _test_phase == 2 and _frame_count > 20:
		print("\n--- Input & Control Tests ---")
		_test_phase = 3  ## Mark as running
		_run_input_tests()

	## Phase 3: Wait for input tests to complete
	if _test_phase == 4:
		## Take final screenshot if requested
		if _take_screenshots:
			var path := ProjectSettings.globalize_path(
				_output_dir + "/screenshot_level%d_after_input.png" % _level)
			_visual.save_screenshot(get_viewport(), path)
			print("  Screenshot: %s" % path)

		_finish()
		_test_phase = 99  ## Done


func _run_input_tests() -> void:
	## Input tests use await, run them asynchronously
	_do_input_tests()


func _do_input_tests() -> void:
	var viewport := get_viewport()
	var input_bugs: Array = await _input.run_all(_game_scene, viewport)
	_all_bugs.append_array(input_bugs)
	print("  Input issues: %d" % input_bugs.size())
	_test_phase = 4


func _finish() -> void:
	## Save results
	var db := _BugDB.new()
	var db_path := ProjectSettings.globalize_path("res://tools/autoplay/bugs.json")
	db.init_db(db_path)
	db.add_bugs(_all_bugs)
	db.save_db()

	## Print summary
	print("\n=== Visual & Input Test Summary ===")
	var by_severity: Dictionary = {}
	for bug in _all_bugs:
		var sname: String = _BugReport.Severity.keys()[bug.severity]
		by_severity[sname] = by_severity.get(sname, 0) + 1

	print("  Total issues: %d" % _all_bugs.size())
	for sname in by_severity:
		print("    %s: %d" % [sname, by_severity[sname]])

	for bug in _all_bugs:
		var sname: String = _BugReport.Severity.keys()[bug.severity]
		print("  [%s] %s" % [sname, bug.title])

	## Write JSON results
	var output_path := ProjectSettings.globalize_path(
		_output_dir + "/visual_results.json")
	var bug_dicts: Array = []
	for bug in _all_bugs:
		bug_dicts.append(bug.to_dict())
	var data := {"mode": "visual", "level": _level,
		"bugs": bug_dicts, "total": _all_bugs.size(),
		"timestamp": Time.get_datetime_string_from_system(true)}
	var json := JSON.stringify(data, "  ")

	var dir := output_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)
	var file := FileAccess.open(output_path, FileAccess.WRITE)
	if file:
		file.store_string(json)
		file.close()
		print("\nResults: %s" % output_path)

	get_tree().quit()


func _parse_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--level="):
			_level = int(arg.substr(8))
		elif arg == "--screenshots":
			_take_screenshots = true
		elif arg.begins_with("--output="):
			_output_dir = arg.substr(9)
