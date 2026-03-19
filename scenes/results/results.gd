extends Control

## Results scene — shows stars earned, stats, and navigation buttons.

const BG_COLOR := Color8(18, 20, 28)
const BTN_W := 220.0
const BTN_H := 32.0
const BTN_GAP := 8.0
const BTN_START_Y := 390.0

var level_num: int = 1
var stars: int = 0
var lives: int = 0
var lives_max: int = 0
var kills: int = 0
var gold_earned: int = 0
var rp_earned: int = 0
var anim_timer: float = 0.0
var rp_awarded: bool = false

var _canvas: Control  # custom draw area
var _buttons: Array[Button] = []


func _ready() -> void:
	# Read results from tree meta (set by game scene)
	level_num = get_tree().get_meta("result_level", 1)
	stars = get_tree().get_meta("result_stars", 0)
	lives = get_tree().get_meta("result_lives", 0)
	lives_max = get_tree().get_meta("result_lives_max", 20)
	kills = get_tree().get_meta("result_kills", 0)
	gold_earned = get_tree().get_meta("result_gold", 0)
	rp_earned = SaveData.calc_rp_reward(stars)

	_build_ui()


func _process(dt: float) -> void:
	anim_timer += dt

	# Award RP once after reveal animation
	if not rp_awarded and anim_timer > 1.0:
		rp_awarded = true
		_award_rp()

	# Show buttons after animation
	for btn in _buttons:
		btn.visible = anim_timer > 1.5

	_canvas.queue_redraw()


func _build_ui() -> void:
	# Background
	var bg := ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)

	# Canvas for custom drawing (stars, stats)
	_canvas = Control.new()
	_canvas.set_anchors_preset(PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_on_canvas_draw)
	add_child(_canvas)

	# Navigation buttons
	var labels := [tr("UI_NEXT_LEVEL"), tr("UI_RESEARCH_LAB"), tr("UI_LEVEL_SELECT"), tr("UI_MAIN_MENU")]
	for i in labels.size():
		var btn := Button.new()
		btn.text = labels[i]
		btn.custom_minimum_size = Vector2(BTN_W, BTN_H)
		var bx := 640.0 - BTN_W / 2.0
		var by := BTN_START_Y + i * (BTN_H + BTN_GAP)
		btn.position = Vector2(bx, by)
		btn.add_theme_font_size_override("font_size", 16)
		btn.visible = false
		_style_result_button(btn, i == 0 and (stars == 0 or level_num >= SaveData.MAX_LEVELS))
		btn.pressed.connect(_on_button_pressed.bind(i))
		add_child(btn)
		_buttons.append(btn)


func _on_canvas_draw() -> void:
	var win_w := 1280.0
	var font := ThemeDB.fallback_font

	# Title
	var victory := stars > 0
	var title_text := tr("UI_LEVEL_COMPLETE") if victory else tr("UI_LEVEL_FAILED")
	var title_color := Color8(100, 255, 150) if victory else Color8(255, 100, 100)
	_canvas.draw_string(font, Vector2(win_w / 2.0 - 120, 70), title_text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 28, title_color)

	# Level label
	_canvas.draw_string(font, Vector2(win_w / 2.0 - 40, 100), tr("UI_LEVEL") % level_num,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color8(150, 150, 170))

	# Stars (animated reveal)
	var star_size := 50.0
	var star_gap := 20.0
	var total_star_w := 3 * star_size + 2 * star_gap
	var star_start_x := win_w / 2.0 - total_star_w / 2.0
	var star_y := 120.0

	for i in 3:
		var reveal_time := 0.3 + i * 0.3
		var earned := i < stars and anim_timer > reveal_time
		var sx := star_start_x + i * (star_size + star_gap)
		_canvas.draw_rect(Rect2(sx, star_y, star_size, star_size), Color8(40, 40, 50))
		_canvas.draw_rect(Rect2(sx, star_y, star_size, star_size), Color8(60, 60, 70), false, 1.0)
		if earned:
			_canvas.draw_rect(
				Rect2(sx + 5, star_y + 5, star_size - 10, star_size - 10),
				Color8(255, 220, 50))

	# Stats box
	var box_x := win_w / 2.0 - 150
	var box_y := 200.0
	_canvas.draw_rect(Rect2(box_x, box_y, 300, 160), Color8(28, 30, 38))
	_canvas.draw_rect(Rect2(box_x, box_y, 300, 160), Color8(60, 65, 80), false, 1.0)

	var sy := box_y + 30
	_canvas.draw_string(font, Vector2(box_x + 20, sy),
		tr("UI_LIVES_STAT") % [lives, lives_max],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color8(220, 100, 100))
	sy += 26
	_canvas.draw_string(font, Vector2(box_x + 20, sy),
		tr("UI_ENEMIES_KILLED") % kills,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color8(200, 200, 220))
	sy += 26
	_canvas.draw_string(font, Vector2(box_x + 20, sy),
		tr("UI_GOLD_EARNED") % gold_earned,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color8(255, 220, 80))
	sy += 26

	if rp_awarded:
		_canvas.draw_string(font, Vector2(box_x + 20, sy),
			tr("UI_RP_EARNED") % rp_earned,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color8(100, 200, 255))
		sy += 26
		_canvas.draw_string(font, Vector2(box_x + 20, sy),
			tr("UI_TOTAL_RP") % SaveManager.save.rp_available,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color8(80, 180, 255))


func _award_rp() -> void:
	var prev_stars := SaveManager.save.level_stars[level_num - 1]
	if stars > prev_stars:
		var rp_delta := stars - prev_stars
		SaveManager.save.rp_available += rp_delta
		SaveManager.save.rp_total_earned += rp_delta
		SaveManager.save.level_stars[level_num - 1] = stars

	# Unlock next level
	if stars > 0 and level_num >= SaveManager.save.highest_level_unlocked:
		SaveManager.save.highest_level_unlocked = mini(level_num + 1, SaveData.MAX_LEVELS)

	SaveManager.save_dirty = true
	SaveManager.save_game()


func _style_result_button(btn: Button, disabled_look: bool) -> void:
	if disabled_look:
		btn.disabled = true
		var style := StyleBoxFlat.new()
		style.bg_color = Color8(25, 25, 30)
		style.border_color = Color8(40, 40, 50)
		style.set_border_width_all(1)
		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_stylebox_override("disabled", style)
		btn.add_theme_color_override("font_color", Color8(60, 60, 70))
		btn.add_theme_color_override("font_disabled_color", Color8(60, 60, 70))
		return

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color8(35, 40, 52)
	normal.border_color = Color8(70, 80, 100)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("normal", normal)

	var hover := StyleBoxFlat.new()
	hover.bg_color = Color8(50, 65, 85)
	hover.border_color = Color8(120, 160, 220)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)

	btn.add_theme_color_override("font_color", Color8(180, 185, 200))
	btn.add_theme_color_override("font_hover_color", Color8(220, 230, 255))


func _on_button_pressed(index: int) -> void:
	match index:
		0:  # Next Level
			get_tree().set_meta("selected_level", level_num + 1)
			get_tree().change_scene_to_file("res://scenes/game/game.tscn")
		1:  # Research Lab
			get_tree().change_scene_to_file("res://scenes/research/research.tscn")
		2:  # Level Select
			get_tree().change_scene_to_file("res://scenes/level_select/level_select.tscn")
		3:  # Main Menu
			get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().change_scene_to_file("res://scenes/level_select/level_select.tscn")
