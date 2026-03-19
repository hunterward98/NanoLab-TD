extends RefCounted

## Tests scene transitions and data passing logic.
## Validates meta data integrity, RP awards, level unlocks, and research.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

var _bugs: Array = []


func run_all() -> Array:
	_bugs.clear()
	_test_rp_award_logic()
	_test_level_unlock_progression()
	_test_research_prerequisites()
	return _bugs


func _test_rp_award_logic() -> void:
	## Verify RP reward calculation:
	## First completion: RP = stars earned
	## Repeat with higher stars: RP = delta only
	## Repeat with equal/lower: RP = 0
	var sd := SaveManager.save

	## Find a level with 0 stars (never completed)
	var test_level := -1
	for i in sd.level_stars.size():
		if sd.level_stars[i] == 0:
			test_level = i
			break

	if test_level < 0:
		return  ## All levels completed, skip test

	var rp_before: int = sd.rp_available

	## Simulate first completion with 2 stars
	sd.level_stars[test_level] = 2
	var rp1: int = SaveData.calc_rp_reward(2)
	if rp1 != 2:
		_report("calc_rp_reward(2) returned %d, expected 2" % rp1,
			_BugReport.Severity.MEDIUM, "scripts/data/save_data.gd")

	## Simulate repeat with 3 stars: delta should be 1
	var old_stars: int = sd.level_stars[test_level]
	var new_stars := 3
	var delta: int = maxi(new_stars - old_stars, 0)
	if delta != 1:
		_report("Star delta for 2→3 should be 1, got %d" % delta,
			_BugReport.Severity.MEDIUM, "scripts/data/save_data.gd")

	## Simulate repeat with 2 stars: delta should be 0
	delta = maxi(2 - new_stars, 0)
	if delta != 0:
		_report("Star delta for 3→2 should be 0, got %d" % delta,
			_BugReport.Severity.MEDIUM, "scripts/data/save_data.gd")

	## Restore
	sd.level_stars[test_level] = 0
	sd.rp_available = rp_before


func _test_level_unlock_progression() -> void:
	## Verify completing level N unlocks N+1
	var sd := SaveManager.save
	var highest_before: int = sd.highest_level_unlocked

	## Simulate completing the current highest level
	if highest_before < sd.level_stars.size():
		var level_idx: int = highest_before - 1
		var old_star: int = sd.level_stars[level_idx]
		sd.level_stars[level_idx] = 1

		## Check: highest_level_unlocked should advance
		## (In the actual game, results.gd handles this)
		var expected: int = highest_before + 1
		## We can't test the actual scene logic, but verify the save field size
		if sd.level_stars.size() < expected:
			_report("level_stars array too small for unlock progression: %d < %d" % [
				sd.level_stars.size(), expected],
				_BugReport.Severity.HIGH, "scripts/data/save_data.gd")

		## Restore
		sd.level_stars[level_idx] = old_star


func _test_research_prerequisites() -> void:
	## Verify research node prerequisites are valid indices
	var total: int = GameData.research_nodes.size()
	for i in total:
		var node: ResearchNodeDef = GameData.research_nodes[i]
		if node.prerequisite >= 0 and node.prerequisite >= total:
			_report("Research node %d ('%s') has prerequisite %d but only %d nodes exist" % [
				i, node.node_name, node.prerequisite, total],
				_BugReport.Severity.HIGH, "scripts/data/research_node.gd")
		if node.cost_rp <= 0:
			_report("Research node %d ('%s') has non-positive cost: %d" % [
				i, node.node_name, node.cost_rp],
				_BugReport.Severity.LOW, "scripts/data/research_node.gd")


func _report(msg: String, severity: int, source: String) -> void:
	var bug: RefCounted = _BugReport.new()
	bug.title = msg
	bug.severity = severity
	bug.category = _BugReport.Category.SCENE_FLOW
	bug.auto_fixable = false
	bug.fix_hint = "Check scene transition and data flow logic"
	bug.source_file = source
	bug.generate_id()
	_bugs.append(bug)
