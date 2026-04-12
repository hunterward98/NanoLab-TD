extends CanvasLayer

## Debug overlay — shows game stats, manages debug mode, and hosts
## entity inspector + debug commands as children.
## Toggle with F12 (debug builds) or secret combo (release builds).

const SECRET_COMBO := "debug"
const MemoryMonitorScript := preload("res://scripts/debug/memory_monitor.gd")

var debug_active: bool = false
var game_state: GameState = null

# Secret combo tracking for release builds
var _secret_buffer: String = ""
var _secret_combo_entered: bool = false

# Child systems
var _commands: Node = null
var _inspector: Node = null
var _memory_monitor: RefCounted = null

# UI elements
var _panel: Panel = null
var _label: Label = null

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_memory_monitor = MemoryMonitorScript.new()
	_build_ui()
	_attach_subsystems()

func _build_ui() -> void:
	_panel = Panel.new()
	_panel.position = Vector2(4, 4)
	_panel.size = Vector2(260, 170)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.7)
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)

	_label = Label.new()
	_label.position = Vector2(8, 4)
	_label.size = Vector2(248, 162)
	var font := load("res://assets/fonts/m3x6.ttf") as Font
	if font:
		_label.add_theme_font_override("font", font)
		_label.add_theme_font_size_override("font_size", 48)
	_label.add_theme_color_override("font_color", Color(0.0, 1.0, 0.0))
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_panel.add_child(_label)

func _attach_subsystems() -> void:
	var cmd_script := load("res://scripts/debug/debug_commands.gd")
	if cmd_script:
		_commands = Node.new()
		_commands.set_script(cmd_script)
		add_child(_commands)
	var insp_script := load("res://scripts/debug/entity_inspector.gd")
	if insp_script:
		_inspector = Node.new()
		_inspector.set_script(insp_script)
		add_child(_inspector)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key_event := event as InputEventKey
	if _is_debug_allowed():
		if key_event.physical_keycode == KEY_F12:
			_toggle_debug()
			get_viewport().set_input_as_handled()
			return
	if not OS.is_debug_build():
		_check_secret_combo(key_event)

func _check_secret_combo(event: InputEventKey) -> void:
	var ch := char(event.unicode) if event.unicode > 0 else ""
	if ch.is_empty():
		return
	_secret_buffer += ch.to_lower()
	if _secret_buffer.length() > SECRET_COMBO.length():
		_secret_buffer = _secret_buffer.substr(
			_secret_buffer.length() - SECRET_COMBO.length()
		)
	if _secret_buffer == SECRET_COMBO:
		_secret_combo_entered = true
		_secret_buffer = ""
		_toggle_debug()

func _toggle_debug() -> void:
	debug_active = not debug_active
	visible = debug_active
	if _inspector and _inspector.has_method("dismiss"):
		_inspector.dismiss()

func _is_debug_allowed() -> bool:
	return OS.is_debug_build() or _secret_combo_entered

func is_debug_active() -> bool:
	return debug_active

func _process(dt: float) -> void:
	if not debug_active:
		return
	_memory_monitor.update(dt)
	_find_game_state()
	_update_label()

func _find_game_state() -> void:
	var game_node := _find_game_scene()
	if game_node and "gs" in game_node and game_node.gs != null:
		game_state = game_node.gs
	else:
		game_state = null

func _find_game_scene() -> Node:
	var root := get_tree().root
	if root.get_child_count() == 0:
		return null
	var current_scene := root.get_child(root.get_child_count() - 1)
	if current_scene and current_scene.has_method("_process") \
			and "gs" in current_scene:
		return current_scene
	return null

func _update_label() -> void:
	if game_state == null:
		_label.text = _build_fps_only_text()
		_panel.size.y = 50
		return
	_panel.size.y = 190
	_label.text = _build_full_text()

func _build_fps_only_text() -> String:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("FPS: %d" % Engine.get_frames_per_second())
	lines.append(_memory_monitor.get_display_text())
	return "\n".join(lines)

func _build_full_text() -> String:
	var gs := game_state
	var enemies: Array = gs.get_enemies()
	var towers: Array = gs.get_towers()
	var zones: Array = gs.get_zones()
	var entity_count: int = enemies.size() + towers.size() + zones.size()
	var phase_name := _phase_name(gs.phase)
	var game_node := _find_game_scene()
	var speed := 1.0
	if game_node and "game_speed" in game_node:
		speed = game_node.game_speed

	var lines: PackedStringArray = PackedStringArray()
	lines.append("FPS: %d  Entities: %d" % [Engine.get_frames_per_second(), entity_count])
	lines.append("Enemies: %d  Towers: %d  Zones: %d" % [enemies.size(), towers.size(), zones.size()])
	lines.append("Battery: %d/%d  Gold: %d" % [int(gs.battery), int(gs.battery_max), gs.gold])
	lines.append("Lives: %d/%d" % [gs.lives, gs.lives_max])
	lines.append("Wave: %d/%d  Phase: %s" % [gs.current_wave + 1, gs.total_waves, phase_name])
	lines.append("Speed: %.1fx  Killed: %d" % [speed, gs.enemies_killed])
	lines.append(_memory_monitor.get_display_text())
	return "\n".join(lines)

func _phase_name(p: int) -> String:
	match p:
		Enums.GamePhase.PREP: return "PREP"
		Enums.GamePhase.PLAYING: return "PLAYING"
		Enums.GamePhase.WON: return "WON"
		Enums.GamePhase.LOST: return "LOST"
	return "UNKNOWN"

## Called when scene changes to clear stale references.
func clear_game_state() -> void:
	game_state = null
