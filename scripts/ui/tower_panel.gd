extends Control

## Right-side tower panel — tower selection, info, upgrade/sell
## NOTE: Unused legacy script. Tower panel is built inline by game.gd.

var gs: GameState
var font: Font

var selected_tower_for_placement: int = -1  # TowerType or -1
var inspected_tower: Node2D = null  # Currently clicked tower

# Stored button rects (computed during draw)
var tower_button_rects: Array = []  # [{rect: Rect2, type: int}]
var upgrade_rects: Array = []  # [{rect: Rect2, tier: int}]
var sell_rect := Rect2()

signal tower_selected(type: int)
signal tower_deselected
signal upgrade_requested(gx: int, gy: int, tier: int)
signal sell_requested(gx: int, gy: int)

func setup(game_state: GameState) -> void:
	gs = game_state

func inspect_tower(tower: Node2D) -> void:
	inspected_tower = tower
	selected_tower_for_placement = -1

func clear_inspection() -> void:
	inspected_tower = null

func _draw() -> void:
	if not gs or not font:
		return

	var panel_x := GameState.GRID_COLS * GameState.CELL_SIZE  # 1040
	var panel_w := float(GameState.PANEL_WIDTH)  # 240
	var hud_h := float(GameState.HUD_HEIGHT)

	# Panel background
	draw_rect(Rect2(panel_x, 0, panel_w, 720), Color(0.06, 0.07, 0.11))
	draw_line(Vector2(panel_x, 0), Vector2(panel_x, 720), Color(0.2, 0.24, 0.35), 1.0)

	if inspected_tower:
		_draw_tower_info(panel_x, panel_w, hud_h)
	else:
		_draw_tower_buttons(panel_x, panel_w, hud_h)

func _draw_tower_buttons(panel_x: float, panel_w: float, hud_h: float) -> void:
	tower_button_rects.clear()
	var y := hud_h + 10.0

	draw_string(font, Vector2(panel_x + 10, y + 14), tr("UI_BUILD_TOWER"),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.7, 0.75, 0.9))
	y += 30

	# 2 columns of tower buttons
	var btn_w := 105.0
	var btn_h := 50.0
	var gap := 10.0

	for i in range(Enums.TowerType.COUNT):
		var col := i % 2
		var row := i / 2
		var bx := panel_x + 10 + col * (btn_w + gap)
		var by := y + row * (btn_h + gap)
		var rect := Rect2(bx, by, btn_w, btn_h)

		var tdef: TowerDef = GameData.get_tower_def(i)
		var available := SaveManager.save.is_tower_available(i)
		var can_afford := gs.gold >= tdef.gold_cost

		var bg_color := Color(0.12, 0.14, 0.22)
		if not available:
			bg_color = Color(0.08, 0.08, 0.10)
		elif not can_afford:
			bg_color = Color(0.12, 0.10, 0.10)
		elif selected_tower_for_placement == i:
			bg_color = Color(0.15, 0.20, 0.35)

		draw_rect(rect, bg_color)
		draw_rect(rect, Color(0.25, 0.3, 0.45) if available else Color(0.15, 0.15, 0.2), false, 1.0)

		# Tower color swatch
		draw_rect(Rect2(bx + 4, by + 4, 12, 12), tdef.color if available else Color(0.3, 0.3, 0.3))

		# Name + cost
		var name_color := Color(0.8, 0.85, 1.0) if available else Color(0.4, 0.4, 0.45)
		draw_string(font, Vector2(bx + 20, by + 14), tdef.tower_name,
			HORIZONTAL_ALIGNMENT_LEFT, int(btn_w - 24), 10, name_color)

		var cost_color := Color(1.0, 0.86, 0.2) if can_afford else Color(0.6, 0.3, 0.2)
		if not available:
			cost_color = Color(0.4, 0.4, 0.45)
			draw_string(font, Vector2(bx + 4, by + 38), tr("UI_LOCKED"),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cost_color)
		else:
			draw_string(font, Vector2(bx + 4, by + 38), tr("UI_GOLD_COST") % tdef.gold_cost,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cost_color)

		tower_button_rects.append({"rect": rect, "type": i})

