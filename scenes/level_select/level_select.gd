extends Control

## Level select scene — 6 chapter tabs, 10 levels each, star display.

const BG_COLOR := Color8(18, 20, 28)
const COLS := 5
const BTN_W := 100.0
const BTN_H := 80.0
const GAP := 15.0
const START_X := 60.0
const START_Y := 120.0
const TAB_W := 180.0
const TAB_H := 30.0
const TAB_Y := 50.0
const STAR_FILLED := Color8(255, 220, 50)
const STAR_EMPTY := Color8(50, 50, 55)

var selected_chapter: int = 0
var _chapter_tabs: Array[Button] = []
var _level_grid: Control  # custom-drawn level buttons
var _rp_label: Label
var _back_button: Button


func _ready() -> void:
	_build_ui()
	_refresh()


func _build_ui() -> void:
	# Background
	var bg := ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)

	# Title
	var title := Label.new()
	title.text = tr("UI_SELECT_LEVEL")
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color8(200, 200, 220))
	title.position = Vector2(20, 10)
	add_child(title)

	# RP display
	_rp_label = Label.new()
	_rp_label.add_theme_font_size_override("font_size", 16)
	_rp_label.add_theme_color_override("font_color", Color8(100, 200, 255))
	_rp_label.position = Vector2(1160, 14)
	_rp_label.size = Vector2(120, 24)
	add_child(_rp_label)

	# Chapter tabs
	var chapters: Array = GameData.chapters
	for c in chapters.size():
		var tab := Button.new()
		tab.text = tr("UI_CHAPTER") % [c + 1, chapters[c].name]
		tab.custom_minimum_size = Vector2(TAB_W, TAB_H)
		tab.position = Vector2(20 + c * (TAB_W + 10), TAB_Y)
		tab.add_theme_font_size_override("font_size", 14)
		tab.pressed.connect(_on_chapter_selected.bind(c))
		add_child(tab)
		_chapter_tabs.append(tab)

	# Level grid (custom draw)
	_level_grid = Control.new()
	_level_grid.set_anchors_preset(PRESET_FULL_RECT)
	_level_grid.mouse_filter = Control.MOUSE_FILTER_STOP
	_level_grid.gui_input.connect(_on_grid_input)
	_level_grid.draw.connect(_draw_levels)
	add_child(_level_grid)

	# Back button
	_back_button = Button.new()
	_back_button.text = tr("UI_BACK")
	_back_button.custom_minimum_size = Vector2(100, 35)
	_back_button.position = Vector2(20, 670)
	_back_button.add_theme_font_size_override("font_size", 16)
	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = Color8(35, 38, 48)
	btn_style.border_color = Color8(70, 80, 100)
	btn_style.set_border_width_all(1)
	_back_button.add_theme_stylebox_override("normal", btn_style)
	var btn_hover := StyleBoxFlat.new()
	btn_hover.bg_color = Color8(50, 55, 68)
	btn_hover.border_color = Color8(100, 110, 140)
	btn_hover.set_border_width_all(1)
	_back_button.add_theme_stylebox_override("hover", btn_hover)
	_back_button.add_theme_stylebox_override("pressed", btn_hover)
	_back_button.add_theme_color_override("font_color", Color8(180, 180, 200))
	_back_button.pressed.connect(_on_back_pressed)
	add_child(_back_button)


func _refresh() -> void:
	_rp_label.text = tr("UI_RP") % SaveManager.save.rp_available
	_update_tab_styles()
	_level_grid.queue_redraw()


func _update_tab_styles() -> void:
	for i in _chapter_tabs.size():
		var tab := _chapter_tabs[i]
		var is_sel := (i == selected_chapter)
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color8(50, 60, 80) if is_sel else Color8(28, 30, 38)
		normal.border_color = Color8(100, 120, 180) if is_sel else Color8(50, 55, 65)
		normal.set_border_width_all(1)
		tab.add_theme_stylebox_override("normal", normal)
		var hover := StyleBoxFlat.new()
		hover.bg_color = Color8(50, 60, 80) if is_sel else Color8(40, 45, 60)
		hover.border_color = normal.border_color
		hover.set_border_width_all(1)
		tab.add_theme_stylebox_override("hover", hover)
		tab.add_theme_stylebox_override("pressed", hover)
		tab.add_theme_color_override("font_color",
			Color8(220, 220, 255) if is_sel else Color8(130, 130, 150))


func _draw_levels() -> void:
	var ch: Dictionary = GameData.chapters[selected_chapter]
	var first_level: int = ch.first_level
	var last_level: int = ch.last_level

	for lvl in range(first_level, last_level + 1):
		var idx := lvl - first_level
		var row := idx / COLS
		var col := idx % COLS
		var bx := START_X + col * (BTN_W + GAP)
		var by := START_Y + row * (BTN_H + GAP)
		var rect := Rect2(bx, by, BTN_W, BTN_H)

		var unlocked := lvl <= SaveManager.save.highest_level_unlocked
		var stars: int = SaveManager.save.level_stars[lvl - 1]

		# Background
		var bg_color := Color8(35, 38, 48) if unlocked else Color8(22, 22, 28)
		_level_grid.draw_rect(rect, bg_color)
		var border_color := Color8(70, 80, 100) if unlocked else Color8(35, 35, 40)
		_level_grid.draw_rect(rect, border_color, false, 1.0)

		# Level number
		var num_color := Color8(200, 200, 220) if unlocked else Color8(60, 60, 70)
		_draw_text_on(_level_grid, str(lvl), Vector2(bx + 10, by + 8), 20, num_color)

		# Stars or LOCKED
		if unlocked:
			for s in 3:
				var sx := bx + 15 + s * 22.0
				var sy := by + 50.0
				var sc := STAR_FILLED if s < stars else STAR_EMPTY
				_level_grid.draw_rect(Rect2(sx, sy, 16, 16), sc)
		else:
			_draw_text_on(_level_grid, tr("UI_LOCKED"), Vector2(bx + 15, by + 50), 14,
				Color8(60, 60, 70))


func _draw_text_on(node: Control, text: String, pos: Vector2, font_size: int,
		color: Color) -> void:
	var font := ThemeDB.fallback_font
	node.draw_string(font, pos + Vector2(0, font_size), text, HORIZONTAL_ALIGNMENT_LEFT,
		-1, font_size, color)


func _on_grid_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mpos: Vector2 = event.position
		var ch: Dictionary = GameData.chapters[selected_chapter]
		for lvl in range(ch.first_level, ch.last_level + 1):
			var idx: int = lvl - ch.first_level
			var row: int = idx / COLS
			var col: int = idx % COLS
			var bx: float = START_X + col * (BTN_W + GAP)
			var by: float = START_Y + row * (BTN_H + GAP)
			if Rect2(bx, by, BTN_W, BTN_H).has_point(mpos):
				if lvl <= SaveManager.save.highest_level_unlocked:
					_start_level(lvl)
				return


func _on_chapter_selected(chapter: int) -> void:
	selected_chapter = chapter
	_refresh()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")


func _start_level(level_num: int) -> void:
	# Store chosen level in a meta on the tree root so game scene can read it
	get_tree().set_meta("selected_level", level_num)
	get_tree().change_scene_to_file("res://scenes/game/game.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_back_pressed()
