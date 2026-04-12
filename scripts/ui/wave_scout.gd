extends Node2D

## Wave preview — shows what enemies are coming in the next wave

var gs: GameState
var font: Font

func setup(game_state: GameState) -> void:
	gs = game_state

func _draw() -> void:
	if not gs or not font:
		return
	if gs.phase == Enums.GamePhase.WON or gs.phase == Enums.GamePhase.LOST:
		return

	var next_wave := gs.current_wave
	if gs.spawning_active:
		next_wave += 1
	if next_wave >= gs.wave_defs.size():
		return

	var panel_x := float(GameState.GRID_COLS * GameState.CELL_SIZE)
	var y := 550.0  # Bottom of panel area

	draw_string(font, Vector2(panel_x + 10, y), tr("UI_NEXT_WAVE"),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.6, 0.65, 0.8))
	y += 20

	var wave: Dictionary = gs.wave_defs[next_wave]
	for group in wave.groups:
		var edef: EnemyDef = GameData.get_enemy_def(group.type)
		draw_rect(Rect2(panel_x + 10, y - 8, 10, 10), edef.color)
		draw_string(font, Vector2(panel_x + 26, y), "%s x%d" % [edef.enemy_name, group.count],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.7, 0.75, 0.85))
		y += 16

func _process(_dt: float) -> void:
	queue_redraw()
