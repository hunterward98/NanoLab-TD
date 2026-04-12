extends Control

## Tabbed settings screen with Audio, Display, Gameplay, and Language tabs.
## Settings save immediately on change via SaveManager.save_settings().

const BG_COLOR := Color8(18, 20, 28)
const PANEL_COLOR := Color8(25, 28, 38)
const TAB_NORMAL := Color8(30, 33, 42)
const TAB_ACTIVE := Color8(50, 55, 70)
const TAB_HOVER := Color8(40, 44, 56)
const LABEL_COLOR := Color8(180, 180, 200)
const VALUE_COLOR := Color8(150, 150, 170)
const ACCENT := Color8(100, 200, 255)

const TAB_WIDTH := 200.0
const CONTENT_X := 220.0
const CONTENT_W := 800.0
const ROW_H := 50.0
const FONT_SIZE := 30
const TITLE_FONT_SIZE := 54

var _tab_buttons: Array[Button] = []
var _tab_panels: Array[Control] = []
var _current_tab: int = 0


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	_add_background()
	_add_title()
	_add_tab_buttons()
	_build_audio_tab()
	_build_display_tab()
	_build_gameplay_tab()
	_build_language_tab()
	_add_back_button()
	_select_tab(0)


func _add_background() -> void:
	var bg := ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)


func _add_title() -> void:
	var title := Label.new()
	title.text = tr("SETTINGS_TITLE")
	title.add_theme_font_size_override("font_size", TITLE_FONT_SIZE)
	title.add_theme_color_override("font_color", Color8(200, 200, 220))
	title.position = Vector2(20, 10)
	add_child(title)


# --- Tab Navigation ---

func _add_tab_buttons() -> void:
	var tab_keys := [
		"SETTINGS_AUDIO", "SETTINGS_DISPLAY",
		"SETTINGS_GAMEPLAY", "SETTINGS_LANGUAGE",
	]
	for i in tab_keys.size():
		var btn := Button.new()
		btn.text = tr(tab_keys[i])
		btn.custom_minimum_size = Vector2(TAB_WIDTH, 40)
		btn.position = Vector2(10, 55 + i * 45)
		btn.add_theme_font_size_override("font_size", FONT_SIZE)
		btn.pressed.connect(_on_tab_pressed.bind(i))
		_style_tab_button(btn, false)
		add_child(btn)
		_tab_buttons.append(btn)


func _on_tab_pressed(index: int) -> void:
	_select_tab(index)


func _select_tab(index: int) -> void:
	_current_tab = index
	for i in _tab_buttons.size():
		_style_tab_button(_tab_buttons[i], i == index)
	for i in _tab_panels.size():
		_tab_panels[i].visible = (i == index)


# --- Audio Tab ---

func _build_audio_tab() -> void:
	var panel := _create_tab_panel()
	var y := 10.0
	var keys := ["SETTINGS_MASTER_VOLUME", "SETTINGS_MUSIC_VOLUME",
		"SETTINGS_SFX_VOLUME", "SETTINGS_AMBIENT_VOLUME"]
	var values := [
		SaveManager.settings.master_volume,
		SaveManager.settings.bgm_volume,
		SaveManager.settings.sfx_volume,
		SaveManager.settings.ambient_volume,
	]
	for i in keys.size():
		_add_slider_row(panel, y, tr(keys[i]), values[i], 0.0, 1.0, 0.01,
			_on_audio_slider.bind(i), true)
		y += ROW_H + 15


func _on_audio_slider(value: float, index: int) -> void:
	match index:
		0: SaveManager.settings.master_volume = value
		1: SaveManager.settings.bgm_volume = value
		2: SaveManager.settings.sfx_volume = value
		3: SaveManager.settings.ambient_volume = value
	SaveManager.save_settings()


# --- Display Tab ---

var _window_scale_dropdown: OptionButton


