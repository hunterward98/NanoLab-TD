extends Node

## Playtest debug commands — F-key bindings for development.
## Requires debug mode to be active (parent DebugOverlay).

var _invincible: bool = false
var _all_towers_unlocked: bool = false
var _all_abilities_unlocked: bool = false
var _all_research_unlocked: bool = false
var _slow_motion: bool = false

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if not _is_debug_active():
		return
	var key: int = (event as InputEventKey).physical_keycode
	match key:
		KEY_F1: _add_gold()
		KEY_F2: _add_battery()
		KEY_F3: _kill_all_enemies()
		KEY_F4: _skip_to_next_wave()
		KEY_F5: _toggle_invincible()
		KEY_F6: _toggle_unlock_towers()
		KEY_F7: _toggle_unlock_abilities()
		KEY_F8: _toggle_premium()
		KEY_F9: _toggle_unlock_research()
		KEY_F10: _save_screenshot()
		KEY_F11: _toggle_slow_motion()
	if key >= KEY_F1 and key <= KEY_F11:
		get_viewport().set_input_as_handled()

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

func _get_game_scene() -> Node:
	var root := get_tree().root
	if root.get_child_count() == 0:
		return null
	var scene := root.get_child(root.get_child_count() - 1)
	if scene and "gs" in scene:
		return scene
	return null

func _add_gold() -> void:
	var gs := _get_game_state()
	if gs:
		gs.gold += 500
		_log_cmd("Added 500 gold (now %d)" % gs.gold)

func _add_battery() -> void:
	var gs := _get_game_state()
	if gs:
		gs.battery = minf(gs.battery + 50.0, gs.battery_max)
		_log_cmd("Added 50 battery (now %d/%d)" % [int(gs.battery), int(gs.battery_max)])

func _kill_all_enemies() -> void:
	var gs := _get_game_state()
	if not gs:
		return
	var count := 0
	for enemy in gs.get_enemies():
		enemy.current_hp = 0.0
		count += 1
	_log_cmd("Killed %d enemies" % count)

func _skip_to_next_wave() -> void:
	var gs := _get_game_state()
	if not gs:
		return
	_kill_all_enemies()
	gs.wave_delay_timer = 0.0
	gs.spawning_active = false
	if gs.phase == Enums.GamePhase.PREP:
		gs.phase = Enums.GamePhase.PLAYING
	_log_cmd("Skipped to wave %d" % (gs.current_wave + 1))

func _toggle_invincible() -> void:
	_invincible = not _invincible
	_log_cmd("Invincibility %s" % ("ON" if _invincible else "OFF"))

func _toggle_unlock_towers() -> void:
	_all_towers_unlocked = not _all_towers_unlocked
	var save := SaveManager.save
	if _all_towers_unlocked and save:
		for i in save.tower_unlocked.size():
			save.tower_unlocked[i] = true
	_log_cmd("All towers %s" % ("UNLOCKED" if _all_towers_unlocked else "RESTORED (restart level)"))

func _toggle_unlock_abilities() -> void:
	_all_abilities_unlocked = not _all_abilities_unlocked
	var save := SaveManager.save
	if _all_abilities_unlocked and save:
		for i in save.ability_unlocked.size():
			save.ability_unlocked[i] = true
	_log_cmd("All abilities %s" % ("UNLOCKED" if _all_abilities_unlocked else "RESTORED (restart level)"))

func _toggle_premium() -> void:
	StoreManager.toggle_dev_premium()
	_log_cmd("Premium %s (dev override)" % ("ON" if StoreManager.is_premium else "OFF"))

func _toggle_unlock_research() -> void:
	_all_research_unlocked = not _all_research_unlocked
	var save := SaveManager.save
	if _all_research_unlocked and save:
		for i in save.tower_unlocked.size():
			save.tower_unlocked[i] = true
		for i in save.tower_tier2.size():
			save.tower_tier2[i] = true
		for i in save.tower_path.size():
			save.tower_path[i] = [true, true, true]
	_log_cmd("All research %s" % ("UNLOCKED" if _all_research_unlocked else "RESTORED (restart level)"))

func _save_screenshot() -> void:
	var img := get_viewport().get_texture().get_image()
	var timestamp := Time.get_datetime_string_from_system().replace(":", "-")
	var path := "user://screenshot_%s.png" % timestamp
	img.save_png(path)
	_log_cmd("Screenshot saved: %s" % path)

func _toggle_slow_motion() -> void:
	_slow_motion = not _slow_motion
	var game := _get_game_scene()
	if game and "game_speed" in game:
		game.game_speed = 0.25 if _slow_motion else 1.0
	Engine.time_scale = 0.25 if _slow_motion else 1.0
	_log_cmd("Slow motion %s" % ("ON (0.25x)" if _slow_motion else "OFF"))

func _process(_dt: float) -> void:
	if not _invincible:
		return
	var gs := _get_game_state()
	if gs and gs.lives < gs.lives_max:
		gs.lives = gs.lives_max

func _log_cmd(msg: String) -> void:
	print("[DEBUG] %s" % msg)
