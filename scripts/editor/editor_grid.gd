extends Node2D
## Renders the 26x17 editor grid and handles mouse interaction for painting.

signal cell_clicked(grid_pos: Vector2i, button: int)
signal cell_hovered(grid_pos: Vector2i)

const COLS := GameState.GRID_COLS
const ROWS := GameState.GRID_ROWS
const CELL := GameState.CELL_SIZE
const OFFSET_Y := GameState.GAME_OFFSET_Y

const COLOR_BUILDABLE := Color8(30, 33, 40)
const COLOR_PATH := Color8(60, 70, 90)
const COLOR_BLOCKED := Color8(22, 22, 28)
const COLOR_GRID_LINE := Color8(45, 48, 58)
const COLOR_SPAWN := Color8(60, 160, 60)
const COLOR_EXIT := Color8(160, 60, 60)
const COLOR_HOVER := Color8(100, 120, 160, 80)
const COLOR_WAYPOINT := Color8(255, 220, 50)

## Grid data: 0=buildable, 1=path, 3=blocked
var grid: Array[int] = []
## Path waypoints (grid coords)
var path_waypoints: Array = []  # Array of Array[Vector2i]
## Blocked cells
var blocked_cells: Array[Vector2i] = []

var _hover_cell := Vector2i(-1, -1)
var _painting := false


func _ready() -> void:
	_init_grid()


func _init_grid() -> void:
	grid.resize(COLS * ROWS)
	grid.fill(0)


func _draw() -> void:
	_draw_cells()
	_draw_paths()
	_draw_grid_lines()
	_draw_hover()


func _draw_cells() -> void:
	for y in range(ROWS):
		for x in range(COLS):
			var idx: int = y * COLS + x
			var rect := Rect2(x * CELL, y * CELL + OFFSET_Y, CELL, CELL)
			var val: int = grid[idx]
			if val == 1:
				draw_rect(rect, COLOR_PATH)
			elif val == 3:
				draw_rect(rect, COLOR_BLOCKED)
			else:
				draw_rect(rect, COLOR_BUILDABLE)


func _draw_paths() -> void:
	for path_idx in range(path_waypoints.size()):
		var pts: Array = path_waypoints[path_idx]
		if pts.size() < 2:
			for pt in pts:
				var wp: Vector2i = pt as Vector2i
				_draw_waypoint(wp, COLOR_WAYPOINT)
			continue
		# Draw path lines
		for i in range(pts.size() - 1):
			var from_wp: Vector2i = pts[i] as Vector2i
			var to_wp: Vector2i = pts[i + 1] as Vector2i
			var from_pos := _cell_center(from_wp)
			var to_pos := _cell_center(to_wp)
			draw_line(from_pos, to_pos, COLOR_PATH.lightened(0.3), 2.0)
		# Draw waypoint markers
		for pt in pts:
			var wp: Vector2i = pt as Vector2i
			_draw_waypoint(wp, COLOR_WAYPOINT)
		# Mark spawn/exit
		var first: Vector2i = pts[0] as Vector2i
		var last: Vector2i = pts[pts.size() - 1] as Vector2i
		_draw_waypoint(first, COLOR_SPAWN)
		_draw_waypoint(last, COLOR_EXIT)


func _draw_waypoint(gp: Vector2i, color: Color) -> void:
	var center := _cell_center(gp)
	draw_circle(center, 6.0, color)
	draw_circle(center, 4.0, color.darkened(0.3))


func _draw_grid_lines() -> void:
	for x in range(COLS + 1):
		var x_pos: float = float(x * CELL)
		draw_line(Vector2(x_pos, OFFSET_Y), Vector2(x_pos, OFFSET_Y + ROWS * CELL),
			COLOR_GRID_LINE, 1.0)
	for y in range(ROWS + 1):
		var y_pos: float = float(y * CELL + OFFSET_Y)
		draw_line(Vector2(0, y_pos), Vector2(COLS * CELL, y_pos),
			COLOR_GRID_LINE, 1.0)


func _draw_hover() -> void:
	if _hover_cell.x >= 0 and _hover_cell.y >= 0:
		var rect := Rect2(_hover_cell.x * CELL, _hover_cell.y * CELL + OFFSET_Y,
			CELL, CELL)
		draw_rect(rect, COLOR_HOVER)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var gp := _world_to_grid(event.position)
		if gp != _hover_cell:
			_hover_cell = gp
			cell_hovered.emit(gp)
			queue_redraw()
		if _painting and _is_valid_cell(gp):
			cell_clicked.emit(gp, MOUSE_BUTTON_LEFT)

	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		var gp := _world_to_grid(mb.position)
		if mb.pressed and _is_valid_cell(gp):
			_painting = mb.button_index == MOUSE_BUTTON_LEFT
			cell_clicked.emit(gp, mb.button_index)
		elif not mb.pressed:
			_painting = false


func _world_to_grid(world_pos: Vector2) -> Vector2i:
	var gx: int = int(world_pos.x) / CELL
	var gy: int = (int(world_pos.y) - OFFSET_Y) / CELL
	return Vector2i(gx, gy)


func _cell_center(gp: Vector2i) -> Vector2:
	return Vector2(gp.x * CELL + CELL * 0.5, gp.y * CELL + OFFSET_Y + CELL * 0.5)


func _is_valid_cell(gp: Vector2i) -> bool:
	return gp.x >= 0 and gp.x < COLS and gp.y >= 0 and gp.y < ROWS


## Rebuild grid array from paths and blocked cells.
func rebuild_grid() -> void:
	grid.fill(0)
	# Mark path cells
	for path_arr in path_waypoints:
		for i in range(path_arr.size() - 1):
			var from_wp: Vector2i = path_arr[i] as Vector2i
			var to_wp: Vector2i = path_arr[i + 1] as Vector2i
			var steps: int = maxi(absi(to_wp.x - from_wp.x), absi(to_wp.y - from_wp.y))
			if steps == 0:
				grid[from_wp.y * COLS + from_wp.x] = 1
				continue
			for s in range(steps + 1):
				var t: float = float(s) / float(steps)
				var cx: int = roundi(lerpf(float(from_wp.x), float(to_wp.x), t))
				var cy: int = roundi(lerpf(float(from_wp.y), float(to_wp.y), t))
				if cx >= 0 and cx < COLS and cy >= 0 and cy < ROWS:
					grid[cy * COLS + cx] = 1
	# Mark blocked cells
	for cell in blocked_cells:
		if _is_valid_cell(cell) and grid[cell.y * COLS + cell.x] != 1:
			grid[cell.y * COLS + cell.x] = 3
	queue_redraw()


## Load from a LevelDef.
func load_from_level(level: LevelDef) -> void:
	path_waypoints.clear()
	blocked_cells.clear()
	for path_arr in level.paths:
		var pts: Array[Vector2i] = []
		for pt in path_arr:
			if pt is Vector2i:
				pts.append(pt)
			else:
				pts.append(Vector2i(int(pt[0]), int(pt[1])))
		path_waypoints.append(pts)
	for cell in level.blocked_cells:
		if cell is Vector2i:
			blocked_cells.append(cell)
		else:
			blocked_cells.append(Vector2i(int(cell[0]), int(cell[1])))
	rebuild_grid()


## Export paths and blocked cells back to arrays for LevelDef.
func export_paths() -> Array:
	var result: Array = []
	for path_arr in path_waypoints:
		var pts: Array = []
		for pt in path_arr:
			pts.append(pt)
		result.append(pts)
	return result


func export_blocked() -> Array:
	var result: Array = []
	for cell in blocked_cells:
		result.append(cell)
	return result