func _build_display_tab() -> void:
	var panel := _create_tab_panel()
	var y := 10.0
	# Window Mode dropdown
	_add_window_mode_dropdown(panel, y)
	y += ROW_H + 15
	# Window Scale dropdown (only visible in windowed mode)
	_add_window_scale_dropdown(panel, y)
	y += ROW_H + 15
	# Text Scale slider (1.0 - 2.0)
	_add_slider_row(panel, y, tr("SETTINGS_TEXT_SCALE"),
		SaveManager.settings.text_scale, 1.0, 2.0, 0.1,
		_on_text_scale_changed, false, "%.1fx")
	y += ROW_H + 15
	# Screen Shake toggle
	_add_toggle_row(panel, y, tr("SETTINGS_SCREEN_SHAKE"),
		SaveManager.settings.screen_shake, _on_screen_shake_changed)
	y += ROW_H + 15
	# Show FPS toggle
	_add_toggle_row(panel, y, tr("SETTINGS_SHOW_FPS"),
		SaveManager.settings.show_fps, _on_show_fps_changed)


func _on_text_scale_changed(value: float, _lbl: Label) -> void:
	SaveManager.settings.text_scale = snapped(value, 0.1)
	_lbl.text = "%.1fx" % SaveManager.settings.text_scale
	SaveManager.save_settings()


func _on_screen_shake_changed(toggled_on: bool) -> void:
	SaveManager.settings.screen_shake = toggled_on
	SaveManager.save_settings()


func _on_show_fps_changed(toggled_on: bool) -> void:
	SaveManager.settings.show_fps = toggled_on
	SaveManager.save_settings()


func _add_window_mode_dropdown(panel: Control, y: float) -> void:
	var lbl := Label.new()
	lbl.text = tr("SETTINGS_WINDOW_MODE")
	lbl.add_theme_font_size_override("font_size", FONT_SIZE)
	lbl.add_theme_color_override("font_color", LABEL_COLOR)
	lbl.position = Vector2(20, y + 8)
	panel.add_child(lbl)

	var opt := OptionButton.new()
	opt.add_item(tr("SETTINGS_WINDOWED"), 0)
	opt.add_item(tr("SETTINGS_FULLSCREEN"), 1)
	opt.add_item(tr("SETTINGS_BORDERLESS"), 2)
	opt.position = Vector2(320, y + 4)
	opt.custom_minimum_size = Vector2(200, 32)
	opt.add_theme_font_size_override("font_size", FONT_SIZE)
	for i in opt.item_count:
		if opt.get_item_id(i) == SaveManager.settings.window_mode:
			opt.select(i)
			break
	opt.item_selected.connect(_on_window_mode_selected.bind(opt))
	panel.add_child(opt)


func _add_window_scale_dropdown(panel: Control, y: float) -> void:
	var lbl := Label.new()
	lbl.text = tr("SETTINGS_WINDOW_SCALE")
	lbl.add_theme_font_size_override("font_size", FONT_SIZE)
	lbl.add_theme_color_override("font_color", LABEL_COLOR)
	lbl.position = Vector2(20, y + 8)
	panel.add_child(lbl)

	_window_scale_dropdown = OptionButton.new()
	_window_scale_dropdown.add_item("1x (640x360)", 1)
	_window_scale_dropdown.add_item("2x (1280x720)", 2)
	_window_scale_dropdown.add_item("3x (1920x1080)", 3)
	_window_scale_dropdown.position = Vector2(320, y + 4)
	_window_scale_dropdown.custom_minimum_size = Vector2(200, 32)
	_window_scale_dropdown.add_theme_font_size_override("font_size", FONT_SIZE)
	for i in _window_scale_dropdown.item_count:
		if _window_scale_dropdown.get_item_id(i) == SaveManager.settings.window_scale:
			_window_scale_dropdown.select(i)
			break
	_window_scale_dropdown.item_selected.connect(_on_window_scale_selected)
	_window_scale_dropdown.visible = (SaveManager.settings.window_mode == 0)
	panel.add_child(_window_scale_dropdown)


func _on_window_mode_selected(index: int, opt: OptionButton) -> void:
	var mode := opt.get_item_id(index)
	SaveManager.settings.window_mode = mode
	DisplayManager.set_window_mode(mode)
	if mode == 0:
		DisplayManager.set_window_scale(SaveManager.settings.window_scale)
	if _window_scale_dropdown:
		_window_scale_dropdown.visible = (mode == 0)
	SaveManager.save_settings()


func _on_window_scale_selected(index: int) -> void:
	var scale := _window_scale_dropdown.get_item_id(index)
	SaveManager.settings.window_scale = scale
	DisplayManager.set_window_scale(scale)
	SaveManager.save_settings()


