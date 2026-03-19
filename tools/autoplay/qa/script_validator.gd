extends RefCounted

## Validates that all GDScript files and scenes compile without errors.
## This catches type inference failures, missing preloads, syntax errors,
## and scene instantiation problems that other QA tests cannot detect
## (since they assume the game loads successfully).

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")


func run_all() -> Array:
	var bugs: Array = []
	bugs.append_array(_validate_scripts())
	bugs.append_array(_validate_scenes())
	bugs.append_array(_validate_gdscript_patterns())
	return bugs


func _validate_scripts() -> Array:
	var bugs: Array = []
	var scripts := _find_files("res://scripts/", ".gd")
	scripts.append_array(_find_files("res://scenes/", ".gd"))
	scripts.append_array(_find_files("res://tools/autoplay/", ".gd"))

	for path in scripts:
		var scr = load(path)
		if scr == null:
			var bug := _BugReport.new()
			bug.severity = _BugReport.Severity.CRITICAL
			bug.category = _BugReport.Category.LOGIC
			bug.title = "Script failed to compile: %s" % path
			bug.description = "GDScript file could not be loaded. This may cause cascading failures in any scene that uses this script."
			bug.reproduction = "load(\"%s\") returns null" % path
			bug.source_file = path
			bug.auto_fixable = false
			bug.fix_hint = "Check for syntax errors, type inference issues (use explicit types instead of :=), or missing preloads"
			bugs.append(bug)

	return bugs


func _validate_scenes() -> Array:
	var bugs: Array = []
	var scenes := _find_files("res://scenes/", ".tscn")
	scenes.append_array(_find_files("res://tools/", ".tscn"))

	for path in scenes:
		var packed = load(path)
		if packed == null:
			var bug := _BugReport.new()
			bug.severity = _BugReport.Severity.CRITICAL
			bug.category = _BugReport.Category.LOGIC
			bug.title = "Scene failed to load: %s" % path
			bug.description = "Scene file could not be loaded. Attached script may have compile errors."
			bug.reproduction = "load(\"%s\") returns null" % path
			bug.source_file = path
			bug.auto_fixable = false
			bug.fix_hint = "Check the script attached to this scene for compile errors"
			bugs.append(bug)
			continue

		# Try instantiating (catches @onready mismatches, missing nodes)
		var instance = packed.instantiate()
		if instance == null:
			var bug := _BugReport.new()
			bug.severity = _BugReport.Severity.HIGH
			bug.category = _BugReport.Category.LOGIC
			bug.title = "Scene failed to instantiate: %s" % path
			bug.description = "Scene loaded but could not be instantiated."
			bug.reproduction = "load(\"%s\").instantiate() returns null" % path
			bug.source_file = path
			bug.auto_fixable = false
			bug.fix_hint = "Check scene tree for missing dependencies or script errors"
			bugs.append(bug)
		else:
			instance.queue_free()

	return bugs


func _validate_gdscript_patterns() -> Array:
	## Static analysis: scan .gd files for known Godot pitfalls.
	var bugs: Array = []
	var scripts := _find_files("res://scripts/", ".gd")
	scripts.append_array(_find_files("res://scenes/", ".gd"))

	for res_path in scripts:
		var abs_path := ProjectSettings.globalize_path(res_path)
		var file := FileAccess.open(res_path, FileAccess.READ)
		if not file:
			continue
		var content: String = file.get_as_text()
		file.close()

		var lines: PackedStringArray = content.split("\n")
		for i in lines.size():
			var line: String = lines[i]
			var trimmed: String = line.strip_edges()

			# Skip comments
			if trimmed.begins_with("#"):
				continue

			# Check for := with Variant array iteration (the exact bug pattern)
			# Pattern: "var X := iter_var + str" inside untyped for loop over array literal
			if ":= " in trimmed and "var " in trimmed:
				# Only flag string concatenation using the loop iterator variable
				if not _has_explicit_type(trimmed):
					# Check if we're inside a for loop with untyped iterator over array literal
					var loop_var: String = ""
					for j in range(maxi(0, i - 10), i):
						var prev: String = lines[j].strip_edges()
						if prev.begins_with("for ") and " in [" in prev:
							# Extract loop variable name: "for X in [..."
							var parts: PackedStringArray = prev.split(" ")
							if parts.size() >= 3:
								loop_var = parts[1]
							break
					# Only flag if the := line actually uses the loop variable in concatenation
					if not loop_var.is_empty() and loop_var in trimmed and (" + " in trimmed or "% " in trimmed):
						var bug := _BugReport.new()
						bug.severity = _BugReport.Severity.HIGH
						bug.category = _BugReport.Category.LOGIC
						bug.title = "Potential := type inference issue at %s:%d" % [res_path, i + 1]
						bug.description = "Using := with string concatenation inside untyped for loop. Godot cannot infer types from Variant operations."
						bug.reproduction = "Line %d: %s" % [i + 1, trimmed]
						bug.source_file = res_path
						bug.auto_fixable = true
						bug.fix_hint = "Replace ':= ' with explicit type annotation ': String = ' or ': float = '"
						bugs.append(bug)

	return bugs


func _has_explicit_type(line: String) -> bool:
	## Check if a var declaration has an explicit type (: Type =)
	var idx := line.find("var ")
	if idx < 0:
		return false
	var after_var: String = line.substr(idx + 4)
	# Look for ": Type =" pattern (explicit type)
	var colon_idx := after_var.find(":")
	var walrus_idx := after_var.find(":=")
	if colon_idx >= 0 and (walrus_idx < 0 or colon_idx < walrus_idx):
		return true
	return false


func _find_files(base_path: String, extension: String) -> Array:
	var results: Array = []
	_find_files_recursive(base_path, extension, results)
	return results


func _find_files_recursive(path: String, extension: String, results: Array) -> void:
	var dir := DirAccess.open(path)
	if not dir:
		return
	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	while file_name != "":
		var full_path: String = path + file_name
		if dir.current_is_dir():
			_find_files_recursive(full_path + "/", extension, results)
		elif file_name.ends_with(extension):
			results.append(full_path)
		file_name = dir.get_next()
	dir.list_dir_end()
