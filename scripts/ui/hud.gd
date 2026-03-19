extends Control

## Top HUD bar — gold, battery, lives, wave info, speed/pause
## NOTE: Unused legacy script. HUD is built inline by game.gd.

var gs: GameState
var speed_multiplier: int = 1
var font: Font

signal speed_changed(multiplier: int)
signal pause_pressed

var gold_rect := Rect2()
var battery_rect := Rect2()
var lives_rect := Rect2()
var wave_rect := Rect2()
var speed_rect := Rect2()
var pause_rect := Rect2()

func setup(game_state: GameState) -> void:
	gs = game_state

func _draw() -> void:
	if not gs:
		return

	var hud_h := GameState.HUD_HEIGHT
	var w := 1280.0

	# Background
	draw_rect(Rect2(0, 0, w, hud_h), Color(0.08, 0.09, 0.14))
	draw_line(Vector2(0, hud_h), Vector2(w, hud_h), Color(0.2, 0.24, 0.35), 1.0)

	if not font:
		return

	var y := 26.0

	# Gold
	draw_string(font, Vector2(10, y), tr("UI_GOLD") % gs.gold, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.86, 0.2))
	gold_rect = Rect2(10, 4, 100, hud_h - 8)

	# Battery bar
	var bat_x := 130.0
	var bat_w := 150.0
	var bat_h := 16.0
	var bat_y := (hud_h - bat_h) / 2.0
	draw_rect(Rect2(bat_x, bat_y, bat_w, bat_h), Color(0.15, 0.15, 0.2))
	var bat_frac := gs.battery / maxf(gs.battery_max, 1.0)
	var bat_col := Color(0.2, 0.8, 1.0) if bat_frac > 0.3 else Color(1.0, 0.3, 0.2)
	draw_rect(Rect2(bat_x, bat_y, bat_w * bat_frac, bat_h), bat_col)
	draw_string(font, Vector2(bat_x + 4, y), "%d/%d" % [int(gs.battery), int(gs.battery_max)],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
	battery_rect = Rect2(bat_x, bat_y, bat_w, bat_h)

	# Lives
	draw_string(font, Vector2(310, y), tr("UI_LIVES") % [gs.lives, gs.lives_max],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14,
		Color(0.2, 1.0, 0.2) if gs.lives > gs.lives_max / 2 else Color(1.0, 0.3, 0.2))
	lives_rect = Rect2(310, 4, 120, hud_h - 8)

	# Wave
	var wave_text := tr("UI_WAVE") % [gs.current_wave + 1, gs.total_waves]
	if gs.phase == Enums.GamePhase.PREP:
		wave_text = tr("UI_PREP_PHASE")
	elif gs.phase == Enums.GamePhase.WON:
		wave_text = tr("UI_VICTORY")
	elif gs.phase == Enums.GamePhase.LOST:
		wave_text = tr("UI_DEFEATED")
	draw_string(font, Vector2(460, y), wave_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.8, 0.85, 1.0))
	wave_rect = Rect2(460, 4, 120, hud_h - 8)

	# Speed button
	var spd_x := 900.0
	speed_rect = Rect2(spd_x, 6, 60, hud_h - 12)
	draw_rect(speed_rect, Color(0.15, 0.18, 0.28))
	draw_rect(speed_rect, Color(0.3, 0.35, 0.5), false, 1.0)
	draw_string(font, Vector2(spd_x + 10, y), tr("UI_SPEED") % speed_multiplier,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.8, 0.9, 1.0))

	# Pause button
	var pause_x := 970.0
	pause_rect = Rect2(pause_x, 6, 60, hud_h - 12)
	draw_rect(pause_rect, Color(0.15, 0.18, 0.28))
	draw_rect(pause_rect, Color(0.3, 0.35, 0.5), false, 1.0)
	draw_string(font, Vector2(pause_x + 8, y), tr("UI_PAUSE"),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.8, 0.9, 1.0))

func _process(_dt: float) -> void:
	queue_redraw()

func handle_click(pos: Vector2) -> bool:
	if speed_rect.has_point(pos):
		speed_multiplier = (speed_multiplier % 3) + 1
		speed_changed.emit(speed_multiplier)
		return true
	if pause_rect.has_point(pos):
		pause_pressed.emit()
		return true
	return false
