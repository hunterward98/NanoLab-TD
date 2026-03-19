extends Control
## Level Editor — create, edit, validate, and save custom levels.
## Steam exclusive feature. Accessed from the main menu.

enum Tool { PATH, BLOCKED, ERASE }

const _Serializer := preload("res://scripts/editor/level_serializer.gd")
const _Validator := preload("res://scripts/editor/level_validator.gd")

var _current_tool: int = Tool.PATH
var _current_path_index: int = 0
var _level_name: String = "Custom Level"
var _chapter: int = 0
var _starting_gold: int = 300
var _starting_lives: int = 20
var _battery: float = 500.0

var _grid: Node2D  # EditorGrid
var _wave_editor: VBoxContainer  # WaveEditor
var _toolbar: HBoxContainer
var _status_label: Label
var _name_input: LineEdit
var _side_panel: VBoxContainer


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	_build_background()
	_build_grid()
	_build_side_panel()
	_build_toolbar()
	_build_status_bar()


func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color8(15, 18, 25)
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)


func _build_grid() -> void:
	var grid_script: GDScript = load("res://scripts/editor/editor_grid.gd")
	_grid = Node2D.new()
	_grid.set_script(grid_script)
	add_child(_grid)
	_grid.cell_clicked.connect(_on_cell_clicked)
	# Start with one empty path
	_grid.path_waypoints.append([])


func _build_side_panel() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(GameState.GRID_COLS * GameState.CELL_SIZE + 4, 0)
	panel.size = Vector2(GameState.PANEL_WIDTH - 8, 720)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(22, 26, 35)
	sb.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	_side_panel = VBoxContainer.new()
	_side_panel.add_theme_constant_override("separation", 6)
	panel.add_child(_side_panel)

	# Level name
	var name_lbl := Label.new()
	name_lbl.text = tr("UI_EDITOR_LEVEL_NAME")
	_side_panel.add_child(name_lbl)

	_name_input = LineEdit.new()
	_name_input.text = _level_name
	_name_input.text_changed.connect(func(t: String) -> void: _level_name = t)
	_side_panel.add_child(_name_input)

	# Chapter selector
	_add_chapter_selector()

	# Economy inputs
	_add_economy_inputs()

	# Path selector
	_add_path_controls()

	# Wave editor
	var wave_script: GDScript = load("res://scripts/editor/wave_editor.gd")
	_wave_editor = VBoxContainer.new()
	_wave_editor.set_script(wave_script)
	_side_panel.add_child(_wave_editor)


func _add_chapter_selector() -> void:
	var hbox := HBoxContainer.new()
	var lbl := Label.new()
	lbl.text = tr("UI_EDITOR_CHAPTER")
	hbox.add_child(lbl)
	var spin := SpinBox.new()
	spin.min_value = 1
	spin.max_value = 10
	spin.value = _chapter + 1
	spin.value_changed.connect(func(v: float) -> void: _chapter = int(v) - 1)
	hbox.add_child(spin)
	_side_panel.add_child(hbox)


func _add_economy_inputs() -> void:
	_add_spin_row("Gold:", _starting_gold, 50, 2000, 50,
		func(v: float) -> void: _starting_gold = int(v))
	_add_spin_row("Lives:", _starting_lives, 1, 100, 1,
		func(v: float) -> void: _starting_lives = int(v))
	_add_spin_row("Battery:", _battery, 50, 2000, 50,
		func(v: float) -> void: _battery = v)


func _add_spin_row(label: String, value: float, min_v: float, max_v: float,
		step_v: float, callback: Callable) -> void:
	var hbox := HBoxContainer.new()
	var lbl := Label.new()
	lbl.text = label
	lbl.custom_minimum_size = Vector2(55, 0)
	hbox.add_child(lbl)
	var spin := SpinBox.new()
	spin.min_value = min_v
	spin.max_value = max_v
	spin.step = step_v
	spin.value = value
	spin.value_changed.connect(callback)
	hbox.add_child(spin)
	_side_panel.add_child(hbox)


func _add_path_controls() -> void:
	var hbox := HBoxContainer.new()
	var lbl := Label.new()
	lbl.text = "Path:"
	lbl.custom_minimum_size = Vector2(40, 0)
	hbox.add_child(lbl)
	var spin := SpinBox.new()
	spin.min_value = 1
	spin.max_value = 3
	spin.value = 1
	spin.value_changed.connect(func(v: float) -> void:
		_current_path_index = int(v) - 1
		while _grid.path_waypoints.size() <= _current_path_index:
			_grid.path_waypoints.append([]))
	hbox.add_child(spin)

	var clear_btn := Button.new()
	clear_btn.text = "Clear"
	clear_btn.pressed.connect(_on_clear_path)
	hbox.add_child(clear_btn)
	_side_panel.add_child(hbox)


func _build_toolbar() -> void:
	_toolbar = HBoxContainer.new()
	_toolbar.position = Vector2(4, 4)
	_toolbar.add_theme_constant_override("separation", 8)
	add_child(_toolbar)

	_add_tool_button("Path", Tool.PATH)
	_add_tool_button("Block", Tool.BLOCKED)
	_add_tool_button("Erase", Tool.ERASE)

	var sep := VSeparator.new()
	_toolbar.add_child(sep)

	_add_action_button(tr("UI_EDITOR_VALIDATE"), _on_validate)
	_add_action_button(tr("UI_EDITOR_SAVE"), _on_save)
	_add_action_button(tr("UI_EDITOR_LOAD"), _on_load)
	_add_action_button(tr("UI_EDITOR_PLAY"), _on_play_test)
	_add_action_button(tr("UI_EDITOR_BACK"), _on_back)


