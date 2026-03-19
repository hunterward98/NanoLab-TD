extends RefCounted
## Serializes / deserializes custom levels to JSON files in user://custom_levels/.

const CUSTOM_DIR := "user://custom_levels/"
const FILE_EXT := ".json"
const FORMAT_VERSION := 1

## Save a LevelDef to a JSON file. Returns the file path on success.
static func save_level(level: LevelDef, filename: String) -> String:
	DirAccess.make_dir_recursive_absolute(CUSTOM_DIR)
	var path := CUSTOM_DIR + filename + FILE_EXT
	var data := _serialize(level)
	var json_str := JSON.stringify(data, "\t")
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_error("LevelSerializer: cannot write %s" % path)
		return ""
	file.store_string(json_str)
	file.close()
	return path


## Load a LevelDef from a JSON file. Returns null on failure.
static func load_level(filename: String) -> LevelDef:
	var path := CUSTOM_DIR + filename + FILE_EXT
	if not FileAccess.file_exists(path):
		push_error("LevelSerializer: file not found %s" % path)
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		return null
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		push_error("LevelSerializer: parse error in %s" % path)
		file.close()
		return null
	file.close()
	return _deserialize(json.data)


## List all saved custom level filenames (without extension).
static func list_levels() -> PackedStringArray:
	var names: PackedStringArray = []
	var dir := DirAccess.open(CUSTOM_DIR)
	if dir == null:
		return names
	dir.list_dir_begin()
	var fname := dir.get_next()
	while fname != "":
		if fname.ends_with(FILE_EXT) and not dir.current_is_dir():
			names.append(fname.trim_suffix(FILE_EXT))
		fname = dir.get_next()
	dir.list_dir_end()
	names.sort()
	return names


## Delete a custom level file.
static func delete_level(filename: String) -> bool:
	var path := CUSTOM_DIR + filename + FILE_EXT
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
		return true
	return false


# --- Serialization helpers ---

static func _serialize(level: LevelDef) -> Dictionary:
	var waves_data: Array = []
	for w in level.waves:
		var groups_data: Array = []
		for g in w.get("groups", []):
			groups_data.append({
				"type": int(g.get("type", 0)),
				"count": int(g.get("count", 1)),
				"interval": float(g.get("interval", 1.0)),
			})
		waves_data.append({
			"delay": float(w.get("delay", 3.0)),
			"groups": groups_data,
		})

	var blocked: Array = []
	for cell in level.blocked_cells:
		if cell is Vector2i:
			blocked.append([cell.x, cell.y])
		else:
			blocked.append([int(cell[0]), int(cell[1])])

	var paths_data: Array = []
	for path_arr in level.paths:
		var pts: Array = []
		for pt in path_arr:
			if pt is Vector2i:
				pts.append([pt.x, pt.y])
			else:
				pts.append([int(pt[0]), int(pt[1])])
		paths_data.append(pts)

	return {
		"format_version": FORMAT_VERSION,
		"level_name": level.level_name,
		"chapter": level.chapter,
		"starting_gold": level.starting_gold,
		"starting_lives": level.starting_lives,
		"battery_capacity": level.battery_capacity,
		"blocked_cells": blocked,
		"paths": paths_data,
		"waves": waves_data,
	}


static func _deserialize(data: Dictionary) -> LevelDef:
	var level := LevelDef.new()
	level.id = 0  # custom levels have id 0
	level.level_name = str(data.get("level_name", "Custom Level"))
	level.chapter = int(data.get("chapter", 0))
	level.starting_gold = int(data.get("starting_gold", 300))
	level.starting_lives = int(data.get("starting_lives", 20))
	level.battery_capacity = float(data.get("battery_capacity", 500.0))

	level.blocked_cells = []
	for cell in data.get("blocked_cells", []):
		level.blocked_cells.append(Vector2i(int(cell[0]), int(cell[1])))

	level.paths = []
	for path_arr in data.get("paths", []):
		var pts: Array = []
		for pt in path_arr:
			pts.append(Vector2i(int(pt[0]), int(pt[1])))
		level.paths.append(pts)

	level.waves = []
	for w in data.get("waves", []):
		var groups: Array = []
		for g in w.get("groups", []):
			groups.append({
				"type": int(g.get("type", 0)),
				"count": int(g.get("count", 1)),
				"interval": float(g.get("interval", 1.0)),
			})
		level.waves.append({
			"delay": float(w.get("delay", 3.0)),
			"groups": groups,
		})

	return level
