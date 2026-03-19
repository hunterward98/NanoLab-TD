class_name BestiaryDetail
extends RefCounted
## Bestiary detail panel — shows selected enemy's stats, abilities, flavor text.

const LABEL_COLOR := Color8(180, 190, 210)
const VALUE_COLOR := Color8(220, 230, 250)
const HEADER_COLOR := Color8(200, 220, 255)
const MUTED_COLOR := Color8(100, 110, 130)
const BOSS_COLOR := Color8(255, 200, 80)

var _parent: Control
var _name_label: Label
var _tier_label: Label
var _portrait_rect: ColorRect
var _stats_label: Label
var _weakness_label: Label
var _resistance_label: Label
var _abilities_label: Label
var _flavor_label: Label
var _defeat_label: Label
var _boss_status_label: Label
var _scroll: ScrollContainer
var _content: VBoxContainer


func build(parent: Control) -> void:
	_parent = parent
	_scroll = ScrollContainer.new()
	_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_parent.add_child(_scroll)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 8)
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_content)
	_build_header_section()
	_build_stats_section()
	_build_flavor_section()
	_build_tracking_section()


func _build_header_section() -> void:
	# Portrait + name row
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	_content.add_child(header)
	_portrait_rect = ColorRect.new()
	_portrait_rect.custom_minimum_size = Vector2(48, 48)
	_portrait_rect.color = Color8(40, 40, 50)
	header.add_child(_portrait_rect)
	var name_col := VBoxContainer.new()
	name_col.add_theme_constant_override("separation", 2)
	header.add_child(name_col)
	_name_label = _make_label("", 20, HEADER_COLOR)
	name_col.add_child(_name_label)
	_tier_label = _make_label("", 14, MUTED_COLOR)
	name_col.add_child(_tier_label)
	_boss_status_label = _make_label("", 14, BOSS_COLOR)
	name_col.add_child(_boss_status_label)


func _build_stats_section() -> void:
	var sep := HSeparator.new()
	_content.add_child(sep)
	_stats_label = _make_label("", 14, VALUE_COLOR)
	_content.add_child(_stats_label)
	_weakness_label = _make_label("", 14, VALUE_COLOR)
	_content.add_child(_weakness_label)
	_resistance_label = _make_label("", 14, VALUE_COLOR)
	_content.add_child(_resistance_label)
	_abilities_label = _make_label("", 14, VALUE_COLOR)
	_abilities_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(_abilities_label)


func _build_flavor_section() -> void:
	var sep2 := HSeparator.new()
	_content.add_child(sep2)
	_flavor_label = _make_label("", 14, MUTED_COLOR)
	_flavor_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(_flavor_label)


func _build_tracking_section() -> void:
	var sep3 := HSeparator.new()
	_content.add_child(sep3)
	_defeat_label = _make_label("", 14, LABEL_COLOR)
	_content.add_child(_defeat_label)


func show_enemy(edef: EnemyDef, seen: bool, defeat_count: int) -> void:
	if not seen:
		_show_unknown()
		return
	_show_known(edef, defeat_count)


func _show_unknown() -> void:
	_name_label.text = tr("UI_UNKNOWN_PATHOGEN")
	_tier_label.text = ""
	_portrait_rect.color = Color8(25, 25, 30)
	_stats_label.text = "HP: ???  Speed: ???  Armor: ???"
	_weakness_label.text = tr("UI_WEAKNESS") + ": ???"
	_resistance_label.text = tr("UI_RESISTANCE") + ": ???"
	_abilities_label.text = tr("UI_ABILITIES") + ": ???"
	_flavor_label.text = ""
	_defeat_label.text = ""
	_boss_status_label.text = ""


func _show_known(edef: EnemyDef, defeat_count: int) -> void:
	_name_label.text = edef.enemy_name
	_portrait_rect.color = edef.color.darkened(0.2)
	_set_tier_text(edef)
	_set_stats_text(edef)
	_set_weakness_text(edef)
	_set_resistance_text(edef)
	_set_abilities_text(edef)
	_set_flavor_text(edef)
	_set_tracking_text(edef, defeat_count)


func _set_tier_text(edef: EnemyDef) -> void:
	if edef.is_boss:
		_tier_label.text = tr("UI_CHAPTER") % [edef.boss_chapter, "Boss"]
	else:
		var ch: int = BestiaryData.get_enemy_chapter(edef.type)
		if ch > 0:
			_tier_label.text = "Tier %d" % edef.tier
		else:
			_tier_label.text = "Tier %d (Spawned)" % edef.tier


func _set_stats_text(edef: EnemyDef) -> void:
	_stats_label.text = "HP: %.0f    Speed: %.0f    Armor: %.0f" % [
		edef.hp, edef.speed, edef.armor]


func _set_weakness_text(edef: EnemyDef) -> void:
	var w1: String = BestiaryData.get_damage_name(edef.weakness)
	var w2: String = BestiaryData.get_damage_name(edef.weakness2)
	var weak_text: String = tr("UI_WEAKNESS") + ": "
	if edef.weakness == Enums.DamageCategory.NONE:
		weak_text += tr("DMG_NONE")
	elif edef.weakness2 != Enums.DamageCategory.NONE:
		weak_text += w1 + ", " + w2
	else:
		weak_text += w1
	_weakness_label.text = weak_text


func _set_resistance_text(edef: EnemyDef) -> void:
	var r: String = BestiaryData.get_damage_name(edef.resistance)
	_resistance_label.text = tr("UI_RESISTANCE") + ": " + r


func _set_abilities_text(edef: EnemyDef) -> void:
	if edef.abilities == Enums.EnemyAbility.NONE:
		_abilities_label.text = tr("UI_ABILITIES") + ": " + tr("DMG_NONE")
		return
	var names: Array[String] = BestiaryData.get_ability_names(edef.abilities)
	_abilities_label.text = tr("UI_ABILITIES") + ": " + ", ".join(names)


func _set_flavor_text(edef: EnemyDef) -> void:
	if edef.flavor_text.length() > 0:
		_flavor_label.text = "\"%s\"" % edef.flavor_text
	else:
		_flavor_label.text = ""


func _set_tracking_text(edef: EnemyDef, defeat_count: int) -> void:
	_defeat_label.text = tr("UI_TIMES_DEFEATED") % defeat_count
	if edef.is_boss:
		var boss_idx: int = edef.boss_chapter - 1
		if boss_idx >= 0 and boss_idx < SaveData.MAX_BOSSES:
			var defeated: bool = SaveManager.save.bosses_defeated[boss_idx]
			if defeated:
				_boss_status_label.text = tr("UI_BOSS_DEFEATED")
				_boss_status_label.add_theme_color_override(
					"font_color", BOSS_COLOR)
			else:
				_boss_status_label.text = tr("UI_BOSS_NOT_DEFEATED")
				_boss_status_label.add_theme_color_override(
					"font_color", Color8(180, 60, 60))
		else:
			_boss_status_label.text = ""
	else:
		_boss_status_label.text = ""


func _make_label(text: String, size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	return lbl
