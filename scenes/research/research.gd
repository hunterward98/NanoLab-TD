extends Control

## Research scene — purchase tower unlocks, upgrades, and global bonuses.

const BG_COLOR := Color8(18, 20, 28)
const NODE_H := 60.0
const NODE_W := 500.0
const NODE_X := 40.0
const NODE_GAP := 8.0
const START_Y := 100.0
const TAB_W := 160.0

var selected_category: int = 0
var scroll_offset: float = 0.0

var _rp_label: Label
var _category_tabs: Array[Button] = []
var _node_list: Control  # custom draw
var _back_button: Button
var _scroll_hint: Label

# Category filter mapping
const CATEGORY_FILTERS := [
	[Enums.ResearchCategory.TOWER_UNLOCK],
	[Enums.ResearchCategory.TOWER_TIER2, Enums.ResearchCategory.TOWER_PATH],
	[Enums.ResearchCategory.GLOBAL_BATTERY, Enums.ResearchCategory.GLOBAL_GOLD,
	 Enums.ResearchCategory.GLOBAL_RANGE, Enums.ResearchCategory.GLOBAL_REWARD],
]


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
	title.text = tr("UI_RD_LABORATORY")
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color8(200, 200, 220))
	title.position = Vector2(20, 10)
	add_child(title)

	# RP display
	_rp_label = Label.new()
	_rp_label.add_theme_font_size_override("font_size", 24)
	_rp_label.add_theme_color_override("font_color", Color8(100, 200, 255))
	_rp_label.position = Vector2(1080, 10)
	_rp_label.size = Vector2(200, 30)
	add_child(_rp_label)

	# Category tabs
	var cat_names := [tr("UI_TOWER_UNLOCKS"), tr("UI_TOWER_UPGRADES"), tr("UI_GLOBAL_BONUSES")]
	for c in cat_names.size():
		var tab := Button.new()
		tab.text = cat_names[c]
		tab.custom_minimum_size = Vector2(TAB_W, 30)
		tab.position = Vector2(20 + c * (TAB_W + 10), 50)
		tab.add_theme_font_size_override("font_size", 14)
		tab.pressed.connect(_on_category_selected.bind(c))
		add_child(tab)
		_category_tabs.append(tab)

	# Scrollable node list (custom draw)
	_node_list = Control.new()
	_node_list.position = Vector2(0, 0)
	_node_list.size = Vector2(1280, 720)
	_node_list.clip_contents = true
	_node_list.mouse_filter = Control.MOUSE_FILTER_STOP
	_node_list.gui_input.connect(_on_node_input)
	_node_list.draw.connect(_draw_nodes)
	add_child(_node_list)

	# Scroll hint
	_scroll_hint = Label.new()
	_scroll_hint.text = tr("UI_SCROLL_HINT")
	_scroll_hint.add_theme_font_size_override("font_size", 14)
	_scroll_hint.add_theme_color_override("font_color", Color8(80, 80, 100))
	_scroll_hint.position = Vector2(1080, 676)
	add_child(_scroll_hint)

	# Back button
	_back_button = Button.new()
	_back_button.text = tr("UI_BACK")
	_back_button.custom_minimum_size = Vector2(100, 35)
	_back_button.position = Vector2(20, 670)
	_back_button.add_theme_font_size_override("font_size", 16)
	_style_back_button(_back_button)
	_back_button.pressed.connect(_on_back_pressed)
	add_child(_back_button)


func _refresh() -> void:
	_rp_label.text = tr("UI_RP") % SaveManager.save.rp_available
	_update_tab_styles()
	_node_list.queue_redraw()


func _get_visible_nodes() -> Array:
	var result: Array = []
	var filters: Array = CATEGORY_FILTERS[selected_category]
	for i in GameData.research_nodes.size():
		var node: ResearchNodeDef = GameData.research_nodes[i]
		if node.category in filters:
			result.append({"index": i, "node": node})
	return result


func _is_purchased(index: int) -> bool:
	var node: ResearchNodeDef = GameData.research_nodes[index]
	match node.category:
		Enums.ResearchCategory.TOWER_UNLOCK:
			return SaveManager.save.tower_unlocked[node.tower]
		Enums.ResearchCategory.TOWER_TIER2:
			return SaveManager.save.tower_tier2[node.tower]
		Enums.ResearchCategory.TOWER_PATH:
			return SaveManager.save.tower_path[node.tower][node.path_index]
		Enums.ResearchCategory.GLOBAL_BATTERY:
			# Count how many battery upgrades before this index
			var count := _count_category_before(index, Enums.ResearchCategory.GLOBAL_BATTERY)
			return count < SaveManager.save.battery_upgrades
		Enums.ResearchCategory.GLOBAL_GOLD:
			var count := _count_category_before(index, Enums.ResearchCategory.GLOBAL_GOLD)
			return count < SaveManager.save.gold_upgrades
		Enums.ResearchCategory.GLOBAL_RANGE:
			var count := _count_category_before(index, Enums.ResearchCategory.GLOBAL_RANGE)
			return count < SaveManager.save.range_upgrades
		Enums.ResearchCategory.GLOBAL_REWARD:
			var count := _count_category_before(index, Enums.ResearchCategory.GLOBAL_REWARD)
			return count < SaveManager.save.reward_upgrades
	return false


func _count_category_before(index: int, category: int) -> int:
	var count := 0
	for i in range(index):
		if i < GameData.research_nodes.size():
			if GameData.research_nodes[i].category == category:
				count += 1
	return count


