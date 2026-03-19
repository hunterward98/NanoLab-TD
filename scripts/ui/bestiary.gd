extends Control
## Pathogen Database — main scene controller with enemy list and filter tabs.

const BESTIARY_DETAIL := preload("res://scripts/ui/bestiary_detail.gd")

# Layout constants
const BG_COLOR := Color8(15, 18, 25)
const GRID_LINE_COLOR := Color8(25, 28, 35)
const TAB_COLOR := Color8(40, 45, 55)
const TAB_HOVER := Color8(55, 62, 75)
const TAB_ACTIVE := Color8(50, 80, 120)
const PORTRAIT_SIZE := 48
const PORTRAIT_GAP := 6
const LIST_WIDTH := 380
const HEADER_HEIGHT := 50
const TAB_HEIGHT := 36

# Filter modes
enum FilterMode { ALL, CHAPTER, BOSSES }

var _filter_mode: int = FilterMode.ALL
var _filter_chapter: int = 1
var _selected_type: int = -1
var _displayed_types: Array[int] = []

# UI refs
var _bg: ColorRect
var _grid_control: Control
var _title_label: Label
var _back_btn: Button
var _tab_container: HBoxContainer
var _tab_scroll: ScrollContainer
var _list_scroll: ScrollContainer
var _list_grid: GridContainer
var _detail_panel: Control
var _portrait_buttons: Array[Button] = []

# Detail panel handler
var _detail: RefCounted


func _ready() -> void:
	_build_ui()
	_detail = BESTIARY_DETAIL.new()
	_detail.build(_detail_panel)
	_apply_filter(FilterMode.ALL, 0)


func _build_ui() -> void:
	_build_background()
	_build_header()
	_build_tabs()
	_build_list_panel()
	_build_detail_area()


func _build_background() -> void:
	_bg = ColorRect.new()
	_bg.color = BG_COLOR
	_bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_bg)
	_grid_control = Control.new()
	_grid_control.set_anchors_preset(PRESET_FULL_RECT)
	_grid_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_grid_control)
	_grid_control.draw.connect(_draw_grid.bind(_grid_control))
	_grid_control.queue_redraw()


func _build_header() -> void:
	_title_label = Label.new()
	_title_label.text = tr("UI_PATHOGEN_DATABASE")
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 24)
	_title_label.add_theme_color_override("font_color", Color8(200, 220, 255))
	_title_label.position = Vector2(0, 8)
	_title_label.size = Vector2(1280, 36)
	add_child(_title_label)
	_back_btn = _make_button(tr("UI_BACK"), Vector2(10, 8), Vector2(100, 32))
	_back_btn.pressed.connect(_on_back)
	add_child(_back_btn)


func _build_tabs() -> void:
	_tab_scroll = ScrollContainer.new()
	_tab_scroll.position = Vector2(10, HEADER_HEIGHT)
	_tab_scroll.size = Vector2(LIST_WIDTH, TAB_HEIGHT)
	_tab_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_tab_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_tab_scroll)
	_tab_container = HBoxContainer.new()
	_tab_container.add_theme_constant_override("separation", 3)
	_tab_scroll.add_child(_tab_container)
	_create_tab_buttons()


func _create_tab_buttons() -> void:
	# "All" tab
	var all_btn := _make_tab(tr("UI_FILTER_ALL"))
	all_btn.pressed.connect(_apply_filter.bind(FilterMode.ALL, 0))
	_tab_container.add_child(all_btn)
	# Chapter tabs 1-10
	for ch in range(1, 11):
		var ch_btn := _make_tab("Ch.%d" % ch)
		ch_btn.pressed.connect(_apply_filter.bind(FilterMode.CHAPTER, ch))
		_tab_container.add_child(ch_btn)
	# Bosses tab
	var boss_btn := _make_tab(tr("UI_FILTER_BOSSES"))
	boss_btn.pressed.connect(_apply_filter.bind(FilterMode.BOSSES, 0))
	_tab_container.add_child(boss_btn)


func _build_list_panel() -> void:
	var list_top: float = HEADER_HEIGHT + TAB_HEIGHT + 4
	_list_scroll = ScrollContainer.new()
	_list_scroll.position = Vector2(10, list_top)
	_list_scroll.size = Vector2(LIST_WIDTH, 720 - list_top - 10)
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_list_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	add_child(_list_scroll)
	_list_grid = GridContainer.new()
	_list_grid.columns = 6
	_list_grid.add_theme_constant_override("h_separation", PORTRAIT_GAP)
	_list_grid.add_theme_constant_override("v_separation", PORTRAIT_GAP)
	_list_scroll.add_child(_list_grid)


func _build_detail_area() -> void:
	_detail_panel = Control.new()
	_detail_panel.position = Vector2(LIST_WIDTH + 30, HEADER_HEIGHT)
	var pw: float = 1280.0 - LIST_WIDTH - 40.0
	_detail_panel.size = Vector2(pw, 720.0 - HEADER_HEIGHT - 10.0)
	add_child(_detail_panel)


