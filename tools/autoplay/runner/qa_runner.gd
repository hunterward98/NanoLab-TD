extends Node

## QA test suite runner.
## Run: godot --headless --path ~/games --scene res://tools/autoplay/runner/qa_runner.tscn
##   -- --all --output=tools/autoplay/results/latest.json

const _BugDetector := preload("res://tools/autoplay/bugs/bug_detector.gd")

var _output_path: String = ""
var _db_path: String = "res://tools/autoplay/bugs.json"


func _ready() -> void:
	_parse_args()
	print("=== NanoLab TD QA Suite ===\n")

	var detector: RefCounted = _BugDetector.new()
	var db_path := ProjectSettings.globalize_path(_db_path)
	var results: Dictionary = detector.run_all(self, db_path)

	print("\n--- QA Summary ---")
	print("  Script/scene: %d bugs" % results.get("script_validation", 0))
	print("  Edge cases: %d bugs" % results.get("edge_cases", 0))
	print("  Save/load: %d bugs" % results.get("save_load", 0))
	print("  Achievements: %d bugs" % results.get("achievements", 0))
	print("  Audio: %d bugs" % results.get("audio", 0))
	print("  Locale: %d bugs" % results.get("locale", 0))
	print("  Scene flow: %d bugs" % results.get("scene_flow", 0))
	print("  Pacing: %d bugs" % results.get("pacing", 0))
	print("  UI logic: %d bugs" % results.get("ui_logic", 0))
	print("  Total: %d bugs" % results.get("total_bugs", 0))
	print("  DB: %s" % results.get("bug_summary", ""))

	if not _output_path.is_empty():
		_write_results(results)

	get_tree().quit()


func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--output="):
			_output_path = arg.substr(9)
		elif arg.begins_with("--db="):
			_db_path = arg.substr(5)


func _write_results(results: Dictionary) -> void:
	var path := _output_path
	if path.begins_with("res://"):
		path = ProjectSettings.globalize_path(path)

	var dir := path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)

	var json_str := JSON.stringify(results, "  ")
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(json_str)
		file.close()
		print("\nResults written to: %s" % path)
	else:
		print("\nWARNING: Could not write results to: %s" % path)
