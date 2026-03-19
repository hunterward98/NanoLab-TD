extends Control

## Settings scene — master, BGM, SFX volume sliders.

const SLIDER_X := 200.0
const SLIDER_W := 300.0
const SLIDER_START_Y := 180.0
const SLIDER_SPACING := 80.0

const BG_COLOR := Color8(18, 20, 28)
const LABEL_COLOR := Color8(180, 180, 200)
const TRACK_COLOR := Color8(40, 40, 50)
const FILL_COLOR := Color8(100, 200, 255)

var _sliders: Array[HSlider] = []
var _value_labels: Array[Label] = []
var _back_button: Button


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	# Background
	var bg := ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)

	# Title
	var title := Label.new()
	title.text = tr("SETTINGS_TITLE")
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color8(200, 200, 220))
	title.position = Vector2(20, 10)
	add_child(title)

	# Sliders
	var labels := [tr("SETTINGS_MASTER_VOLUME"), tr("SETTINGS_MUSIC_VOLUME"), tr("SETTINGS_SFX_VOLUME")]
	var initial_values := [
		SaveManager.settings.master_volume,
		SaveManager.settings.bgm_volume,
		SaveManager.settings.sfx_volume,
	]

	for i in 3:
		var sy := SLIDER_START_Y + i * SLIDER_SPACING

		# Label
		var lbl := Label.new()
		lbl.text = labels[i]
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", LABEL_COLOR)
		lbl.position = Vector2(40, sy)
		add_child(lbl)

		# Slider
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.01
		slider.value = initial_values[i]
		slider.position = Vector2(SLIDER_X, sy + 4)
		slider.size = Vector2(SLIDER_W, 16)
		slider.value_changed.connect(_on_slider_changed.bind(i))
		_style_slider(slider)
		add_child(slider)
		_sliders.append(slider)

		# Value label
		var val_lbl := Label.new()
		val_lbl.add_theme_font_size_override("font_size", 16)
		val_lbl.add_theme_color_override("font_color", Color8(150, 150, 170))
		val_lbl.position = Vector2(SLIDER_X + SLIDER_W + 15, sy)
		val_lbl.size = Vector2(60, 24)
		val_lbl.text = "%d%%" % int(initial_values[i] * 100)
		add_child(val_lbl)
		_value_labels.append(val_lbl)

	# Back button
	_back_button = Button.new()
	_back_button.text = tr("UI_BACK")
	_back_button.custom_minimum_size = Vector2(100, 35)
	_back_button.position = Vector2(20, 670)
	_back_button.add_theme_font_size_override("font_size", 16)
	_style_back_button(_back_button)
	_back_button.pressed.connect(_on_back_pressed)
	add_child(_back_button)


func _style_slider(slider: HSlider) -> void:
	# Track
	var track := StyleBoxFlat.new()
	track.bg_color = TRACK_COLOR
	track.set_corner_radius_all(2)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	slider.add_theme_stylebox_override("slider", track)

	# Fill (grabber area)
	var fill := StyleBoxFlat.new()
	fill.bg_color = FILL_COLOR
	fill.set_corner_radius_all(2)
	fill.content_margin_top = 3
	fill.content_margin_bottom = 3
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)


func _style_back_button(btn: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color8(40, 35, 38)
	normal.border_color = Color8(120, 80, 80)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("normal", normal)

	var hover := StyleBoxFlat.new()
	hover.bg_color = Color8(60, 50, 50)
	hover.border_color = Color8(120, 80, 80)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)

	btn.add_theme_color_override("font_color", Color8(200, 150, 150))
	btn.add_theme_color_override("font_hover_color", Color8(220, 170, 170))


func _on_slider_changed(value: float, index: int) -> void:
	_value_labels[index].text = "%d%%" % int(value * 100)
	match index:
		0: SaveManager.settings.master_volume = value
		1: SaveManager.settings.bgm_volume = value
		2: SaveManager.settings.sfx_volume = value
	SaveManager.save_settings()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_back_pressed()
