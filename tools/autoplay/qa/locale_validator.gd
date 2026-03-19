extends RefCounted

## Validates localization completeness.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

var _bugs: Array = []


func run_all() -> Array:
	_bugs.clear()

	## Check that both locale files exist
	var en_path := "res://assets/locale/en.po"
	var es_path := "res://assets/locale/es.po"

	if not FileAccess.file_exists(en_path):
		_report("en.po file missing", _BugReport.Severity.CRITICAL)
		return _bugs

	if not FileAccess.file_exists(es_path):
		_report("es.po file missing", _BugReport.Severity.HIGH)

	## Count msgid entries in both files
	var en_keys := _count_msgids(en_path)
	var es_keys := _count_msgids(es_path)

	if en_keys == 0:
		_report("en.po has 0 msgid entries", _BugReport.Severity.CRITICAL)
	if es_keys == 0:
		_report("es.po has 0 msgid entries", _BugReport.Severity.HIGH)

	if en_keys > 0 and es_keys > 0 and en_keys != es_keys:
		_report("Key count mismatch: en=%d es=%d" % [en_keys, es_keys],
			_BugReport.Severity.MEDIUM)

	return _bugs


func _count_msgids(path: String) -> int:
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		return 0
	var count := 0
	while not file.eof_reached():
		var line := file.get_line()
		if line.begins_with("msgid \"") and line != "msgid \"\"":
			count += 1
	file.close()
	return count


func _report(msg: String, severity: int) -> void:
	var bug: RefCounted = _BugReport.new()
	bug.title = msg
	bug.severity = severity
	bug.category = _BugReport.Category.LOCALE
	bug.auto_fixable = false
	bug.fix_hint = "Check assets/locale/ .po files"
	bug.source_file = "assets/locale/en.po"
	bug.generate_id()
	_bugs.append(bug)
