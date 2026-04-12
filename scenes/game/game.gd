extends Node2D

## Main gameplay scene — grid, towers, enemies, HUD, tower panel.
## Translated from game_scene.cpp with child-node CanvasLayer architecture.

const _TileLoader := preload("res://scripts/game/tile_loader.gd")

# --- Constants ---
const CELL_SIZE := GameState.CELL_SIZE
const GRID_COLS := GameState.GRID_COLS
const GRID_ROWS := GameState.GRID_ROWS
const HUD_HEIGHT := GameState.HUD_HEIGHT
const PANEL_WIDTH := GameState.PANEL_WIDTH
const GAME_AREA_W := GRID_COLS * CELL_SIZE  # 1040
const GAME_AREA_H := GRID_ROWS * CELL_SIZE  # 680
const PANEL_X := GAME_AREA_W  # 1040

const TOWER_BTN_SIZE := 25
const TOWER_BTN_PAD := 4
const TOWER_BTNS_PER_ROW := 2
const SPEED_VALUES := [1.0, 2.0, 3.0]

const DMG_KEYS := ["DMG_HEAT", "DMG_CHEMICAL", "DMG_COLD", "DMG_LIGHT", "DMG_PHYSICAL", "DMG_BIO", "DMG_NONE"]
const DMG_COLORS := [
	Color8(255, 120, 60), Color8(120, 220, 80), Color8(100, 180, 255),
	Color8(255, 240, 100), Color8(180, 180, 180), Color8(200, 100, 220),
	Color8(120, 120, 120),
]

# --- State ---
var gs: GameState
var level_num: int = 1
var level_chapter: int = 0
var paused: bool = false
var game_speed: float = 1.0
var speed_index: int = 0

# Inspected tower
var inspected_tower: Node2D = null
var inspected_gx: int = -1
var inspected_gy: int = -1

# Grid redraw tracking
var _prev_hover_gx: int = -1
var _prev_hover_gy: int = -1

# End game
var end_timer: float = 0.0
var results_transitioning: bool = false

# Tile textures for grid rendering (empty dict = use color fallback)
var _tile_textures: Dictionary = {}

# Wave announcement
var wave_announce_active: bool = false
var wave_announce_timer: float = 0.0
var wave_announce_num: int = -1
var prev_wave: int = -1

# UI child nodes (from tscn)
@onready var grid_renderer: Node2D = $GridRenderer
@onready var zone_container: Node2D = $ZoneContainer
@onready var enemy_container: Node2D = $EnemyContainer
@onready var tower_container: Node2D = $TowerContainer
@onready var hud_layer: CanvasLayer = $HUD
@onready var panel_layer: CanvasLayer = $TowerPanel
@onready var pause_layer: CanvasLayer = $PauseOverlay

# HUD elements (built in code)
var _hud_panel: Control
var _gold_label: Label
var _battery_bar: Control
var _battery_label: Label
var _lives_label: Label
var _wave_label: Label
var _speed_button: Button
var _pause_button: Button

# Tower panel elements
var _tower_panel_bg: Control
var _tower_buttons: Array = []  # {button: Button, type: int}
var _info_label: RichTextLabel
var _upgrade_buttons: Array[Button] = []
var _sell_button: Button

# Pause menu
var _pause_bg: ColorRect

# Wave announcement label
var _wave_announce_label: Label

# Camera
var camera: GameCamera


func _ready() -> void:
	level_num = get_tree().get_meta("selected_level", 1)

	gs = GameState.new()
	gs.enemy_container = enemy_container
	gs.tower_container = tower_container
	gs.zone_container = zone_container

	var level: LevelDef = GameData.get_level(level_num)
	level_chapter = level.chapter
	_tile_textures = _TileLoader.get_chapter_tiles(level_chapter)

	# Apply global bonuses
	level.starting_gold = SaveManager.save.apply_gold_bonus(level.starting_gold)
	level.battery_capacity = SaveManager.save.apply_battery_bonus(level.battery_capacity)
	GameSystems.game_init(gs, level)

	prev_wave = -1

	_build_hud()
	_build_tower_panel()
	_build_pause_menu()
	_build_wave_announce()

	_setup_camera()

	grid_renderer.draw.connect(_draw_grid)
	grid_renderer.queue_redraw()


