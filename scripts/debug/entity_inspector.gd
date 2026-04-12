extends Node

## Entity inspector — click on an enemy or tower to view its full state.
## Shows a popup panel with detailed information. Dismiss with Escape or
## clicking elsewhere.

var _popup: Panel = null
var _label: Label = null
var _inspecting: Node2D = null
var _visible: bool = false

func _ready() -> void:
	_build_popup()

func _build_popup() -> void:
	_popup = Panel.new()
	_popup.visible = false
	_popup.size = Vector2(280, 320)
	_popup.z_index = 200
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.15, 0.9)
	style.border_color = Color(0.3, 0.6, 1.0, 0.8)
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	_popup.add_theme_stylebox_override("panel", style)

	_label = Label.new()
	_label.position = Vector2(8, 8)
	_label.size = Vector2(264, 304)
	var font := load("res://assets/fonts/m3x6.ttf") as Font
	if font:
		_label.add_theme_font_override("font", font)
		_label.add_theme_font_size_override("font_size", 42)
	_label.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_popup.add_child(_label)
	get_parent().add_child.call_deferred(_popup)

func _unhandled_input(event: InputEvent) -> void:
	if not _is_debug_active():
		return
	if event is InputEventKey and event.pressed:
		if (event as InputEventKey).physical_keycode == KEY_ESCAPE and _visible:
			dismiss()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_try_inspect(mb.position)

func _try_inspect(click_pos: Vector2) -> void:
	var gs := _get_game_state()
	if not gs:
		dismiss()
		return
	var entity := _find_entity_at(gs, click_pos)
	if entity:
		_inspect(entity, click_pos)
	elif _visible:
		dismiss()

func _find_entity_at(gs: GameState, pos: Vector2) -> Node2D:
	var best: Node2D = null
	var best_dist := 999999.0
	for enemy in gs.get_enemies():
		var dist: float = enemy.position.distance_to(pos)
		if dist < 20.0 and dist < best_dist:
			best = enemy
			best_dist = dist
	for tower in gs.get_towers():
		var dist: float = tower.position.distance_to(pos)
		if dist < 25.0 and dist < best_dist:
			best = tower
			best_dist = dist
	return best

func _inspect(entity: Node2D, click_pos: Vector2) -> void:
	_inspecting = entity
	_visible = true
	_popup.visible = true
	_position_popup(click_pos)
	_update_info()

func _position_popup(click_pos: Vector2) -> void:
	var vp_size := Vector2(
		get_viewport().get_visible_rect().size.x,
		get_viewport().get_visible_rect().size.y
	)
	var px: float = click_pos.x + 20
	var py: float = click_pos.y - 40
	if px + _popup.size.x > vp_size.x:
		px = click_pos.x - _popup.size.x - 10
	if py + _popup.size.y > vp_size.y:
		py = vp_size.y - _popup.size.y - 4
	if py < 4:
		py = 4
	_popup.position = Vector2(px, py)

func dismiss() -> void:
	_visible = false
	_popup.visible = false
	_inspecting = null

func _process(_dt: float) -> void:
	if not _visible or not is_instance_valid(_inspecting):
		if _visible:
			dismiss()
		return
	_update_info()

func _update_info() -> void:
	if "enemy_type" in _inspecting:
		_label.text = _build_enemy_info(_inspecting)
	elif "tower_type" in _inspecting:
		_label.text = _build_tower_info(_inspecting)

func _build_enemy_info(enemy: Node2D) -> String:
	var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
	var lines: PackedStringArray = PackedStringArray()
	lines.append("-- ENEMY: %s --" % edef.enemy_name)
	lines.append("HP: %.0f / %.0f" % [enemy.current_hp, enemy.max_hp])
	lines.append("Armor: %.1f  Shield: %.0f" % [enemy.armor, enemy.shield])
	lines.append("Speed: %.0f  Tier: %d" % [edef.speed, edef.tier])
	lines.append("Pos: (%.0f, %.0f)" % [enemy.position.x, enemy.position.y])
	lines.append("Path: %d  Progress: %.0f" % [enemy.path_index, enemy.distance_traveled])
	lines.append("Weak: %s  Resist: %s" % [
		_dmg_name(edef.weakness), _dmg_name(edef.resistance)])
	lines.append(_build_status_line(enemy.status))
	lines.append("Abilities: %s" % _build_ability_flags(edef.abilities))
	return "\n".join(lines)

