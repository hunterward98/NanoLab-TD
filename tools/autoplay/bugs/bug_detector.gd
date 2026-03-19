extends RefCounted

## Aggregates all QA checker outputs into bug reports.

const _ScriptValidator := preload("res://tools/autoplay/qa/script_validator.gd")
const _EdgeCaseFuzzer := preload("res://tools/autoplay/qa/edge_case_fuzzer.gd")
const _SaveLoadTester := preload("res://tools/autoplay/qa/save_load_tester.gd")
const _AchievementTester := preload("res://tools/autoplay/qa/achievement_tester.gd")
const _AudioValidator := preload("res://tools/autoplay/qa/audio_validator.gd")
const _LocaleValidator := preload("res://tools/autoplay/qa/locale_validator.gd")
const _SceneFlowTester := preload("res://tools/autoplay/qa/scene_flow_tester.gd")
const _PacingValidator := preload("res://tools/autoplay/qa/pacing_validator.gd")
const _UILogicTester := preload("res://tools/autoplay/qa/ui_logic_tester.gd")
const _BugDB := preload("res://tools/autoplay/bugs/bug_db.gd")

var bug_db: RefCounted


func _init() -> void:
	bug_db = _BugDB.new()


func run_all(parent: Node, db_path: String) -> Dictionary:
	bug_db.init_db(db_path)
	var all_bugs: Array = []
	var results: Dictionary = {}

	## Script/scene compilation validator (run FIRST — catches compile errors)
	print("  Running script/scene validator...")
	var script_val: RefCounted = _ScriptValidator.new()
	var script_bugs: Array = script_val.run_all()
	all_bugs.append_array(script_bugs)
	results["script_validation"] = script_bugs.size()
	print("    Found %d issues" % script_bugs.size())

	## Edge case fuzzer
	print("  Running edge case fuzzer...")
	var fuzzer: RefCounted = _EdgeCaseFuzzer.new()
	var fuzzer_bugs: Array = fuzzer.run_all(parent)
	all_bugs.append_array(fuzzer_bugs)
	results["edge_cases"] = fuzzer_bugs.size()
	print("    Found %d issues" % fuzzer_bugs.size())

	## Save/load tester
	print("  Running save/load tester...")
	var save_tester: RefCounted = _SaveLoadTester.new()
	var save_bugs: Array = save_tester.run_all()
	all_bugs.append_array(save_bugs)
	results["save_load"] = save_bugs.size()
	print("    Found %d issues" % save_bugs.size())

	## Achievement tester
	print("  Running achievement tester...")
	var ach_tester: RefCounted = _AchievementTester.new()
	var ach_bugs: Array = ach_tester.run_all()
	all_bugs.append_array(ach_bugs)
	results["achievements"] = ach_bugs.size()
	print("    Found %d issues" % ach_bugs.size())

	## Audio validator
	print("  Running audio validator...")
	var audio_val: RefCounted = _AudioValidator.new()
	var audio_bugs: Array = audio_val.run_all()
	all_bugs.append_array(audio_bugs)
	results["audio"] = audio_bugs.size()
	print("    Found %d issues" % audio_bugs.size())

	## Locale validator
	print("  Running locale validator...")
	var locale_val: RefCounted = _LocaleValidator.new()
	var locale_bugs: Array = locale_val.run_all()
	all_bugs.append_array(locale_bugs)
	results["locale"] = locale_bugs.size()
	print("    Found %d issues" % locale_bugs.size())

	## Scene flow tester
	print("  Running scene flow tester...")
	var scene_tester: RefCounted = _SceneFlowTester.new()
	var scene_bugs: Array = scene_tester.run_all()
	all_bugs.append_array(scene_bugs)
	results["scene_flow"] = scene_bugs.size()
	print("    Found %d issues" % scene_bugs.size())

	## Pacing validator
	print("  Running pacing validator...")
	var pacing_val: RefCounted = _PacingValidator.new()
	var pacing_bugs: Array = pacing_val.run_all()
	all_bugs.append_array(pacing_bugs)
	results["pacing"] = pacing_bugs.size()
	print("    Found %d issues" % pacing_bugs.size())

	## UI logic tester
	print("  Running UI logic tester...")
	var ui_tester: RefCounted = _UILogicTester.new()
	var ui_bugs: Array = ui_tester.run_all(parent)
	all_bugs.append_array(ui_bugs)
	results["ui_logic"] = ui_bugs.size()
	print("    Found %d issues" % ui_bugs.size())

	## Add to database
	bug_db.add_bugs(all_bugs)
	bug_db.save_db()

	results["total_bugs"] = all_bugs.size()
	results["bug_summary"] = bug_db.get_summary()
	results["bugs"] = []
	for bug in all_bugs:
		results["bugs"].append(bug.to_dict())

	return results