func _draw_tower_info(panel_x: float, panel_w: float, hud_h: float) -> void:
	upgrade_rects.clear()
	var tower := inspected_tower
	if not is_instance_valid(tower):
		inspected_tower = null
		return

	var tdef: TowerDef = GameData.get_tower_tier_def(tower.tower_type, tower.tier)
	var y := hud_h + 10.0

	# Tower name
	draw_string(font, Vector2(panel_x + 10, y + 14), tdef.tower_name,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, tdef.color)
	y += 30

	# Stats
	var stats := [
		tr("UI_STAT_DAMAGE") % tdef.damage,
		tr("UI_STAT_RANGE") % tdef.range_radius,
		tr("UI_STAT_RATE") % tdef.fire_rate if tdef.fire_rate > 0 else tr("UI_CONTINUOUS"),
		tr("UI_STAT_BATTERY") % tdef.battery_drain if tdef.battery_drain != 0 else "",
	]
	for stat in stats:
		if stat.is_empty():
			continue
		draw_string(font, Vector2(panel_x + 10, y + 12), stat,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.7, 0.75, 0.85))
		y += 18

	y += 10

	# Upgrade options
	if tower.tier < Enums.UPGRADE_PATH_A:
		var target_tier := Enums.UPGRADE_TIER2 if tower.tier == Enums.UPGRADE_BASE else Enums.UPGRADE_PATH_A
		if tower.tier == Enums.UPGRADE_TIER2:
			# Show path options
			var num_paths := GameData.get_num_paths(tower.tower_type)
			for p in num_paths:
				var ptier := Enums.UPGRADE_PATH_A + p
				var pdef: TowerDef = GameData.get_tower_tier_def(tower.tower_type, ptier)
				var researched := SaveManager.save.is_upgrade_researched(tower.tower_type, ptier)
				var can_afford := gs.gold >= pdef.gold_cost
				var rect := Rect2(panel_x + 10, y, panel_w - 20, 40)

				var bg := Color(0.12, 0.16, 0.25) if researched and can_afford else Color(0.10, 0.10, 0.12)
				draw_rect(rect, bg)
				draw_rect(rect, Color(0.3, 0.35, 0.5), false, 1.0)

				var label := pdef.tower_name if researched else tr("UI_LOCKED")
				draw_string(font, Vector2(panel_x + 16, y + 16), label,
					HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.8, 0.85, 1.0) if researched else Color(0.4, 0.4, 0.45))
				if researched:
					draw_string(font, Vector2(panel_x + 16, y + 32), tr("UI_GOLD_COST") % pdef.gold_cost,
						HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.86, 0.2) if can_afford else Color(0.6, 0.3, 0.2))

				if researched:
					upgrade_rects.append({"rect": rect, "tier": ptier})
				y += 48
		else:
			var udef: TowerDef = GameData.get_tower_tier_def(tower.tower_type, target_tier)
			var researched := SaveManager.save.is_upgrade_researched(tower.tower_type, target_tier)
			var can_afford := gs.gold >= udef.gold_cost
			var rect := Rect2(panel_x + 10, y, panel_w - 20, 40)
			var bg := Color(0.12, 0.16, 0.25) if researched and can_afford else Color(0.10, 0.10, 0.12)
			draw_rect(rect, bg)
			draw_rect(rect, Color(0.3, 0.35, 0.5), false, 1.0)
			var label := tr("UI_UPGRADE") % udef.tower_name if researched else tr("UI_RESEARCH_NEEDED")
			draw_string(font, Vector2(panel_x + 16, y + 16), label,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.8, 0.85, 1.0) if researched else Color(0.4, 0.4, 0.45))
			if researched:
				draw_string(font, Vector2(panel_x + 16, y + 32), tr("UI_GOLD_COST") % udef.gold_cost,
					HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.86, 0.2) if can_afford else Color(0.6, 0.3, 0.2))
				upgrade_rects.append({"rect": rect, "tier": target_tier})
			y += 48

	# Sell button
	y += 20
	sell_rect = Rect2(panel_x + 10, y, panel_w - 20, 32)
	draw_rect(sell_rect, Color(0.2, 0.10, 0.10))
	draw_rect(sell_rect, Color(0.5, 0.25, 0.25), false, 1.0)
	var base_cost: int = GameData.get_tower_def(tower.tower_type).gold_cost
	var total := base_cost
	if tower.tier >= Enums.UPGRADE_TIER2:
		total += GameData.get_tower_tier_def(tower.tower_type, Enums.UPGRADE_TIER2).gold_cost
	if tower.tier >= Enums.UPGRADE_PATH_A:
		total += GameData.get_tower_tier_def(tower.tower_type, tower.tier).gold_cost
	draw_string(font, Vector2(panel_x + 16, y + 22), tr("UI_SELL_REFUND") % (total / 2),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.5, 0.5))

func _process(_dt: float) -> void:
	queue_redraw()

func handle_click(pos: Vector2) -> bool:
	# Tower buttons
	for btn in tower_button_rects:
		if btn.rect.has_point(pos):
			var type: int = btn.type
			if SaveManager.save.is_tower_available(type):
				if selected_tower_for_placement == type:
					selected_tower_for_placement = -1
					tower_deselected.emit()
				else:
					selected_tower_for_placement = type
					inspected_tower = null
					tower_selected.emit(type)
			return true

	# Upgrade buttons
	for btn in upgrade_rects:
		if btn.rect.has_point(pos):
			if inspected_tower and is_instance_valid(inspected_tower):
				upgrade_requested.emit(inspected_tower.grid_x, inspected_tower.grid_y, btn.tier)
			return true

	# Sell button
	if sell_rect.has_point(pos) and inspected_tower and is_instance_valid(inspected_tower):
		sell_requested.emit(inspected_tower.grid_x, inspected_tower.grid_y)
		inspected_tower = null
		return true

	return false