func _process(dt: float) -> void:
	if results_transitioning:
		return

	# Victory transition
	if gs.phase == Enums.GamePhase.WON and not results_transitioning:
		results_transitioning = true
		_go_to_results(gs.star_rating)
		return

	# Defeat — wait for click
	if gs.phase == Enums.GamePhase.LOST:
		end_timer += dt
		_update_hud()
		grid_renderer.queue_redraw()
		return

	# Game update
	if not paused:
		GameSystems.game_update(gs, dt * game_speed)

		# Detect new wave
		if gs.current_wave != prev_wave:
			prev_wave = gs.current_wave
			if gs.phase == Enums.GamePhase.PLAYING:
				wave_announce_active = true
				wave_announce_timer = 0
				wave_announce_num = gs.current_wave + 1

		_handle_events()
		gs.events.clear()

	# Wave announcement
	if wave_announce_active:
		wave_announce_timer += dt
		if wave_announce_timer < 2.5:
			_wave_announce_label.text = tr("UI_WAVE_INCOMING") % wave_announce_num
			_wave_announce_label.visible = true
			var alpha := 1.0
			if wave_announce_timer < 0.3:
				alpha = wave_announce_timer / 0.3
			elif wave_announce_timer > 2.0:
				alpha = (2.5 - wave_announce_timer) / 0.5
			_wave_announce_label.modulate.a = alpha
		else:
			wave_announce_active = false
			_wave_announce_label.visible = false

	# Update hover
	_update_hover()
	_update_hud()
	_update_tower_panel()
	_update_pause_menu()

	# Only redraw grid when hover cell changes
	if gs.hover_gx != _prev_hover_gx or gs.hover_gy != _prev_hover_gy:
		_prev_hover_gx = gs.hover_gx
		_prev_hover_gy = gs.hover_gy
		grid_renderer.queue_redraw()


func _setup_camera() -> void:
	camera = GameCamera.new()
	camera.gs = gs
	add_child(camera)


func _update_hover() -> void:
	var screen_pos := get_viewport().get_mouse_position()
	gs.hover_gx = -1
	gs.hover_gy = -1
	gs.hover_valid = false

	# Check screen bounds (panel/HUD are screen-space)
	if screen_pos.x < PANEL_X and screen_pos.y >= HUD_HEIGHT:
		var world_pos: Vector2 = camera.screen_to_world(screen_pos)
		var gc := GameState.world_to_grid(world_pos)
		if GameState.grid_in_bounds(gc.x, gc.y):
			gs.hover_gx = gc.x
			gs.hover_gy = gc.y
			gs.hover_valid = (gs.grid[gc.y * GRID_COLS + gc.x] == 0) \
				and gs.has_tower_selected \
				and gs.gold >= GameData.get_tower_def(gs.selected_tower_type).gold_cost


func _unhandled_input(event: InputEvent) -> void:
	# Defeat — click to continue
	if gs.phase == Enums.GamePhase.LOST:
		if event is InputEventMouseButton and event.pressed \
				and event.button_index == MOUSE_BUTTON_LEFT:
			if not results_transitioning:
				results_transitioning = true
				_go_to_results(0)
		return

	# ESC
	if event.is_action_pressed("pause"):
		if paused:
			paused = false
		elif gs.has_tower_selected or inspected_tower != null:
			gs.has_tower_selected = false
			inspected_tower = null
			inspected_gx = -1
			inspected_gy = -1
			grid_renderer.queue_redraw()
		else:
			paused = true
		return

	# Speed toggle
	if event.is_action_pressed("speed_up"):
		_cycle_speed()
		return

	# Keyboard zoom
	if event.is_action_pressed("camera_zoom_in"):
		camera._zoom_by(GameCamera.ZOOM_STEP * camera._zoom_sensitivity)
		return
	if event.is_action_pressed("camera_zoom_out"):
		camera._zoom_by(-GameCamera.ZOOM_STEP * camera._zoom_sensitivity)
		return

	# Mouse clicks
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_handle_click(event.position)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_handle_right_click(event.position)


# ================================================================
# Click Handlers
# ================================================================
func _handle_click(mpos: Vector2) -> void:
	if paused:
		return

	# Click in game area (mpos is screen coords; check UI bounds first)
	if mpos.x < PANEL_X and mpos.y >= HUD_HEIGHT:
		var world_pos: Vector2 = camera.screen_to_world(mpos)
		var gc := GameState.world_to_grid(world_pos)
		if not GameState.grid_in_bounds(gc.x, gc.y):
			return

		var cell_val := gs.grid[gc.y * GRID_COLS + gc.x]

		# Place tower
		if gs.has_tower_selected and cell_val == 0:
			var tdef: TowerDef = GameData.get_tower_def(gs.selected_tower_type)
			if gs.gold >= tdef.gold_cost:
				_place_tower(gc.x, gc.y, gs.selected_tower_type)
			return

		# Inspect existing tower
		if cell_val == 2:
			_inspect_tower_at(gc.x, gc.y)
			return

		# Deselect
		gs.has_tower_selected = false
		inspected_tower = null
		inspected_gx = -1
		inspected_gy = -1
		grid_renderer.queue_redraw()


