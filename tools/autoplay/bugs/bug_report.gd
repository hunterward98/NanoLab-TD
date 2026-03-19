extends RefCounted

## Represents a single bug found by the QA system.

enum Severity { CRITICAL, HIGH, MEDIUM, LOW, INFO }
enum Category {
	LOGIC, STATE_CORRUPTION, EDGE_CASE, BALANCE, PERFORMANCE,
	SCENE_FLOW, SAVE_LOAD, ACHIEVEMENT, AUDIO, LOCALE,
}

var id: String = ""
var severity: int = Severity.MEDIUM
var category: int = Category.LOGIC
var title: String = ""
var description: String = ""
var reproduction: String = ""
var context: Dictionary = {}  ## {level, wave, frame, action_history}
var auto_fixable: bool = false
var fix_hint: String = ""
var timestamp: String = ""
var status: String = "open"  ## "open", "fixed", "needs_human", "wont_fix"
var occurrence_count: int = 1
var source_file: String = ""  ## File path where bug likely originates


func _init() -> void:
	timestamp = Time.get_datetime_string_from_system(true)


func generate_id() -> void:
	id = str(category) + "_" + title.sha256_text().substr(0, 12)


func to_dict() -> Dictionary:
	return {
		"id": id,
		"severity": severity,
		"severity_name": Severity.keys()[severity],
		"category": category,
		"category_name": Category.keys()[category],
		"title": title,
		"description": description,
		"reproduction": reproduction,
		"context": context,
		"auto_fixable": auto_fixable,
		"fix_hint": fix_hint,
		"timestamp": timestamp,
		"status": status,
		"occurrence_count": occurrence_count,
		"source_file": source_file,
	}


static func from_dict(d: Dictionary) -> RefCounted:
	var script := preload("res://tools/autoplay/bugs/bug_report.gd")
	var bug: RefCounted = script.new()
	bug.id = d.get("id", "")
	bug.severity = d.get("severity", Severity.MEDIUM)
	bug.category = d.get("category", Category.LOGIC)
	bug.title = d.get("title", "")
	bug.description = d.get("description", "")
	bug.reproduction = d.get("reproduction", "")
	bug.context = d.get("context", {})
	bug.auto_fixable = d.get("auto_fixable", false)
	bug.fix_hint = d.get("fix_hint", "")
	bug.timestamp = d.get("timestamp", "")
	bug.status = d.get("status", "open")
	bug.occurrence_count = d.get("occurrence_count", 1)
	bug.source_file = d.get("source_file", "")
	return bug