func _build_tower_info(tower: Node2D) -> String:
	var tdef: TowerDef = GameData.get_tower_tier_def(tower.tower_type, tower.tier)
	var lines: PackedStringArray = PackedStringArray()
	lines.append("-- TOWER: %s --" % tdef.tower_name)
	lines.append("Tier: %d  Active: %s" % [tower.tier, str(tower.active)])
	lines.append("Grid: (%d, %d)" % [tower.grid_x, tower.grid_y])
	lines.append("Range: %.0f  Damage: %.1f" % [tdef.range_radius, tdef.damage])
	lines.append("Category: %s" % _dmg_name(tdef.dmg_cat))
	lines.append("Fire Rate: %.2fs" % tdef.fire_rate)
	lines.append("Battery Drain: %.1f" % tdef.battery_drain)
	lines.append("Buffs: dmg=%.2fx rate=%.2fx" % [tower.damage_mult, tower.fire_rate_mult])
	var target_name := "None"
	if is_instance_valid(tower.current_target) and "enemy_type" in tower.current_target:
		var te: EnemyDef = GameData.get_enemy_def(tower.current_target.enemy_type)
		target_name = te.enemy_name
	lines.append("Target: %s" % target_name)
	return "\n".join(lines)

func _build_status_line(status: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	if status.get("slow_percent", 0.0) > 0:
		parts.append("Slow:%.0f%%" % (status.slow_percent * 100))
	if status.get("dot_damage", 0.0) > 0:
		parts.append("DoT:%.0f" % status.dot_damage)
	if status.get("sterilized", false):
		parts.append("Sterilized")
	if status.get("catalyzed", false):
		parts.append("Catalyzed")
	if status.get("frozen", false):
		parts.append("Frozen")
	if status.get("silenced", false):
		parts.append("Silenced")
	if status.get("armor_reduction", 0.0) > 0:
		parts.append("ArmorRed:%.0f" % status.armor_reduction)
	if status.get("mark_bonus", 0.0) > 0:
		parts.append("Marked:%.0f%%" % (status.mark_bonus * 100))
	if parts.is_empty():
		return "Status: None"
	return "Status: " + ", ".join(parts)

func _build_ability_flags(flags: int) -> String:
	if flags == 0:
		return "None"
	var names: PackedStringArray = PackedStringArray()
	var ability_names := {
		Enums.EnemyAbility.SPLIT_ON_DEATH: "Split",
		Enums.EnemyAbility.RANGE_DEBUFF: "RangeDebuff",
		Enums.EnemyAbility.MUTATE_AT_HALF: "Mutate",
		Enums.EnemyAbility.TOXIN_TRAIL: "Toxin",
		Enums.EnemyAbility.CHAIN_LINK: "Chain",
		Enums.EnemyAbility.SPAWN_ON_DEATH: "Spawn",
		Enums.EnemyAbility.SPEED_BUFF: "SpeedBuff",
		Enums.EnemyAbility.PERIODIC_SHIELD: "Shield",
		Enums.EnemyAbility.REGENERATION: "Regen",
		Enums.EnemyAbility.CHEMICAL_HEALS: "ChemHeal",
		Enums.EnemyAbility.DISABLE_TOWER: "Disable",
		Enums.EnemyAbility.ENRAGE_AURA: "Enrage",
		Enums.EnemyAbility.TOXIC_DEATH: "ToxicDeath",
		Enums.EnemyAbility.UNKILLABLE: "Unkillable",
		Enums.EnemyAbility.HEMORRHAGE: "Hemorrhage",
		Enums.EnemyAbility.INFECT_TOWER: "Infect",
		Enums.EnemyAbility.CREATE_NODES: "Nodes",
		Enums.EnemyAbility.SHIELD_AURA: "ShieldAura",
		Enums.EnemyAbility.REQUIRE_DEBUFF: "ReqDebuff",
		Enums.EnemyAbility.PHASE_SHIFT: "PhaseShift",
		Enums.EnemyAbility.POWER_SCALING: "PowerScale",
	}
	for flag_val in ability_names:
		if (flags & flag_val) != 0:
			names.append(ability_names[flag_val])
	return ", ".join(names) if not names.is_empty() else "None"

func _dmg_name(cat: int) -> String:
	match cat:
		Enums.DamageCategory.HEAT: return "Heat"
		Enums.DamageCategory.CHEMICAL: return "Chemical"
		Enums.DamageCategory.COLD: return "Cold"
		Enums.DamageCategory.LIGHT: return "Light"
		Enums.DamageCategory.PHYSICAL: return "Physical"
		Enums.DamageCategory.BIO: return "Bio"
	return "None"

func _is_debug_active() -> bool:
	var overlay := get_parent()
	if overlay and overlay.has_method("is_debug_active"):
		return overlay.is_debug_active()
	return false

func _get_game_state() -> GameState:
	var overlay := get_parent()
	if overlay and "game_state" in overlay:
		return overlay.game_state
	return null
