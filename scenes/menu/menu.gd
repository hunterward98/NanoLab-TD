extends Control

## Main menu scene — title screen with Play, Research, Settings, Quit.

var title_anim: float = 0.0

# UI references (built in _ready)
var _bg: ColorRect
var _grid_container: Control
var _title_label: Label
var _subtitle_label: Label
var _rp_label: Label
var _stars_label: Label
var _version_label: Label
var _button_container: VBoxContainer
var _buttons: Array[Button] = []

const BG_COLOR := Color8(15, 18, 25)
const GRID_LINE_COLOR := Color8(25, 28, 35)

const BUTTON_KEYS := ["UI_PLAY", "UI_RESEARCH_LAB", "UI_PATHOGEN_DATABASE", "UI_ACHIEVEMENTS", "UI_SETTINGS", "UI_QUIT"]
const BUTTON_COLORS := [
	{"color": Color8(50, 100, 60),  "hover": Color8(70, 140, 80)},
	{"color": Color8(50, 70, 120),  "hover": Color8(70, 100, 160)},
	{"color": Color8(70, 60, 100),  "hover": Color8(100, 85, 140)},
	{"color": Color8(100, 80, 40),  "hover": Color8(140, 110, 60)},
	{"color": Color8(60, 60, 80),   "hover": Color8(90, 90, 120)},
	{"color": Color8(100, 50, 50),  "hover": Color8(140, 70, 70)},
]


func _ready() -> void:
	_build_ui()
	_update_stats()


func _process(dt: float) -> void:
	title_anim += dt
	_title_label.position.y = 100 + sin(title_anim * 0.8) * 3.0


func _build_ui() -> void:
	# Background
	_bg = ColorRect.new()
	_bg.color = BG_COLOR
	_bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(_bg)

	# Decorative grid lines
	_grid_container = Control.new()
	_grid_container.set_anchors_preset(PRESET_FULL_RECT)
	_grid_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_grid_container)
	_grid_container.draw.connect(_draw_grid.bind(_grid_container))
	_grid_container.queue_redraw()

	# Title
	_title_label = Label.new()
	_title_label.text = tr("UI_NANOLAB_TD")
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 36)
	_title_label.add_theme_color_override("font_color", Color8(200, 220, 255))
	_title_label.position = Vector2(0, 50)
	_title_label.size = Vector2(640, 25)
	add_child(_title_label)

	# Subtitle
	_subtitle_label = Label.new()
	_subtitle_label.text = tr("UI_SUBTITLE")
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.add_theme_font_size_override("font_size", 18)
	_subtitle_label.add_theme_color_override("font_color", Color8(120, 140, 180))
	_subtitle_label.position = Vector2(0, 73)
	_subtitle_label.size = Vector2(640, 15)
	add_child(_subtitle_label)

	# RP display
	_rp_label = Label.new()
	_rp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rp_label.add_theme_font_size_override("font_size", 18)
	_rp_label.add_theme_color_override("font_color", Color8(100, 200, 255))
	_rp_label.position = Vector2(0, 100)
	_rp_label.size = Vector2(640, 12)
	add_child(_rp_label)

	# Stars display
	_stars_label = Label.new()
	_stars_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stars_label.add_theme_font_size_override("font_size", 18)
	_stars_label.add_theme_color_override("font_color", Color8(255, 220, 80))
	_stars_label.position = Vector2(0, 112)
	_stars_label.size = Vector2(640, 12)
	add_child(_stars_label)

	# Button container
	_button_container = VBoxContainer.new()
	_button_container.position = Vector2(260, 140)
	_button_container.size = Vector2(120, 140)
	_button_container.add_theme_constant_override("separation", 8)
	add_child(_button_container)

	for i in BUTTON_KEYS.size():
		var btn := Button.new()
		btn.text = tr(BUTTON_KEYS[i])
		btn.custom_minimum_size = Vector2(120, 25)
		btn.add_theme_font_size_override("font_size", 18)
		_style_button(btn, BUTTON_COLORS[i].color, BUTTON_COLORS[i].hover)
		btn.pressed.connect(_on_button_pressed.bind(i))
		_button_container.add_child(btn)
		_buttons.append(btn)

	# Version
	_version_label = Label.new()
	_version_label.text = "v0.3 - Phase E"
	_version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_version_label.add_theme_font_size_override("font_size", 12)
	_version_label.add_theme_color_override("font_color", Color8(60, 65, 80))
	_version_label.set_anchors_preset(PRESET_BOTTOM_WIDE)
	_version_label.position = Vector2(0, -15)
	_version_label.size = Vector2(640, 12)
	add_child(_version_label)


func _style_button(btn: Button, base_color: Color, hover_color: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = base_color
	normal.border_color = Color(base_color.r + 0.16, base_color.g + 0.16, base_color.b + 0.16)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("normal", normal)

	var hovered := StyleBoxFlat.new()
	hovered.bg_color = hover_color
	hovered.border_color = Color(hover_color.r + 0.16, hover_color.g + 0.16, hover_color.b + 0.16)
	hovered.set_border_width_all(1)
	hovered.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("hover", hovered)

	var pressed := hovered.duplicate()
	btn.add_theme_stylebox_override("pressed", pressed)

	btn.add_theme_color_override("font_color", Color8(220, 220, 240))
	btn.add_theme_color_override("font_hover_color", Color8(240, 240, 255))


func _draw_grid(node: Control) -> void:
	var win_size := Vector2(640, 360)  # Fixed design resolution
	for x in range(0, int(win_size.x), 20):
		node.draw_rect(Rect2(x, 0, 1, win_size.y), GRID_LINE_COLOR)
	for y in range(0, int(win_size.y), 40):
		node.draw_rect(Rect2(0, y, win_size.x, 1), GRID_LINE_COLOR)


func _update_stats() -> void:
	_rp_label.text = tr("UI_RESEARCH_POINTS") % SaveManager.save.rp_available
	var total_stars := 0
	for s in SaveManager.save.level_stars:
		total_stars += s
	_stars_label.text = tr("UI_STARS") % [total_stars, SaveData.MAX_LEVELS * 3]


func _on_button_pressed(index: int) -> void:
	match index:
		0:  # Play
			get_tree().change_scene_to_file("res://scenes/level_select/level_select.tscn")
		1:  # Research
			get_tree().change_scene_to_file("res://scenes/research/research.tscn")
		2:  # Pathogen Database
			get_tree().change_scene_to_file("res://scenes/bestiary/bestiary.tscn")
		3:  # Achievements
			get_tree().change_scene_to_file("res://scenes/achievements/achievements.tscn")
		4:  # Settings
			get_tree().change_scene_to_file("res://scenes/settings/settings.tscn")
		5:  # Quit
			get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().quit()