func _can_purchase(index: int) -> bool:
	if _is_purchased(index):
		return false
	var node: ResearchNodeDef = GameData.research_nodes[index]
	if SaveManager.save.rp_available < node.cost_rp:
		return false
	if node.prerequisite >= 0 and not _is_purchased(node.prerequisite):
		return false
	return true


func _purchase(index: int) -> void:
	if not _can_purchase(index):
		return
	var node: ResearchNodeDef = GameData.research_nodes[index]
	SaveManager.save.rp_available -= node.cost_rp

	match node.category:
		Enums.ResearchCategory.TOWER_UNLOCK:
			SaveManager.save.tower_unlocked[node.tower] = true
		Enums.ResearchCategory.TOWER_TIER2:
			SaveManager.save.tower_tier2[node.tower] = true
		Enums.ResearchCategory.TOWER_PATH:
			SaveManager.save.tower_path[node.tower][node.path_index] = true
		Enums.ResearchCategory.GLOBAL_BATTERY:
			SaveManager.save.battery_upgrades += 1
		Enums.ResearchCategory.GLOBAL_GOLD:
			SaveManager.save.gold_upgrades += 1
		Enums.ResearchCategory.GLOBAL_RANGE:
			SaveManager.save.range_upgrades += 1
		Enums.ResearchCategory.GLOBAL_REWARD:
			SaveManager.save.reward_upgrades += 1

	SaveManager.save_dirty = true
	SaveManager.save_game()
	_refresh()


func _draw_nodes() -> void:
	var visible_nodes := _get_visible_nodes()
	var font := ThemeDB.fallback_font

	for d in visible_nodes.size():
		var entry: Dictionary = visible_nodes[d]
		var idx: int = entry.index
		var node: ResearchNodeDef = entry.node
		var ny := START_Y + d * (NODE_H + NODE_GAP) - scroll_offset

		# Clip
		if ny > 720 or ny + NODE_H < 50:
			continue

		var purchased := _is_purchased(idx)
		var can_buy := _can_purchase(idx)

		# Background
		var bg: Color
		if purchased:
			bg = Color8(30, 50, 30)
		elif can_buy:
			bg = Color8(35, 38, 48)
		else:
			bg = Color8(25, 25, 30)
		_node_list.draw_rect(Rect2(NODE_X, ny, NODE_W, NODE_H), bg)

		# Border
		var border: Color
		if purchased:
			border = Color8(60, 120, 60)
		elif can_buy:
			border = Color8(70, 80, 100)
		else:
			border = Color8(40, 40, 50)
		_node_list.draw_rect(Rect2(NODE_X, ny, NODE_W, NODE_H), border, false, 1.0)

		# Name
		var name_c: Color
		if purchased:
			name_c = Color8(100, 200, 100)
		elif can_buy:
			name_c = Color8(200, 200, 220)
		else:
			name_c = Color8(80, 80, 90)
		_node_list.draw_string(font, Vector2(NODE_X + 10, ny + 22),
			node.node_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, name_c)

		# Description
		var desc_c: Color
		if purchased:
			desc_c = Color8(80, 150, 80)
		elif can_buy:
			desc_c = Color8(150, 150, 170)
		else:
			desc_c = Color8(60, 60, 70)
		_node_list.draw_string(font, Vector2(NODE_X + 10, ny + 44),
			node.description, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, desc_c)

		# Cost or status
		if purchased:
			_node_list.draw_string(font, Vector2(NODE_X + NODE_W - 110, ny + 22),
				tr("UI_PURCHASED"), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color8(80, 180, 80))
		else:
			var cost_c := Color8(100, 200, 255) if can_buy else Color8(100, 60, 60)
			_node_list.draw_string(font, Vector2(NODE_X + NODE_W - 70, ny + 22),
				tr("UI_COST_RP") % node.cost_rp, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, cost_c)

			# Prerequisite hint
			if not can_buy and node.prerequisite >= 0 and not _is_purchased(node.prerequisite):
				var prereq_name: String = GameData.research_nodes[node.prerequisite].node_name
				_node_list.draw_string(font, Vector2(NODE_X + NODE_W - 200, ny + 44),
					tr("UI_REQUIRES") % prereq_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
					Color8(140, 100, 100))

	_scroll_hint.visible = visible_nodes.size() > 8


func _on_node_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var mpos: Vector2 = event.position
			var visible_nodes := _get_visible_nodes()
			for d in visible_nodes.size():
				var ny := START_Y + d * (NODE_H + NODE_GAP) - scroll_offset
				if Rect2(NODE_X, ny, NODE_W, NODE_H).has_point(mpos):
					_purchase(visible_nodes[d].index)
					return
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			scroll_offset = maxf(scroll_offset - 40, 0)
			_node_list.queue_redraw()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			scroll_offset += 40
			_node_list.queue_redraw()


func _update_tab_styles() -> void:
	for i in _category_tabs.size():
		var tab := _category_tabs[i]
		var is_sel := (i == selected_category)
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


func _on_category_selected(cat: int) -> void:
	selected_category = cat
	scroll_offset = 0
	_refresh()


func _on_back_pressed() -> void:
	if SaveManager.save_dirty:
		SaveManager.save_game()
	get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_back_pressed()
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_UP:
			scroll_offset = maxf(scroll_offset - 40, 0)
			_node_list.queue_redraw()
		elif event.keycode == KEY_DOWN:
			scroll_offset += 40
			_node_list.queue_redraw()
