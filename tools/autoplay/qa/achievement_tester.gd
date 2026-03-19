extends RefCounted

## Verifies achievement trigger conditions and RP rewards.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

var _bugs: Array = []


func run_all() -> Array:
	_bugs.clear()
	_test_definitions_complete()
	_test_no_double_grant()
	_test_incremental_auto_grant()
	return _bugs


func _test_definitions_complete() -> void:
	## Verify all 44 achievements have valid definitions
	var count: int = AchievementManager.get_count()
	if count < 44:
		_report("Only %d achievement defs, expected 44" % count,
			_BugReport.Severity.HIGH)

	for i in count:
		var adef: Resource = AchievementManager.get_def_by_index(i)
		if not adef:
			_report("Null achievement def at index %d" % i,
				_BugReport.Severity.CRITICAL)
			continue

		if adef.id.is_empty():
			_report("Achievement at index %d has empty ID" % i,
				_BugReport.Severity.HIGH)

		if adef.title_key.is_empty():
			_report("Achievement '%s' has empty title_key" % adef.id,
				_BugReport.Severity.MEDIUM)


func _test_no_double_grant() -> void:
	## Granting same achievement twice should not double-reward RP
	## We can't actually test this without modifying save state,
	## so we just verify the guard exists by checking is_unlocked
	## before grant is called
	var save := SaveManager.save
	var initial_rp: int = save.rp_available

	## Find an already-unlocked achievement (if any)
	for i in AchievementManager.get_count():
		if i < save.achievements_unlocked.size() and save.achievements_unlocked[i]:
			var adef: Resource = AchievementManager.get_def_by_index(i)
			if adef and adef.rp_reward > 0:
				## Grant it again
				AchievementManager.grant_achievement(adef.id)
				if save.rp_available != initial_rp:
					_report("Double-grant of '%s' awarded extra RP" % adef.id,
						_BugReport.Severity.HIGH)
					save.rp_available = initial_rp  ## Restore
				return

	## No unlocked achievement with RP to test — skip


func _test_incremental_auto_grant() -> void:
	## Verify incremental achievements have sensible targets
	for i in AchievementManager.get_count():
		var adef: Resource = AchievementManager.get_def_by_index(i)
		if not adef:
			continue
		if adef.category == Enums.AchievementCategory.INCREMENTAL:
			if adef.target_value <= 0:
				_report("Incremental achievement '%s' has target <= 0" % adef.id,
					_BugReport.Severity.MEDIUM)


func _report(msg: String, severity: int = _BugReport.Severity.MEDIUM) -> void:
	var bug: RefCounted = _BugReport.new()
	bug.title = msg
	bug.severity = severity
	bug.category = _BugReport.Category.ACHIEVEMENT
	bug.auto_fixable = false
	bug.fix_hint = "Check achievement_data.gd and achievement_manager.gd"
	bug.source_file = "scripts/data/achievement_data.gd"
	bug.generate_id()
	_bugs.append(bug)
