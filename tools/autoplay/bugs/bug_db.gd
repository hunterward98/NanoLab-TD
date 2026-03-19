extends RefCounted

## Persistent JSON bug database with deduplication.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

var bugs: Dictionary = {}  ## id -> BugReport dict
var _db_path: String = ""


func init_db(path: String) -> void:
	_db_path = path
	_load()


func add_bug(bug: RefCounted) -> void:
	if bugs.has(bug.id):
		bugs[bug.id]["occurrence_count"] = bugs[bug.id].get("occurrence_count", 1) + 1
		bugs[bug.id]["timestamp"] = bug.timestamp  ## Update last seen
	else:
		bugs[bug.id] = bug.to_dict()


func add_bugs(bug_array: Array) -> void:
	for bug in bug_array:
		add_bug(bug)


func mark_fixed(bug_id: String) -> void:
	if bugs.has(bug_id):
		bugs[bug_id]["status"] = "fixed"


func get_open_bugs() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id in bugs:
		if bugs[id].get("status", "open") == "open":
			result.append(bugs[id])
	return result


func get_bugs_by_category(category: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id in bugs:
		if bugs[id].get("category", -1) == category:
			result.append(bugs[id])
	return result


func get_critical_bugs() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id in bugs:
		if bugs[id].get("severity", 99) <= _BugReport.Severity.HIGH:
			if bugs[id].get("status", "open") == "open":
				result.append(bugs[id])
	return result


func save_db() -> void:
	if _db_path.is_empty():
		return
	var data := {"bugs": bugs, "timestamp": Time.get_datetime_string_from_system(true)}
	var json_str := JSON.stringify(data, "  ")
	var file := FileAccess.open(_db_path, FileAccess.WRITE)
	if file:
		file.store_string(json_str)
		file.close()


func _load() -> void:
	if _db_path.is_empty() or not FileAccess.file_exists(_db_path):
		return
	var file := FileAccess.open(_db_path, FileAccess.READ)
	if not file:
		return
	var json := JSON.new()
	if json.parse(file.get_as_text()) == OK:
		var data: Dictionary = json.data
		bugs = data.get("bugs", {})
	file.close()


func get_summary() -> String:
	var open := 0
	var fixed := 0
	var critical := 0
	for id in bugs:
		match bugs[id].get("status", "open"):
			"open":
				open += 1
				if bugs[id].get("severity", 99) <= _BugReport.Severity.HIGH:
					critical += 1
			"fixed":
				fixed += 1
	return "Total: %d | Open: %d (%d critical) | Fixed: %d" % [
		bugs.size(), open, critical, fixed]
