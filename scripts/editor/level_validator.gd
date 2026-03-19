extends RefCounted
## Validates custom level definitions before play or export.
## Returns an array of error strings. Empty = valid.

const MIN_BUILDABLE := 30
const MIN_PATH_LENGTH := 3  # At least 3 waypoints per path
const MAX_WAVES := 40
const MAX_BLOCKED := 80

static func validate(level: LevelDef) -> PackedStringArray:
	var errors: PackedStringArray = []
	_check_paths(level, errors)
	_check_blocked(level, errors)
	_check_grid(level, errors)
	_check_waves(level, errors)
	_check_economy(level, errors)
	return errors


static func _check_paths(level: LevelDef, errors: PackedStringArray) -> void:
	if level.paths.is_empty():
		errors.append("No paths defined. At least one path is required.")
		return
	for i in range(level.paths.size()):
		var path: Array = level.paths[i]
		if path.size() < MIN_PATH_LENGTH:
			errors.append("Path %d has fewer than %d waypoints." % [i + 1, MIN_PATH_LENGTH])
			continue
		# Check bounds
		for j in range(path.size()):
			var pt = path[j]
			var gx: int = int(pt[0]) if not (pt is Vector2i) else pt.x
			var gy: int = int(pt[1]) if not (pt is Vector2i) else pt.y
			if gx < 0 or gx >= GameState.GRID_COLS or gy < 0 or gy >= GameState.GRID_ROWS:
				errors.append("Path %d waypoint %d (%d,%d) is out of bounds." % [i + 1, j, gx, gy])
		# Check entry/exit on edges
		var first = path[0]
		var last = path[path.size() - 1]
		var fx: int = int(first[0]) if not (first is Vector2i) else first.x
		var lx: int = int(last[0]) if not (last is Vector2i) else last.x
		if fx != 0:
			errors.append("Path %d must start on left edge (x=0), starts at x=%d." % [i + 1, fx])
		if lx != GameState.GRID_COLS - 1:
			errors.append("Path %d must end on right edge (x=%d), ends at x=%d." % [
				i + 1, GameState.GRID_COLS - 1, lx])


static func _check_blocked(level: LevelDef, errors: PackedStringArray) -> void:
	if level.blocked_cells.size() > MAX_BLOCKED:
		errors.append("Too many blocked cells (%d). Maximum is %d." % [
			level.blocked_cells.size(), MAX_BLOCKED])
	# Check bounds and path overlap
	var path_cells := _get_path_cells(level)
	for cell in level.blocked_cells:
		var gx: int = int(cell[0]) if not (cell is Vector2i) else cell.x
		var gy: int = int(cell[1]) if not (cell is Vector2i) else cell.y
		if gx < 0 or gx >= GameState.GRID_COLS or gy < 0 or gy >= GameState.GRID_ROWS:
			errors.append("Blocked cell (%d,%d) is out of bounds." % [gx, gy])
		var key := Vector2i(gx, gy)
		if key in path_cells:
			errors.append("Blocked cell (%d,%d) overlaps a path." % [gx, gy])


static func _check_grid(level: LevelDef, errors: PackedStringArray) -> void:
	var total_cells: int = GameState.GRID_COLS * GameState.GRID_ROWS
	var path_cells := _get_path_cells(level)
	var blocked_count: int = level.blocked_cells.size()
	var buildable: int = total_cells - path_cells.size() - blocked_count
	if buildable < MIN_BUILDABLE:
		errors.append("Only %d buildable cells. Minimum is %d." % [buildable, MIN_BUILDABLE])


static func _check_waves(level: LevelDef, errors: PackedStringArray) -> void:
	if level.waves.is_empty():
		errors.append("No waves defined. At least one wave is required.")
		return
	if level.waves.size() > MAX_WAVES:
		errors.append("Too many waves (%d). Maximum is %d." % [level.waves.size(), MAX_WAVES])
	for i in range(level.waves.size()):
		var wave: Dictionary = level.waves[i]
		var groups: Array = wave.get("groups", [])
		if groups.is_empty():
			errors.append("Wave %d has no enemy groups." % [i + 1])
		for j in range(groups.size()):
			var g: Dictionary = groups[j]
			if int(g.get("count", 0)) <= 0:
				errors.append("Wave %d group %d has count <= 0." % [i + 1, j + 1])
			if float(g.get("interval", 0.0)) <= 0.0:
				errors.append("Wave %d group %d has interval <= 0." % [i + 1, j + 1])


static func _check_economy(level: LevelDef, errors: PackedStringArray) -> void:
	if level.starting_gold < 50:
		errors.append("Starting gold (%d) is too low. Minimum 50." % level.starting_gold)
	if level.starting_lives < 1:
		errors.append("Starting lives must be at least 1.")
	if level.battery_capacity < 50.0:
		errors.append("Battery capacity (%.0f) is too low. Minimum 50." % level.battery_capacity)


static func _get_path_cells(level: LevelDef) -> Dictionary:
	var cells := {}
	for path in level.paths:
		for i in range(path.size() - 1):
			var from_pt = path[i]
			var to_pt = path[i + 1]
			var fx: int = int(from_pt[0]) if not (from_pt is Vector2i) else from_pt.x
			var fy: int = int(from_pt[1]) if not (from_pt is Vector2i) else from_pt.y
			var tx: int = int(to_pt[0]) if not (to_pt is Vector2i) else to_pt.x
			var ty: int = int(to_pt[1]) if not (to_pt is Vector2i) else to_pt.y
			# Mark cells along line between waypoints
			var steps: int = maxi(absi(tx - fx), absi(ty - fy))
			if steps == 0:
				cells[Vector2i(fx, fy)] = true
				continue
			for s in range(steps + 1):
				var t: float = float(s) / float(steps)
				var cx: int = roundi(lerpf(float(fx), float(tx), t))
				var cy: int = roundi(lerpf(float(fy), float(ty), t))
				cells[Vector2i(cx, cy)] = true
	return cells