func _handle_right_click(mpos: Vector2) -> void:
	if paused:
		return
	if mpos.x >= PANEL_X or mpos.y < HUD_HEIGHT:
		return
	var world_pos: Vector2 = camera.screen_to_world(mpos)
	var gc := GameState.world_to_grid(world_pos)
	if not GameState.grid_in_bounds(gc.x, gc.y):
		return
	if gs.grid[gc.y * GRID_COLS + gc.x] == 2:
		_sell_tower_at(gc.x, gc.y)


# ================================================================
# Tower Actions
# ================================================================
func _place_tower(gx: int, gy: int, type: int) -> void:
	var tdef: TowerDef = GameData.get_tower_def(type)
	gs.gold -= tdef.gold_cost
	gs.grid[gy * GRID_COLS + gx] = 2

	var tower_scene := preload("res://scenes/game/tower_node.tscn")
	var tower: Node2D = tower_scene.instantiate()
	tower.tower_type = type
	tower.tier = 0
	tower.grid_x = gx
	tower.grid_y = gy
	tower.position = GameState.grid_to_world(gx, gy)
	tower_container.add_child(tower)
	grid_renderer.queue_redraw()


func _inspect_tower_at(gx: int, gy: int) -> void:
	gs.has_tower_selected = false
	inspected_tower = null
	for tower in gs.get_towers():
		if tower.grid_x == gx and tower.grid_y == gy:
			inspected_tower = tower
			inspected_gx = gx
			inspected_gy = gy
			grid_renderer.queue_redraw()
			return


func _sell_tower_at(gx: int, gy: int) -> void:
	for tower in gs.get_towers():
		if tower.grid_x == gx and tower.grid_y == gy:
			var tdef: TowerDef = GameData.get_tower_tier_def(tower.tower_type, tower.tier)
			gs.gold += int(tdef.gold_cost * 0.6)
			gs.grid[gy * GRID_COLS + gx] = 0
			if inspected_tower == tower:
				inspected_tower = null
				inspected_gx = -1
				inspected_gy = -1
			tower.queue_free()
			grid_renderer.queue_redraw()
			return


func _upgrade_tower(tower: Node2D, to_tier: int) -> void:
	var cost := GameData.get_upgrade_cost(tower.tower_type, tower.tier, to_tier)
	if gs.gold < cost:
		return
	if not SaveManager.save.is_upgrade_researched(tower.tower_type, to_tier):
		return
	gs.gold -= cost
	tower.tier = to_tier
	tower.on_upgrade()
	grid_renderer.queue_redraw()


func _cycle_speed() -> void:
	speed_index = (speed_index + 1) % SPEED_VALUES.size()
	game_speed = SPEED_VALUES[speed_index]
	_speed_button.text = tr("UI_SPEED") % int(game_speed)


func _go_to_results(star_rating: int) -> void:
	get_tree().set_meta("result_level", level_num)
	get_tree().set_meta("result_stars", star_rating)
	get_tree().set_meta("result_lives", gs.lives)
	get_tree().set_meta("result_lives_max", gs.lives_max)
	get_tree().set_meta("result_kills", gs.enemies_killed)
	get_tree().set_meta("result_gold", gs.gold)
	get_tree().change_scene_to_file("res://scenes/results/results.tscn")


