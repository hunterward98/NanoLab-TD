extends Control

## Achievement screen — displays all achievements in a scrollable grid.
## Accessible from the main menu.

const _AchievementDef := preload("res://scripts/data/achievement_def.gd")

const BG_COLOR := Color8(15, 18, 25)
const BADGE_SIZE := Vector2(200, 90)
const BADGE_SPACING := 10
const COLUMNS := 5
const CATEGORY_NAMES := [
	"UI_ACH_PROGRESSION", "UI_ACH_RESEARCH", "UI_ACH_GAMEPLAY",
	"UI_ACH_COLLECTION", "UI_ACH_BONUS", "UI_ACH_INCREMENTAL",
]
const CATEGORY_COLORS := [
	Color8(50, 100, 60),   # Progression
	Color8(50, 70, 120),   # Research
	Color8(120, 80, 50),   # Gameplay
	Color8(70, 60, 100),   # Collection
	Color8(100, 80, 40),   # Bonus
	Color8(60, 80, 80),    # Incremental
]

var _current_filter: int = -1  # -1 = all
var _scroll_offset: float = 0.0
var _max_scroll: float = 0.0
var _back_btn: Button
var _filter_buttons: Array[Button] = []
var _content: Control
var _badges: Array[Control] = []


func _ready() -> void:
	_build_ui()
	_rebuild_badges()


func _build_ui() -> void:
	# Background
	var bg := ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)

	# Title
	var title := Label.new()
	title.text = tr("UI_ACHIEVEMENTS")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color8(200, 220, 255))
	title.position = Vector2(0, 10)
	title.size = Vector2(1280, 36)
	add_child(title)

	# Stats
	var stats := Label.new()
	var unlocked: int = AchievementManager.get_unlocked_count()
	var total: int = AchievementManager.get_count()
	stats.text = tr("UI_ACH_PROGRESS") % [unlocked, total]
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_font_size_override("font_size", 14)
	stats.add_theme_color_override("font_color", Color8(100, 200, 255))
	stats.position = Vector2(0, 42)
	stats.size = Vector2(1280, 20)
	stats.name = "StatsLabel"
	add_child(stats)

	# Filter bar
	_build_filter_bar()

	# Back button
	_back_btn = Button.new()
	_back_btn.text = tr("UI_BACK")
	_back_btn.position = Vector2(20, 10)
	_back_btn.custom_minimum_size = Vector2(80, 30)
	_back_btn.add_theme_font_size_override("font_size", 14)
	_back_btn.pressed.connect(_on_back)
	add_child(_back_btn)

	# Content area (clipped)
	var clip := Control.new()
	clip.clip_contents = true
	clip.position = Vector2(30, 110)
	clip.size = Vector2(1220, 590)
	add_child(clip)

	_content = Control.new()
	_content.position = Vector2.ZERO
	_content.size = Vector2(1220, 590)
	clip.add_child(_content)


func _build_filter_bar() -> void:
	var bar := HBoxContainer.new()
	bar.position = Vector2(200, 68)
	bar.size = Vector2(880, 32)
	bar.add_theme_constant_override("separation", 6)
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(bar)

	# All filter
	var all_btn := _make_filter_button(tr("UI_FILTER_ALL"), -1)
	bar.add_child(all_btn)
	_filter_buttons.append(all_btn)

	for i in CATEGORY_NAMES.size():
		var btn := _make_filter_button(tr(CATEGORY_NAMES[i]), i)
		bar.add_child(btn)
		_filter_buttons.append(btn)


func _make_filter_button(text: String, filter_val: int) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(100, 28)
	btn.add_theme_font_size_override("font_size", 12)
	btn.pressed.connect(_on_filter.bind(filter_val))
	return btn


func _on_filter(cat: int) -> void:
	_current_filter = cat
	_scroll_offset = 0.0
	_rebuild_badges()


func _rebuild_badges() -> void:
	for b in _badges:
		b.queue_free()
	_badges.clear()

	var col: int = 0
	var row: int = 0
	for i in AchievementManager.get_count():
		var d: Resource = AchievementManager.get_def_by_index(i)
		if _current_filter >= 0 and d.category != _current_filter:
			continue
		var badge := _create_badge(i, d)
		var x: float = col * (BADGE_SIZE.x + BADGE_SPACING)
		var y: float = row * (BADGE_SIZE.y + BADGE_SPACING)
		badge.position = Vector2(x, y)
		_content.add_child(badge)
		_badges.append(badge)
		col += 1
		if col >= COLUMNS:
			col = 0
			row += 1

	var total_rows: int = row + (1 if col > 0 else 0)
	var content_h: float = total_rows * (BADGE_SIZE.y + BADGE_SPACING)
	_max_scroll = maxf(0.0, content_h - 590.0)
	_apply_scroll()


func _create_badge(idx: int, d: Resource) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = BADGE_SIZE
	panel.size = BADGE_SIZE
	var unlocked: bool = SaveManager.save.achievements_unlocked[idx]
	_style_badge(panel, d.category, unlocked)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	panel.add_child(vbox)

	# Title
	var title := Label.new()
	title.text = tr(d.title_key)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 12)
	var title_col := Color8(255, 220, 80) if unlocked else Color8(120, 120, 140)
	title.add_theme_color_override("font_color", title_col)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(title)

	# Description
	var desc := Label.new()
	desc.text = tr(d.desc_key)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_font_size_override("font_size", 10)
	var desc_col := Color8(180, 180, 200) if unlocked else Color8(90, 90, 110)
	desc.add_theme_color_override("font_color", desc_col)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc)

	# Progress bar for incremental (unlocked ones skip)
	if d.category == Enums.AchievementCategory.INCREMENTAL and not unlocked:
		_add_progress_bar(vbox, idx, d)
	elif unlocked and d.rp_reward > 0:
		var rp_lbl := Label.new()
		rp_lbl.text = "+%d RP" % d.rp_reward
		rp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rp_lbl.add_theme_font_size_override("font_size", 10)
		rp_lbl.add_theme_color_override("font_color", Color8(100, 200, 255))
		vbox.add_child(rp_lbl)

	return panel


func _add_progress_bar(parent: VBoxContainer, idx: int, d: Resource) -> void:
	var progress: int = SaveManager.save.achievement_progress[idx]
	var target: int = d.target_value
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 12)
	bar.max_value = target
	bar.value = mini(progress, target)
	bar.show_percentage = false
	parent.add_child(bar)

	var lbl := Label.new()
	lbl.text = "%d / %d" % [mini(progress, target), target]
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 9)
	lbl.add_theme_color_override("font_color", Color8(140, 140, 160))
	parent.add_child(lbl)


func _style_badge(panel: PanelContainer, cat: int, unlocked: bool) -> void:
	var sb := StyleBoxFlat.new()
	if unlocked:
		var base_col: Color = CATEGORY_COLORS[clampi(cat, 0, CATEGORY_COLORS.size() - 1)]
		sb.bg_color = base_col
		sb.border_color = Color8(255, 220, 80)
	else:
		sb.bg_color = Color8(25, 28, 38)
		sb.border_color = Color8(50, 55, 70)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.set_content_margin_all(6)
	panel.add_theme_stylebox_override("panel", sb)


func _apply_scroll() -> void:
	_content.position.y = -_scroll_offset


func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_back()
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_scroll_offset = minf(_scroll_offset + 40.0, _max_scroll)
				_apply_scroll()
			elif mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_scroll_offset = maxf(_scroll_offset - 40.0, 0.0)
				_apply_scroll()