func _add_tool_button(text: String, tool_id: int) -> void:
	var btn := Button.new()
	btn.text = text
	btn.toggle_mode = true
	btn.button_pressed = (tool_id == _current_tool)
	btn.pressed.connect(func() -> void:
		_current_tool = tool_id
		_update_tool_buttons())
	btn.set_meta("tool_id", tool_id)
	_toolbar.add_child(btn)


func _add_action_button(text: String, callback: Callable) -> void:
	var btn := Button.new()
	btn.text = text
	btn.pressed.connect(callback)
	_toolbar.add_child(btn)


func _update_tool_buttons() -> void:
	for child in _toolbar.get_children():
		if child is Button and child.has_meta("tool_id"):
			child.button_pressed = (child.get_meta("tool_id") == _current_tool)


func _build_status_bar() -> void:
	_status_label = Label.new()
	_status_label.position = Vector2(4, 700)
	_status_label.add_theme_font_size_override("font_size", 12)
	_status_label.add_theme_color_override("font_color", Color8(150, 160, 180))
	add_child(_status_label)
	_set_status("Ready. Select a tool and click the grid.")


func _set_status(text: String) -> void:
	_status_label.text = text


# --- Grid interaction ---

func _on_cell_clicked(gp: Vector2i, button: int) -> void:
	if button == MOUSE_BUTTON_RIGHT:
		# Right-click always erases
		_erase_cell(gp)
		return
	match _current_tool:
		Tool.PATH:
			_place_waypoint(gp)
		Tool.BLOCKED:
			_place_blocked(gp)
		Tool.ERASE:
			_erase_cell(gp)


func _place_waypoint(gp: Vector2i) -> void:
	while _grid.path_waypoints.size() <= _current_path_index:
		_grid.path_waypoints.append([])
	var pts: Array = _grid.path_waypoints[_current_path_index]
	# Avoid duplicates at end
	if pts.size() > 0 and pts[pts.size() - 1] == gp:
		return
	pts.append(gp)
	_grid.rebuild_grid()
	_set_status("Path %d: %d waypoints" % [_current_path_index + 1, pts.size()])


func _place_blocked(gp: Vector2i) -> void:
	# Don't block path cells
	var idx: int = gp.y * GameState.GRID_COLS + gp.x
	if _grid.grid[idx] == 1:
		_set_status("Cannot block a path cell.")
		return
	if gp not in _grid.blocked_cells:
		_grid.blocked_cells.append(gp)
		_grid.rebuild_grid()
	_set_status("Blocked cells: %d" % _grid.blocked_cells.size())


func _erase_cell(gp: Vector2i) -> void:
	# Remove from blocked
	var bi: int = _grid.blocked_cells.find(gp)
	if bi >= 0:
		_grid.blocked_cells.remove_at(bi)
	# Remove from paths (remove last occurrence in current path)
	if _current_path_index < _grid.path_waypoints.size():
		var pts: Array = _grid.path_waypoints[_current_path_index]
		var pi: int = pts.rfind(gp)
		if pi >= 0:
			pts.remove_at(pi)
	_grid.rebuild_grid()
	_set_status("Erased cell (%d, %d)" % [gp.x, gp.y])


func _on_clear_path() -> void:
	if _current_path_index < _grid.path_waypoints.size():
		_grid.path_waypoints[_current_path_index].clear()
		_grid.rebuild_grid()
		_set_status("Path %d cleared." % [_current_path_index + 1])


# --- Actions ---

func _build_level_def() -> LevelDef:
	var level := LevelDef.new()
	level.level_name = _level_name
	level.chapter = _chapter
	level.starting_gold = _starting_gold
	level.starting_lives = _starting_lives
	level.battery_capacity = _battery
	level.paths = _grid.export_paths()
	level.blocked_cells = _grid.export_blocked()
	level.waves = _wave_editor.waves
	return level


func _on_validate() -> void:
	var level := _build_level_def()
	var errors: PackedStringArray = _Validator.validate(level)
	if errors.is_empty():
		_set_status("Level is valid!")
	else:
		_set_status("Errors: " + "; ".join(errors))


func _on_save() -> void:
	var level := _build_level_def()
	var errors: PackedStringArray = _Validator.validate(level)
	if not errors.is_empty():
		_set_status("Fix errors before saving: " + errors[0])
		return
	var safe_name := _level_name.to_snake_case().replace(" ", "_")
	if safe_name.is_empty():
		safe_name = "custom_level"
	var path := _Serializer.save_level(level, safe_name)
	if path.is_empty():
		_set_status("Save failed!")
	else:
		_set_status("Saved: " + safe_name)


func _on_load() -> void:
	var levels := _Serializer.list_levels()
	if levels.is_empty():
		_set_status("No custom levels found.")
		return
	# Load the most recent one (last alphabetically)
	var filename: String = levels[levels.size() - 1]
	var level := _Serializer.load_level(filename)
	if level == null:
		_set_status("Failed to load: " + filename)
		return
	_level_name = level.level_name
	_name_input.text = _level_name
	_chapter = level.chapter
	_starting_gold = level.starting_gold
	_starting_lives = level.starting_lives
	_battery = level.battery_capacity
	_grid.load_from_level(level)
	_wave_editor.waves = level.waves
	_set_status("Loaded: " + filename)


func _on_play_test() -> void:
	var level := _build_level_def()
	var errors: PackedStringArray = _Validator.validate(level)
	if not errors.is_empty():
		_set_status("Fix errors first: " + errors[0])
		return
	level.id = 0
	get_tree().set_meta("selected_level", 0)
	get_tree().set_meta("custom_level", level)
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")


func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")