# ================================================================
# Grid Rendering (via draw callback on GridRenderer)
# ================================================================
func _draw_grid() -> void:
	var theme: Dictionary = GameData.get_chapter_theme(level_chapter)
	var floor_color: Color = theme.floor
	var floor_alt: Color = theme.floor_alt
	var path_color: Color = theme.path
	var blocked_color: Color = theme.blocked
	var grid_line: Color = theme.grid_line

	var use_tiles: bool = _tile_textures.has("floor") and _tile_textures.has("path")
	var tex_floor: Texture2D = _tile_textures.get("floor")
	var tex_floor_alt: Texture2D = _tile_textures.get("floor_alt", tex_floor)
	var tex_path: Texture2D = _tile_textures.get("path")
	var tex_blocked: Texture2D = _tile_textures.get("blocked")

	for gy in GRID_ROWS:
		for gx in GRID_COLS:
			var rect := GameState.grid_cell_rect(gx, gy)
			var cell_type := gs.grid[gy * GRID_COLS + gx]

			if use_tiles:
				var tex: Texture2D
				match cell_type:
					1: tex = tex_path
					2: tex = tex_floor
					3: tex = tex_blocked if tex_blocked else null
					_: tex = tex_floor if (gx + gy) % 2 == 0 else tex_floor_alt
				if tex:
					grid_renderer.draw_texture_rect(tex, rect, false)
				else:
					# Fallback for blocked cells without texture
					grid_renderer.draw_rect(rect, blocked_color)
			else:
				var bg: Color
				match cell_type:
					1: bg = path_color
					2: bg = floor_color
					3: bg = blocked_color
					_: bg = floor_color if (gx + gy) % 2 == 0 else floor_alt
				grid_renderer.draw_rect(rect, bg)

			grid_renderer.draw_rect(
				Rect2(rect.position.x, rect.position.y, CELL_SIZE, 1), grid_line)
			grid_renderer.draw_rect(
				Rect2(rect.position.x, rect.position.y, 1, CELL_SIZE), grid_line)

	# Path direction dashes
	var dash_color: Color = theme.path_dash
	for path in gs.paths:
		var wps: Array = path.waypoints
		for i in range(wps.size() - 1):
			var a: Vector2 = wps[i]
			var b: Vector2 = wps[i + 1]
			var seg_len := a.distance_to(b)
			var dashes := int(seg_len / 12.0)
			for d in range(0, dashes, 2):
				var t1 := float(d) / float(dashes)
				var t2 := float(d + 1) / float(dashes)
				grid_renderer.draw_line(a.lerp(b, t1), a.lerp(b, t2), dash_color, 2.0)

	# Hover preview
	if gs.hover_valid:
		var hover_rect := GameState.grid_cell_rect(gs.hover_gx, gs.hover_gy)
		grid_renderer.draw_rect(hover_rect, Color(0, 1, 0, 0.2))
		var tdef: TowerDef = GameData.get_tower_def(gs.selected_tower_type)
		if tdef.range_radius > 0:
			var center := GameState.grid_to_world(gs.hover_gx, gs.hover_gy)
			grid_renderer.draw_arc(center, tdef.range_radius, 0, TAU, 32,
				Color(1, 1, 1, 0.15), 1.0)
	elif gs.hover_gx >= 0 and gs.hover_gy >= 0:
		var hover_rect := GameState.grid_cell_rect(gs.hover_gx, gs.hover_gy)
		grid_renderer.draw_rect(hover_rect, Color(1, 1, 1, 0.05))

	# Inspected tower highlight
	if inspected_tower and is_instance_valid(inspected_tower):
		var ir := GameState.grid_cell_rect(inspected_gx, inspected_gy)
		grid_renderer.draw_rect(ir, Color(1, 1, 0.4, 0.15))
		grid_renderer.draw_rect(ir, Color(1, 1, 0.4, 0.6), false, 2.0)
		var tdef: TowerDef = GameData.get_tower_tier_def(
			inspected_tower.tower_type, inspected_tower.tier)
		if tdef.range_radius > 0:
			grid_renderer.draw_arc(inspected_tower.position, tdef.range_radius,
				0, TAU, 32, Color(1, 1, 1, 0.15), 1.0)

	# Defeat overlay
	if gs.phase == Enums.GamePhase.LOST:
		grid_renderer.draw_rect(
			Rect2(0, HUD_HEIGHT, GAME_AREA_W, GAME_AREA_H), Color(0.3, 0, 0, 0.4))
		var font := ThemeDB.fallback_font
		grid_renderer.draw_string(font,
			Vector2(GAME_AREA_W / 2.0 - 50, 180), tr("UI_DEFEAT"),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 42, Color8(255, 80, 80))
		grid_renderer.draw_string(font,
			Vector2(GAME_AREA_W / 2.0 - 40, 200), tr("UI_CLICK_CONTINUE"),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color8(200, 150, 150))


