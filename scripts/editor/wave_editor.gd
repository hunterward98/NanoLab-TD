extends VBoxContainer
## UI for adding/editing wave definitions in the level editor.

signal waves_changed()

const MAX_WAVES := 40
const WAVE_HEIGHT := 28
const GROUP_HEIGHT := 22

var waves: Array = []  # Same format as LevelDef.waves

var _selected_wave: int = -1
var _wave_list: VBoxContainer
var _detail_panel: VBoxContainer
var _add_wave_btn: Button
var _enemy_names: PackedStringArray = []


func _ready() -> void:
	_cache_enemy_names()
	_build_ui()
	_refresh_list()


func _cache_enemy_names() -> void:
	# Build display names from EnemyType enum
	_enemy_names.clear()
	for i in range(Enums.EnemyType.COUNT):
		_enemy_names.append(Enums.EnemyType.keys()[i].capitalize().replace("_", " "))


func _build_ui() -> void:
	var title := Label.new()
	title.text = tr("UI_EDITOR_WAVES")
	title.add_theme_font_size_override("font_size", 30)
	add_child(title)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(230, 300)
	add_child(scroll)

	_wave_list = VBoxContainer.new()
	_wave_list.add_theme_constant_override("separation", 2)
	scroll.add_child(_wave_list)

	_add_wave_btn = Button.new()
	_add_wave_btn.text = tr("UI_EDITOR_ADD_WAVE")
	_add_wave_btn.pressed.connect(_on_add_wave)
	add_child(_add_wave_btn)

	_detail_panel = VBoxContainer.new()
	_detail_panel.add_theme_constant_override("separation", 4)
	add_child(_detail_panel)


func _refresh_list() -> void:
	for child in _wave_list.get_children():
		child.queue_free()
	for i in range(waves.size()):
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 4)

		var btn := Button.new()
		var groups: Array = waves[i].get("groups", [])
		var total_enemies := 0
		for g in groups:
			total_enemies += int(g.get("count", 0))
		btn.text = "W%d: %d enemies" % [i + 1, total_enemies]
		btn.custom_minimum_size = Vector2(160, WAVE_HEIGHT)
		btn.pressed.connect(_on_select_wave.bind(i))
		hbox.add_child(btn)

		var del_btn := Button.new()
		del_btn.text = "X"
		del_btn.custom_minimum_size = Vector2(WAVE_HEIGHT, WAVE_HEIGHT)
		del_btn.pressed.connect(_on_delete_wave.bind(i))
		hbox.add_child(del_btn)

		_wave_list.add_child(hbox)


func _refresh_detail() -> void:
	for child in _detail_panel.get_children():
		child.queue_free()
	if _selected_wave < 0 or _selected_wave >= waves.size():
		return
	var wave: Dictionary = waves[_selected_wave]
	# Delay
	_add_delay_row(wave)
	# Groups
	var groups: Array = wave.get("groups", [])
	for gi in range(groups.size()):
		_add_group_row(gi, groups[gi])
	# Add group button
	var add_grp := Button.new()
	add_grp.text = tr("UI_EDITOR_ADD_GROUP")
	add_grp.pressed.connect(_on_add_group)
	_detail_panel.add_child(add_grp)


func _add_delay_row(wave: Dictionary) -> void:
	var hbox := HBoxContainer.new()
	var lbl := Label.new()
	lbl.text = "Delay:"
	lbl.custom_minimum_size = Vector2(50, 0)
	hbox.add_child(lbl)
	var spin := SpinBox.new()
	spin.min_value = 0.5
	spin.max_value = 30.0
	spin.step = 0.5
	spin.value = float(wave.get("delay", 3.0))
	spin.value_changed.connect(func(v: float) -> void:
		wave["delay"] = v
		waves_changed.emit())
	hbox.add_child(spin)
	_detail_panel.add_child(hbox)


func _add_group_row(gi: int, group: Dictionary) -> void:
	var vbox := VBoxContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(35, 38, 48)
	sb.set_content_margin_all(4)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", sb)
	_detail_panel.add_child(panel)
	panel.add_child(vbox)

	# Enemy type selector
	var type_hbox := HBoxContainer.new()
	var type_lbl := Label.new()
	type_lbl.text = "Type:"
	type_lbl.custom_minimum_size = Vector2(40, 0)
	type_hbox.add_child(type_lbl)
	var option := OptionButton.new()
	for i in range(_enemy_names.size()):
		option.add_item(_enemy_names[i], i)
	option.selected = int(group.get("type", 0))
	option.item_selected.connect(func(idx: int) -> void:
		group["type"] = idx
		waves_changed.emit()
		_refresh_list())
	type_hbox.add_child(option)
	vbox.add_child(type_hbox)

	# Count + interval
	var ci_hbox := HBoxContainer.new()
	var count_lbl := Label.new()
	count_lbl.text = "x"
	ci_hbox.add_child(count_lbl)
	var count_spin := SpinBox.new()
	count_spin.min_value = 1
	count_spin.max_value = 100
	count_spin.value = int(group.get("count", 5))
	count_spin.value_changed.connect(func(v: float) -> void:
		group["count"] = int(v)
		waves_changed.emit()
		_refresh_list())
	ci_hbox.add_child(count_spin)

	var int_lbl := Label.new()
	int_lbl.text = " @"
	ci_hbox.add_child(int_lbl)
	var int_spin := SpinBox.new()
	int_spin.min_value = 0.1
	int_spin.max_value = 10.0
	int_spin.step = 0.1
	int_spin.value = float(group.get("interval", 1.0))
	int_spin.suffix = "s"
	int_spin.value_changed.connect(func(v: float) -> void:
		group["interval"] = v
		waves_changed.emit())
	ci_hbox.add_child(int_spin)

	var del_grp := Button.new()
	del_grp.text = "X"
	del_grp.custom_minimum_size = Vector2(GROUP_HEIGHT, GROUP_HEIGHT)
	del_grp.pressed.connect(_on_delete_group.bind(gi))
	ci_hbox.add_child(del_grp)

	vbox.add_child(ci_hbox)


func _on_add_wave() -> void:
	if waves.size() >= MAX_WAVES:
		return
	waves.append({
		"delay": 3.0,
		"groups": [{"type": 0, "count": 5, "interval": 1.0}],
	})
	_selected_wave = waves.size() - 1
	_refresh_list()
	_refresh_detail()
	waves_changed.emit()


func _on_delete_wave(idx: int) -> void:
	if idx >= 0 and idx < waves.size():
		waves.remove_at(idx)
		if _selected_wave >= waves.size():
			_selected_wave = waves.size() - 1
		_refresh_list()
		_refresh_detail()
		waves_changed.emit()


func _on_select_wave(idx: int) -> void:
	_selected_wave = idx
	_refresh_detail()


func _on_add_group() -> void:
	if _selected_wave < 0 or _selected_wave >= waves.size():
		return
	var groups: Array = waves[_selected_wave].get("groups", [])
	groups.append({"type": 0, "count": 5, "interval": 1.0})
	waves[_selected_wave]["groups"] = groups
	_refresh_list()
	_refresh_detail()
	waves_changed.emit()


func _on_delete_group(gi: int) -> void:
	if _selected_wave < 0 or _selected_wave >= waves.size():
		return
	var groups: Array = waves[_selected_wave].get("groups", [])
	if gi >= 0 and gi < groups.size():
		groups.remove_at(gi)
		_refresh_list()
		_refresh_detail()
		waves_changed.emit()