# --- Gameplay Tab ---

func _build_gameplay_tab() -> void:
	var panel := _create_tab_panel()
	var y := 10.0
	_add_speed_dropdown(panel, y)
	y += ROW_H + 15
	_add_toggle_row(panel, y, tr("SETTINGS_AUTO_WAVES"),
		SaveManager.settings.auto_start_waves, _on_auto_waves_changed)
	y += ROW_H + 15
	_add_slider_row(panel, y, tr("SETTINGS_CAM_SENSITIVITY"),
		SaveManager.settings.camera_pan_sensitivity, 0.25, 3.0, 0.05,
		_on_cam_pan_changed, false, "%d%%")
	y += ROW_H + 15
	_add_slider_row(panel, y, tr("SETTINGS_CAM_ZOOM_SENSITIVITY"),
		SaveManager.settings.camera_zoom_sensitivity, 0.25, 3.0, 0.05,
		_on_cam_zoom_changed, false, "%d%%")
	y += ROW_H + 15
	_add_toggle_row(panel, y, tr("SETTINGS_CAM_EDGE_PAN"),
		SaveManager.settings.camera_edge_pan, _on_edge_pan_changed)


func _add_speed_dropdown(panel: Control, y: float) -> void:
	var lbl := Label.new()
	lbl.text = tr("SETTINGS_GAME_SPEED")
	lbl.add_theme_font_size_override("font_size", FONT_SIZE)
	lbl.add_theme_color_override("font_color", LABEL_COLOR)
	lbl.position = Vector2(20, y + 8)
	panel.add_child(lbl)

	var opt := OptionButton.new()
	opt.add_item("1x", 1)
	opt.add_item("2x", 2)
	opt.add_item("3x", 3)
	opt.position = Vector2(320, y + 4)
	opt.custom_minimum_size = Vector2(120, 32)
	opt.add_theme_font_size_override("font_size", FONT_SIZE)
	# Select current value
	for i in opt.item_count:
		if opt.get_item_id(i) == SaveManager.settings.default_game_speed:
			opt.select(i)
			break
	opt.item_selected.connect(_on_speed_selected.bind(opt))
	panel.add_child(opt)


func _on_speed_selected(index: int, opt: OptionButton) -> void:
	SaveManager.settings.default_game_speed = opt.get_item_id(index)
	SaveManager.save_settings()


func _on_auto_waves_changed(toggled_on: bool) -> void:
	SaveManager.settings.auto_start_waves = toggled_on
	SaveManager.save_settings()


func _on_cam_pan_changed(value: float, lbl: Label) -> void:
	SaveManager.settings.camera_pan_sensitivity = value
	lbl.text = "%d%%" % int(value * 100)
	SaveManager.save_settings()


func _on_cam_zoom_changed(value: float, lbl: Label) -> void:
	SaveManager.settings.camera_zoom_sensitivity = value
	lbl.text = "%d%%" % int(value * 100)
	SaveManager.save_settings()


func _on_edge_pan_changed(toggled_on: bool) -> void:
	SaveManager.settings.camera_edge_pan = toggled_on
	SaveManager.save_settings()


# --- Language Tab ---

func _build_language_tab() -> void:
	var panel := _create_tab_panel()
	var y := 10.0

	var lbl := Label.new()
	lbl.text = tr("SETTINGS_LANGUAGE_LABEL")
	lbl.add_theme_font_size_override("font_size", FONT_SIZE)
	lbl.add_theme_color_override("font_color", LABEL_COLOR)
	lbl.position = Vector2(20, y + 8)
	panel.add_child(lbl)

	var opt := OptionButton.new()
	opt.add_item(tr("SETTINGS_LANGUAGE_EN"), 0)
	opt.add_item(tr("SETTINGS_LANGUAGE_ES"), 1)
	opt.position = Vector2(320, y + 4)
	opt.custom_minimum_size = Vector2(200, 32)
	opt.add_theme_font_size_override("font_size", FONT_SIZE)
	var current_idx := 0 if SaveManager.settings.language == "en" else 1
	opt.select(current_idx)
	opt.item_selected.connect(_on_language_selected)
	panel.add_child(opt)