# ================================================================
# HUD (top bar)
# ================================================================
func _build_hud() -> void:
	_hud_panel = Control.new()
	_hud_panel.size = Vector2(640, HUD_HEIGHT)
	_hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(_hud_panel)

	# Background
	var bg := ColorRect.new()
	bg.color = Color8(20, 22, 30)
	bg.size = Vector2(640, HUD_HEIGHT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.add_child(bg)

	_gold_label = _make_hud_label(Vector2(5, 2), 12, Color8(255, 220, 80))
	_battery_bar = Control.new()
	_battery_bar.position = Vector2(100, 3)
	_battery_bar.size = Vector2(75, 14)
	_battery_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_battery_bar.draw.connect(_draw_battery_bar)
	_hud_panel.add_child(_battery_bar)

	_battery_label = _make_hud_label(Vector2(100, 2), 12, Color8(180, 200, 255))
	_battery_label.size = Vector2(75, 14)
	_battery_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_lives_label = _make_hud_label(Vector2(190, 2), 12, Color8(220, 100, 100))
	_wave_label = _make_hud_label(Vector2(275, 2), 12, Color8(180, 180, 200))

	_speed_button = Button.new()
	_speed_button.text = tr("UI_SPEED") % 1
	_speed_button.custom_minimum_size = Vector2(30, 18)
	_speed_button.position = Vector2(375, 1)
	_speed_button.add_theme_font_size_override("font_size", 12)
	_speed_button.pressed.connect(_cycle_speed)
	_style_hud_button(_speed_button)
	_hud_panel.add_child(_speed_button)

	_pause_button = Button.new()
	_pause_button.text = "II"
	_pause_button.custom_minimum_size = Vector2(24, 18)
	_pause_button.position = Vector2(410, 1)
	_pause_button.add_theme_font_size_override("font_size", 12)
	_pause_button.pressed.connect(func(): paused = !paused)
	_style_hud_button(_pause_button)
	_hud_panel.add_child(_pause_button)

	var level_lbl := _make_hud_label(Vector2(440, 3), 12, Color8(120, 120, 150))
	level_lbl.text = tr("UI_LV") % level_num


func _make_hud_label(pos: Vector2, font_size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.position = pos
	_hud_panel.add_child(lbl)
	return lbl


func _draw_battery_bar() -> void:
	var frac := gs.battery / maxf(gs.battery_max, 1.0)
	frac = clampf(frac, 0.0, 1.0)
	_battery_bar.draw_rect(Rect2(0, 0, 75, 14), Color8(30, 30, 40))
	var bar_c := Color8(100, 200, 255) if frac > 0.3 else Color8(255, 100, 60)
	_battery_bar.draw_rect(Rect2(0, 0, 75 * frac, 14), bar_c)
	_battery_bar.draw_rect(Rect2(0, 0, 75, 14), Color8(60, 80, 120), false, 1.0)


func _update_hud() -> void:
	_gold_label.text = tr("UI_GOLD") % gs.gold
	_battery_label.text = tr("UI_BATTERY") % [int(gs.battery), int(gs.battery_max)]
	_battery_bar.queue_redraw()
	_lives_label.text = tr("UI_LIVES") % [gs.lives, gs.lives_max]
	var wave_text := tr("UI_WAVE") % [
		mini(gs.current_wave + 1, gs.total_waves), gs.total_waves]
	if gs.phase == Enums.GamePhase.PREP:
		wave_text = tr("UI_PREP_TIMER") % maxf(gs.wave_delay_timer, 0)
	elif gs.phase == Enums.GamePhase.WON:
		wave_text = tr("UI_VICTORY")
	elif gs.phase == Enums.GamePhase.LOST:
		wave_text = tr("UI_DEFEATED")
	_wave_label.text = wave_text


func _style_hud_button(btn: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color8(35, 40, 55)
	normal.border_color = Color8(70, 80, 110)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("normal", normal)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color8(50, 60, 80)
	hover.border_color = Color8(100, 120, 160)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(2)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_color_override("font_color", Color8(200, 200, 220))


# ================================================================
# Tower Panel (right side, 240px)
# ================================================================
func _build_tower_panel() -> void:
	_tower_panel_bg = Control.new()
	_tower_panel_bg.position = Vector2(PANEL_X, 0)
	_tower_panel_bg.size = Vector2(PANEL_WIDTH, 360)
	panel_layer.add_child(_tower_panel_bg)

	var bg := ColorRect.new()
	bg.color = Color8(22, 24, 32)
	bg.size = Vector2(PANEL_WIDTH, 360)
	_tower_panel_bg.add_child(bg)

	var title := Label.new()
	title.text = tr("UI_TOWERS")
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color8(160, 160, 180))
	title.position = Vector2(5, 5)
	_tower_panel_bg.add_child(title)

	# Tower buttons
	var by_start := 20.0
	var idx := 0
	for t in Enums.TowerType.COUNT:
		var row := idx / TOWER_BTNS_PER_ROW
		var col := idx % TOWER_BTNS_PER_ROW
		var bx := 10.0 + col * (TOWER_BTN_SIZE + TOWER_BTN_PAD)
		var by := by_start + row * (TOWER_BTN_SIZE + TOWER_BTN_PAD)

		var btn := Button.new()
		var tdef: TowerDef = GameData.get_tower_def(t)
		btn.text = "%d" % tdef.gold_cost
		btn.tooltip_text = "%s (%dg)" % [tdef.tower_name, tdef.gold_cost]
		btn.custom_minimum_size = Vector2(TOWER_BTN_SIZE, TOWER_BTN_SIZE)
		btn.position = Vector2(bx, by)
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(_on_tower_btn_pressed.bind(t))
		_tower_panel_bg.add_child(btn)
		_tower_buttons.append({"button": btn, "type": t})
		idx += 1

	# Info label
	var info_y := by_start + ceili(float(Enums.TowerType.COUNT) / TOWER_BTNS_PER_ROW) \
		* (TOWER_BTN_SIZE + TOWER_BTN_PAD) + 10
	_info_label = RichTextLabel.new()
	_info_label.position = Vector2(3, info_y)
	_info_label.size = Vector2(PANEL_WIDTH - 6, 100)
	_info_label.bbcode_enabled = true
	_info_label.scroll_active = false
	_info_label.add_theme_font_size_override("normal_font_size", 12)
	_info_label.add_theme_color_override("default_color", Color8(180, 180, 200))
	_tower_panel_bg.add_child(_info_label)

	# Upgrade buttons
	for i in 4:
		var ubtn := Button.new()
		ubtn.visible = false
		ubtn.add_theme_font_size_override("font_size", 12)
		ubtn.position = Vector2(5, info_y + 105 + i * 15)
		ubtn.custom_minimum_size = Vector2(PANEL_WIDTH - 10, 13)
		ubtn.pressed.connect(_on_upgrade_btn_pressed.bind(i))
		_style_hud_button(ubtn)
		_tower_panel_bg.add_child(ubtn)
		_upgrade_buttons.append(ubtn)

	# Sell button
	_sell_button = Button.new()
	_sell_button.text = tr("UI_SELL")
	_sell_button.visible = false
	_sell_button.custom_minimum_size = Vector2(PANEL_WIDTH - 10, 14)
	_sell_button.position = Vector2(5, 340)
	_sell_button.add_theme_font_size_override("font_size", 12)
	var sell_n := StyleBoxFlat.new()
	sell_n.bg_color = Color8(100, 40, 40)
	sell_n.border_color = Color8(160, 60, 60)
	sell_n.set_border_width_all(1)
	sell_n.set_corner_radius_all(2)
	_sell_button.add_theme_stylebox_override("normal", sell_n)
	var sell_h := StyleBoxFlat.new()
	sell_h.bg_color = Color8(140, 50, 50)
	sell_h.border_color = Color8(180, 80, 80)
	sell_h.set_border_width_all(1)
	sell_h.set_corner_radius_all(2)
	_sell_button.add_theme_stylebox_override("hover", sell_h)
	_sell_button.add_theme_stylebox_override("pressed", sell_h)
	_sell_button.add_theme_color_override("font_color", Color8(220, 150, 150))
	_sell_button.pressed.connect(_on_sell_pressed)
	_tower_panel_bg.add_child(_sell_button)


func _update_tower_panel() -> void:
	# Update tower button styles
	for entry in _tower_buttons:
		var btn: Button = entry.button
		var t: int = entry.type
		var tdef: TowerDef = GameData.get_tower_def(t)
		var available := SaveManager.save.is_tower_available(t)
		var affordable := gs.gold >= tdef.gold_cost
		var is_selected := gs.has_tower_selected and gs.selected_tower_type == t

		btn.disabled = not available or not affordable
		btn.text = "%d" % tdef.gold_cost

		var style := StyleBoxFlat.new()
		if is_selected:
			style.bg_color = Color(tdef.color, 0.6)
			style.border_color = Color.WHITE
		elif not available:
			style.bg_color = Color8(20, 20, 25)
			style.border_color = Color8(35, 35, 40)
		elif not affordable:
			style.bg_color = Color(tdef.color, 0.15)
			style.border_color = Color8(60, 60, 70)
		else:
			style.bg_color = Color(tdef.color, 0.3)
			style.border_color = Color(tdef.color, 0.7)
		style.set_border_width_all(1)
		style.set_corner_radius_all(2)
		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_stylebox_override("hover", style)
		btn.add_theme_stylebox_override("pressed", style)
		btn.add_theme_stylebox_override("disabled", style)

		var fc := Color8(220, 220, 240) if (available and affordable) else Color8(80, 80, 90)
		btn.add_theme_color_override("font_color", fc)
		btn.add_theme_color_override("font_disabled_color", Color8(80, 80, 90))

	# Info panel content
	if inspected_tower and is_instance_valid(inspected_tower):
		_show_tower_info(inspected_tower)
		_sell_button.visible = true
		var tdef: TowerDef = GameData.get_tower_tier_def(
			inspected_tower.tower_type, inspected_tower.tier)
		_sell_button.text = tr("UI_SELL_GOLD") % int(tdef.gold_cost * 0.6)
	elif gs.has_tower_selected:
		_show_tower_preview(gs.selected_tower_type)
		_sell_button.visible = false
		for btn in _upgrade_buttons:
			btn.visible = false
	else:
		_info_label.text = ""
		_sell_button.visible = false
		for btn in _upgrade_buttons:
			btn.visible = false


func _show_tower_preview(type: int) -> void:
	var tdef: TowerDef = GameData.get_tower_def(type)
	var text := "[b]%s[/b]\n" % tdef.tower_name
	text += tr("UI_COST_GOLD") % tdef.gold_cost + "\n"
	if tdef.damage > 0:
		text += tr("UI_DAMAGE_INFO") % [
			tdef.damage, DMG_COLORS[tdef.dmg_cat].to_html(false), tr(DMG_KEYS[tdef.dmg_cat])] + "\n"
	if tdef.range_radius > 0:
		text += tr("UI_RANGE_INFO") % tdef.range_radius + "\n"
	if tdef.fire_rate > 0:
		text += tr("UI_RATE_INFO") % tdef.fire_rate + "\n"
	if tdef.battery_drain > 0:
		text += tr("UI_BATTERY_DRAIN") % tdef.battery_drain + "\n"
	elif tdef.battery_drain < 0:
		text += tr("UI_BATTERY_GEN") % (-tdef.battery_drain) + "\n"
	_info_label.text = text
	for btn in _upgrade_buttons:
		btn.visible = false


func _show_tower_info(tower: Node2D) -> void:
	var tdef: TowerDef = GameData.get_tower_tier_def(tower.tower_type, tower.tier)
	var text := "[b]%s[/b]" % tdef.tower_name
	if not tower.active:
		text += " [color=#ff3333]%s[/color]" % tr("UI_INACTIVE")
	text += "\n"
	if tdef.damage > 0:
		text += tr("UI_DMG_SHORT") % [
			tdef.damage, DMG_COLORS[tdef.dmg_cat].to_html(false), tr(DMG_KEYS[tdef.dmg_cat])] + "\n"
	if tdef.range_radius > 0:
		text += tr("UI_RANGE_INFO") % tdef.range_radius + "\n"
	if tdef.fire_rate > 0:
		text += tr("UI_RATE_INFO") % tdef.fire_rate + "\n"
	if tdef.battery_drain > 0:
		text += tr("UI_DRAIN_SHORT") % tdef.battery_drain + "\n"
	elif tdef.battery_drain < 0:
		text += tr("UI_GEN_SHORT") % (-tdef.battery_drain) + "\n"
	_info_label.text = text

	_update_upgrade_buttons(tower)


func _update_upgrade_buttons(tower: Node2D) -> void:
	var btn_idx := 0

	# Tier 2
	if tower.tier == Enums.UPGRADE_BASE:
		var t2_def: TowerDef = GameData.get_tower_tier_def(
			tower.tower_type, Enums.UPGRADE_TIER2)
		if t2_def.tower_name != "":
			var cost := GameData.get_upgrade_cost(
				tower.tower_type, tower.tier, Enums.UPGRADE_TIER2)
			var researched := SaveManager.save.is_upgrade_researched(
				tower.tower_type, Enums.UPGRADE_TIER2)
			var btn := _upgrade_buttons[btn_idx]
			btn.visible = true
			if not researched:
				btn.text = tr("UI_NAME_LOCKED") % t2_def.tower_name
				btn.disabled = true
			else:
				btn.text = "%s (%dg)" % [t2_def.tower_name, cost]
				btn.disabled = gs.gold < cost
			btn.set_meta("tier", Enums.UPGRADE_TIER2)
			btn_idx += 1

	# Path upgrades
	if tower.tier == Enums.UPGRADE_TIER2:
		var num_paths := GameData.get_num_paths(tower.tower_type)
		for p in num_paths:
			var path_tier := Enums.UPGRADE_PATH_A + p
			var pdef: TowerDef = GameData.get_tower_tier_def(tower.tower_type, path_tier)
			if pdef.tower_name == "":
				continue
			var cost := GameData.get_upgrade_cost(
				tower.tower_type, tower.tier, path_tier)
			var researched := SaveManager.save.is_upgrade_researched(
				tower.tower_type, path_tier)
			if btn_idx < _upgrade_buttons.size():
				var btn := _upgrade_buttons[btn_idx]
				btn.visible = true
				if not researched:
					btn.text = tr("UI_NAME_LOCKED") % pdef.tower_name
					btn.disabled = true
				else:
					btn.text = "%s (%dg)" % [pdef.tower_name, cost]
					btn.disabled = gs.gold < cost
				btn.set_meta("tier", path_tier)
				btn_idx += 1

	for i in range(btn_idx, _upgrade_buttons.size()):
		_upgrade_buttons[i].visible = false


func _on_tower_btn_pressed(type: int) -> void:
	if gs.has_tower_selected and gs.selected_tower_type == type:
		gs.has_tower_selected = false
	else:
		gs.has_tower_selected = true
		gs.selected_tower_type = type
	inspected_tower = null
	inspected_gx = -1
	inspected_gy = -1
	grid_renderer.queue_redraw()


func _on_upgrade_btn_pressed(index: int) -> void:
	if not inspected_tower or not is_instance_valid(inspected_tower):
		return
	var to_tier: int = _upgrade_buttons[index].get_meta("tier", -1)
	if to_tier >= 0:
		_upgrade_tower(inspected_tower, to_tier)


func _on_sell_pressed() -> void:
	if inspected_tower and is_instance_valid(inspected_tower):
		_sell_tower_at(inspected_gx, inspected_gy)


# ================================================================
# Pause Menu
# ================================================================
func _build_pause_menu() -> void:
	_pause_bg = ColorRect.new()
	_pause_bg.color = Color(0, 0, 0, 0.6)
	_pause_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_bg.visible = false
	_pause_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_layer.add_child(_pause_bg)

	var vbox := VBoxContainer.new()
	vbox.position = Vector2(245, 125)
	vbox.size = Vector2(150, 125)
	vbox.add_theme_constant_override("separation", 6)
	_pause_bg.add_child(vbox)

	var title := Label.new()
	title.text = tr("UI_PAUSED")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color8(200, 200, 220))
	vbox.add_child(title)

	_add_pause_btn(vbox, tr("UI_RESUME"), func(): paused = false)
	_add_pause_btn(vbox, tr("UI_RESTART_LEVEL"), func():
		get_tree().set_meta("selected_level", level_num)
		get_tree().change_scene_to_file("res://scenes/game/game.tscn")
	)
	_add_pause_btn(vbox, tr("UI_MAIN_MENU"), func():
		get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")
	)


func _add_pause_btn(parent: Control, text: String, callback: Callable) -> void:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(150, 20)
	btn.add_theme_font_size_override("font_size", 18)
	_style_hud_button(btn)
	btn.pressed.connect(callback)
	parent.add_child(btn)


func _update_pause_menu() -> void:
	_pause_bg.visible = paused


# ================================================================
# Wave Announcement
# ================================================================
func _build_wave_announce() -> void:
	_wave_announce_label = Label.new()
	_wave_announce_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wave_announce_label.add_theme_font_size_override("font_size", 30)
	_wave_announce_label.add_theme_color_override("font_color", Color8(255, 200, 100))
	_wave_announce_label.position = Vector2(0, 150)
	_wave_announce_label.size = Vector2(GAME_AREA_W, 20)
	_wave_announce_label.visible = false
	hud_layer.add_child(_wave_announce_label)


# ================================================================
# Game Events — particles & visual effects
# ================================================================
func _handle_events() -> void:
	for ev in gs.events:
		var etype: int = ev.type
		match etype:
			Enums.GameEventType.ENEMY_DEATH:
				_spawn_death_particles(ev.pos, ev.color)
			Enums.GameEventType.ENEMY_BREACH:
				_spawn_breach_particles(ev.pos)
			Enums.GameEventType.TOWER_FIRED:
				_spawn_shot_line(ev.pos, ev.pos2, ev.color)
				_trigger_tower_attack_anim(ev.pos)


func _spawn_death_particles(pos: Vector2, color: Color) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.one_shot = true
	p.amount = 8
	p.lifetime = 0.4
	p.speed_scale = 1.5
	p.explosiveness = 1.0
	p.direction = Vector2.ZERO
	p.spread = 180.0
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 80.0
	p.gravity = Vector2(0, 60)
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.0
	p.color = color
	p.finished.connect(p.queue_free)
	add_child(p)


func _spawn_breach_particles(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.one_shot = true
	p.amount = 12
	p.lifetime = 0.5
	p.speed_scale = 1.5
	p.explosiveness = 1.0
	p.direction = Vector2.ZERO
	p.spread = 180.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 100.0
	p.gravity = Vector2.ZERO
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.color = Color8(255, 80, 80)
	p.finished.connect(p.queue_free)
	add_child(p)


func _trigger_tower_attack_anim(tower_pos: Vector2) -> void:
	for tower in gs.get_towers():
		if tower.position.distance_to(tower_pos) < 1.0:
			tower.play_attack_animation()
			return


func _spawn_shot_line(from: Vector2, to: Vector2, color: Color) -> void:
	var line := Line2D.new()
	line.add_point(from)
	line.add_point(to)
	line.width = 1.5
	line.default_color = Color(color, 0.7)
	add_child(line)
	# Fade and remove
	var tw := create_tween()
	tw.tween_property(line, "modulate:a", 0.0, 0.15)
	tw.tween_callback(line.queue_free)
