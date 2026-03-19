extends RefCounted

## Tests save/load round-trip integrity.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

var _bugs: Array = []


func run_all() -> Array:
	_bugs.clear()
	_test_round_trip()
	_test_array_bounds()
	return _bugs


func _test_round_trip() -> void:
	## Save, reload, compare critical fields
	var save := SaveManager.save

	## Capture state before
	var rp_before: int = save.rp_available
	var stars_before: Array = save.level_stars.duplicate()
	var highest_before: int = save.highest_level_unlocked

	## Trigger save
	SaveManager.save_game()

	## Reload
	var reloaded := SaveManager._load_all()

	## Compare
	if reloaded.rp_available != rp_before:
		_report("RP mismatch after round-trip: %d vs %d" % [
			reloaded.rp_available, rp_before])

	if reloaded.highest_level_unlocked != highest_before:
		_report("Highest level mismatch after round-trip: %d vs %d" % [
			reloaded.highest_level_unlocked, highest_before])

	if reloaded.level_stars.size() != stars_before.size():
		_report("Level stars array size changed: %d vs %d" % [
			reloaded.level_stars.size(), stars_before.size()])
	else:
		for i in stars_before.size():
			if reloaded.level_stars[i] != stars_before[i]:
				_report("Star mismatch at level %d: %d vs %d" % [
					i, reloaded.level_stars[i], stars_before[i]])
				break

	## Verify research arrays
	if reloaded.tower_unlocked.size() < 20:
		_report("tower_unlocked array too small: %d < 20" % reloaded.tower_unlocked.size())
	if reloaded.tower_tier2.size() < 20:
		_report("tower_tier2 array too small: %d < 20" % reloaded.tower_tier2.size())

	## Verify ability arrays
	if reloaded.ability_unlocked.size() < Enums.AbilityType.COUNT:
		_report("ability_unlocked array too small: %d" % reloaded.ability_unlocked.size())

	## Verify achievement arrays
	if reloaded.achievements_unlocked.size() < 44:
		_report("achievements_unlocked array too small: %d" % reloaded.achievements_unlocked.size())


func _test_array_bounds() -> void:
	var save := SaveManager.save

	if save.level_stars.size() < 60:
		_report("level_stars.size() = %d, expected >= 60" % save.level_stars.size())

	if save.enemies_seen.size() < Enums.EnemyType.COUNT:
		_report("enemies_seen.size() = %d, expected >= %d" % [
			save.enemies_seen.size(), Enums.EnemyType.COUNT])

	if save.enemy_defeat_count.size() < Enums.EnemyType.COUNT:
		_report("enemy_defeat_count.size() = %d, expected >= %d" % [
			save.enemy_defeat_count.size(), Enums.EnemyType.COUNT])


func _report(msg: String) -> void:
	var bug: RefCounted = _BugReport.new()
	bug.title = msg
	bug.severity = _BugReport.Severity.HIGH
	bug.category = _BugReport.Category.SAVE_LOAD
	bug.auto_fixable = false
	bug.fix_hint = "Check save_manager.gd serialization"
	bug.source_file = "scripts/autoloads/save_manager.gd"
	bug.generate_id()
	_bugs.append(bug)