func _on_language_selected(index: int) -> void:
	var locales := ["en", "es"]
	SaveManager.settings.language = locales[index]
	TranslationServer.set_locale(locales[index])
	SaveManager.save_settings()
	# Rebuild the UI to reflect the new language
	_rebuild_ui()


func _rebuild_ui() -> void:
	for child in get_children():
		child.queue_free()
	_tab_buttons.clear()
	_tab_panels.clear()
	# Defer to let queue_free complete
	await get_tree().process_frame
	_build_ui()


# --- Back / Input ---

func _add_back_button() -> void:
	var btn := Button.new()
	btn.text = tr("UI_BACK")
	btn.custom_minimum_size = Vector2(100, 35)
	btn.position = Vector2(20, 670)
	btn.add_theme_font_size_override("font_size", FONT_SIZE)
	_style_back_button(btn)
	btn.pressed.connect(_on_back_pressed)
	add_child(btn)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_back_pressed()


# --- UI Helpers ---

func _create_tab_panel() -> Control:
	var panel := Control.new()
	panel.position = Vector2(CONTENT_X, 55)
	panel.size = Vector2(CONTENT_W, 600)
	panel.visible = false
	add_child(panel)
	_tab_panels.append(panel)
	return panel


func _add_slider_row(
	parent: Control, y: float, label_text: String,
	initial: float, min_val: float, max_val: float, step: float,
	callback: Callable, is_percent: bool, fmt: String = "%d%%"
) -> void:
	var lbl := Label.new()
	lbl.text = label_text
	lbl.add_theme_font_size_override("font_size", FONT_SIZE)
	lbl.add_theme_color_override("font_color", LABEL_COLOR)
	lbl.position = Vector2(20, y + 8)
	parent.add_child(lbl)

	var slider := HSlider.new()
	slider.min_value = min_val
	slider.max_value = max_val
	slider.step = step
	slider.value = initial
	slider.position = Vector2(320, y + 12)
	slider.size = Vector2(280, 16)
	_style_slider(slider)
	parent.add_child(slider)

	var val_lbl := Label.new()
	val_lbl.add_theme_font_size_override("font_size", FONT_SIZE)
	val_lbl.add_theme_color_override("font_color", VALUE_COLOR)
	val_lbl.position = Vector2(615, y + 8)
	val_lbl.size = Vector2(80, 24)
	if is_percent:
		val_lbl.text = "%d%%" % int(initial * 100)
	else:
		val_lbl.text = fmt % _format_value(initial, fmt)
	parent.add_child(val_lbl)

	if is_percent:
		slider.value_changed.connect(
			func(v: float) -> void:
				val_lbl.text = "%d%%" % int(v * 100)
				callback.call(v)
		)
	else:
		slider.value_changed.connect(
			func(v: float) -> void:
				callback.call(v, val_lbl)
		)


func _format_value(value: float, fmt: String) -> float:
	if "x" in fmt:
		return value
	return value * 100.0


func _add_toggle_row(
	parent: Control, y: float, label_text: String,
	initial: bool, callback: Callable
) -> void:
	var lbl := Label.new()
	lbl.text = label_text
	lbl.add_theme_font_size_override("font_size", FONT_SIZE)
	lbl.add_theme_color_override("font_color", LABEL_COLOR)
	lbl.position = Vector2(20, y + 8)
	parent.add_child(lbl)

	var toggle := CheckButton.new()
	toggle.button_pressed = initial
	toggle.position = Vector2(320, y + 4)
	toggle.toggled.connect(callback)
	parent.add_child(toggle)


# --- Styling ---

func _style_slider(slider: HSlider) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color8(40, 40, 50)
	track.set_corner_radius_all(2)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	slider.add_theme_stylebox_override("slider", track)

	var fill := StyleBoxFlat.new()
	fill.bg_color = ACCENT
	fill.set_corner_radius_all(2)
	fill.content_margin_top = 3
	fill.content_margin_bottom = 3
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)


func _style_tab_button(btn: Button, active: bool) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = TAB_ACTIVE if active else TAB_NORMAL
	bg.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("normal", bg)

	var hover := StyleBoxFlat.new()
	hover.bg_color = TAB_ACTIVE if active else TAB_HOVER
	hover.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)

	var fc := ACCENT if active else LABEL_COLOR
	btn.add_theme_color_override("font_color", fc)
	btn.add_theme_color_override("font_hover_color", fc)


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