func _apply_filter(mode: int, chapter: int) -> void:
	_filter_mode = mode
	_filter_chapter = chapter
	_refresh_list()


func _refresh_list() -> void:
	_displayed_types.clear()
	_portrait_buttons.clear()
	for child in _list_grid.get_children():
		child.queue_free()
	match _filter_mode:
		FilterMode.ALL:
			_displayed_types = BestiaryData.get_all_types()
		FilterMode.CHAPTER:
			_displayed_types = _get_chapter_enemies(_filter_chapter)
		FilterMode.BOSSES:
			_displayed_types = BestiaryData.get_boss_types()
	for etype in _displayed_types:
		_add_portrait(etype)
	if _displayed_types.size() > 0 and _selected_type < 0:
		_select_enemy(_displayed_types[0])


func _get_chapter_enemies(chapter: int) -> Array[int]:
	var result: Array[int] = BestiaryData.get_enemies_for_chapter(chapter)
	# Also add boss for this chapter
	var E := Enums.EnemyType
	for i in range(E.BOSS_MEGA_RHINOVIRUS, E.COUNT):
		var edef: EnemyDef = GameData.get_enemy_def(i)
		if edef.boss_chapter == chapter:
			result.append(i)
	return result


func _add_portrait(etype: int) -> void:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(PORTRAIT_SIZE, PORTRAIT_SIZE)
	btn.size = Vector2(PORTRAIT_SIZE, PORTRAIT_SIZE)
	var seen: bool = _is_enemy_seen(etype)
	var edef: EnemyDef = GameData.get_enemy_def(etype)
	_style_portrait(btn, edef, seen)
	btn.pressed.connect(_select_enemy.bind(etype))
	_list_grid.add_child(btn)
	_portrait_buttons.append(btn)


func _style_portrait(btn: Button, edef: EnemyDef, seen: bool) -> void:
	var sb := StyleBoxFlat.new()
	if seen:
		sb.bg_color = edef.color.darkened(0.3)
		sb.border_color = edef.color
		btn.text = edef.enemy_name.substr(0, 2).to_upper()
	else:
		sb.bg_color = Color8(25, 25, 30)
		sb.border_color = Color8(50, 50, 60)
		btn.text = "??"
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(3)
	btn.add_theme_stylebox_override("normal", sb)
	var hover_sb := sb.duplicate()
	hover_sb.border_color = Color8(150, 180, 220)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", hover_sb)
	btn.add_theme_font_size_override("font_size", 12)
	var font_col := Color8(220, 220, 240) if seen else Color8(80, 80, 100)
	btn.add_theme_color_override("font_color", font_col)


func _is_enemy_seen(etype: int) -> bool:
	if etype < 0 or etype >= SaveData.MAX_ENEMIES:
		return false
	return SaveManager.save.enemies_seen[etype]


func _select_enemy(etype: int) -> void:
	_selected_type = etype
	var seen: bool = _is_enemy_seen(etype)
	var edef: EnemyDef = GameData.get_enemy_def(etype)
	var defeat_count: int = _get_defeat_count(etype)
	_detail.show_enemy(edef, seen, defeat_count)


func _get_defeat_count(etype: int) -> int:
	if etype < 0 or etype >= SaveManager.save.enemy_defeat_count.size():
		return 0
	return SaveManager.save.enemy_defeat_count[etype]


func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")


func _make_button(text: String, pos: Vector2, sz: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.position = pos
	btn.size = sz
	btn.add_theme_font_size_override("font_size", 14)
	var sb := StyleBoxFlat.new()
	sb.bg_color = TAB_COLOR
	sb.border_color = Color8(60, 68, 80)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("normal", sb)
	var hover := sb.duplicate()
	hover.bg_color = TAB_HOVER
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_color_override("font_color", Color8(200, 210, 230))
	return btn


func _make_tab(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(50, TAB_HEIGHT - 4)
	btn.add_theme_font_size_override("font_size", 12)
	var sb := StyleBoxFlat.new()
	sb.bg_color = TAB_COLOR
	sb.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("normal", sb)
	var hover := sb.duplicate()
	hover.bg_color = TAB_HOVER
	btn.add_theme_stylebox_override("hover", hover)
	var active := sb.duplicate()
	active.bg_color = TAB_ACTIVE
	btn.add_theme_stylebox_override("pressed", active)
	btn.add_theme_color_override("font_color", Color8(180, 190, 210))
	btn.add_theme_color_override("font_hover_color", Color8(220, 230, 250))
	return btn


func _draw_grid(node: Control) -> void:
	var sz := get_viewport_rect().size
	for x in range(0, int(sz.x), 40):
		node.draw_rect(Rect2(x, 0, 1, sz.y), GRID_LINE_COLOR)
	for y in range(0, int(sz.y), 40):
		node.draw_rect(Rect2(0, y, sz.x, 1), GRID_LINE_COLOR)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_back()
