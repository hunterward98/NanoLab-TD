extends Node

## Visual bot runner — plays the game with rendering, overlay, and speed controls.
## Run: ~/.local/bin/godot --path ~/games \
##   --scene res://tools/autoplay/runner/visual_bot_runner.tscn \
##   -- --bot=heuristic --level=1 --speed=2 --overlay

const _HeuristicBot := preload("res://tools/autoplay/heuristic/heuristic_bot.gd")
const _GeneticBot := preload("res://tools/autoplay/genetic/genetic_bot.gd")
const _BotAction := preload("res://tools/autoplay/bot_action.gd")
const _InputBridge := preload("res://tools/autoplay/runner/bot_input_bridge.gd")
const _BotOverlay := preload("res://tools/autoplay/runner/bot_overlay.gd")
const _Helpers := preload("res://tools/autoplay/heuristic/heuristic_helpers.gd")
const _StateVerifier := preload("res://tools/autoplay/qa/state_verifier.gd")
const _CoverageTracker := preload("res://tools/autoplay/qa/state_coverage_tracker.gd")

## Config
var _bot_type: String = "heuristic"
var _level: int = 1
var _target_speed: int = 1
var _show_overlay: bool = true

## Runtime
var _bot: RefCounted = null
var _bridge: RefCounted = null
var _overlay: CanvasLayer = null
var _verifier: RefCounted = null
var _coverage: RefCounted = null
var _game_scene: Node = null
var _frame_count: int = 0
var _phase: int = 0  ## 0=waiting, 1=playing, 2=done
var _last_decision_wave: int = -1
var _paused: bool = false
var _frames_since_decision: int = 0
var _last_screenshot_wave: int = -1
const DECISION_INTERVAL := 60

## Decision context for overlay
var _last_decision_context: Dictionary = {}


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_parse_args()

	## Create bot
	match _bot_type:
		"heuristic":
			_bot = _HeuristicBot.new()
		_:
			_bot = _HeuristicBot.new()
			print("Unknown bot type '%s', defaulting to heuristic" % _bot_type)

	_bridge = _InputBridge.new()

	## State verification
	_verifier = _StateVerifier.new()
	_coverage = _CoverageTracker.new()
	_verifier.coverage_tracker = _coverage
	_coverage.on_run_start()

	## Create overlay
	if _show_overlay:
		_overlay = _BotOverlay.new()
		add_child(_overlay)

	## Unlock all towers for testing
	_unlock_all_research()

	print("=== Visual Bot Runner ===")
	print("Bot: %s | Level: %d | Speed: %dx | Overlay: %s" % [
		_bot_type, _level, _target_speed, _show_overlay])
	print("Controls: 1/2/3=speed, Space=pause, N=step, Tab=overlay, Q=quit")

	## Load game scene as child (not change_scene, so we persist)
	get_tree().set_meta("selected_level", _level)
	var game_packed := load("res://scenes/game/game.tscn") as PackedScene
	if game_packed:
		_game_scene = game_packed.instantiate()
		add_child.call_deferred(_game_scene)


func _process(dt: float) -> void:
	_frame_count += 1

	## Wait for game scene to initialize
	if _phase == 0 and _frame_count > 10:
		if _game_scene and is_instance_valid(_game_scene) \
				and _game_scene.get("gs") != null:
			_phase = 1
			_game_scene.game_speed = float(_target_speed)
			if _overlay:
				_overlay.game_scene = _game_scene
			print("Game scene loaded, bot starting...")
			_bot.on_wave_start(_game_scene.gs, 0)
			_execute_bot_decisions()
			_last_decision_wave = 0

	## Bot gameplay loop
	if _phase == 1 and not _paused:
		_bot_frame()

	## Auto-screenshot during combat (once per wave)
	if _phase == 1 and _game_scene and _game_scene.gs:
		var gs: GameState = _game_scene.gs
		if gs.current_wave != _last_screenshot_wave and gs.enemies_alive > 0 \
				and _frame_count > 30:
			_last_screenshot_wave = gs.current_wave
			_save_screenshot("wave%d" % gs.current_wave)

	## Check for game end
	if _phase == 1 and _game_scene:
		var gs: GameState = _game_scene.gs
		if gs.phase == Enums.GamePhase.WON or gs.phase == Enums.GamePhase.LOST:
			_phase = 2
			_save_screenshot("result")
			_on_game_end()


func _bot_frame() -> void:
	if _game_scene == null or _game_scene.gs == null:
		return
	var gs: GameState = _game_scene.gs

	## State verification every frame
	_verifier.verify_frame(gs, _level, gs.current_wave, _frame_count)

	## Cross-layer combos periodically
	if _frame_count % 60 == 0:
		_coverage.record_combo(gs)

	## Wave boundary decisions
	if gs.current_wave != _last_decision_wave and gs.phase == Enums.GamePhase.PLAYING:
		_last_decision_wave = gs.current_wave
		_frames_since_decision = 0
		_bot.on_wave_start(gs, gs.current_wave)
		_execute_bot_decisions()
	elif _frames_since_decision >= DECISION_INTERVAL:
		_frames_since_decision = 0
		_execute_bot_decisions()

	_frames_since_decision += 1

	## Update overlay
	if _overlay and _frame_count % 30 == 0:
		_overlay.update_threat_analysis(gs)
		_overlay.update_coverage_heatmap(gs)


func _execute_bot_decisions() -> void:
	if _game_scene == null:
		return
	var gs: GameState = _game_scene.gs

	for _attempt in 20:
		var actions: Array = _bot.get_actions(gs, null)
		if actions.is_empty():
			break
		var any_success := false
		for action in actions:
			var success: bool = _bridge.execute_action(_game_scene, action)
			if success:
				any_success = true
				if _overlay:
					_overlay.current_action_text = str(action)
					_overlay.add_decision(str(action))
		if not any_success:
			break


func _on_game_end() -> void:
	_coverage.on_run_end()
	var gs: GameState = _game_scene.gs
	var status := "WON (%d stars)" % gs.star_rating \
		if gs.phase == Enums.GamePhase.WON else "LOST"
	print("\n=== Game Over: %s ===" % status)
	print("Gold: %d | Lives: %d/%d | Kills: %d" % [
		gs.gold, gs.lives, gs.lives_max, gs.enemies_killed])

	## Print violations
	var violations: Array = _verifier.get_violations()
	if not violations.is_empty():
		print("\nState violations found: %d" % violations.size())
		for bug in violations:
			var sev_name: String = "UNKNOWN"
			if bug.severity >= 0 and bug.severity < 5:
				var sev_keys: Array = ["CRITICAL", "HIGH", "MEDIUM", "LOW", "INFO"]
				sev_name = sev_keys[bug.severity]
			print("  [%s] %s" % [sev_name, bug.title])

	## Print coverage
	print("\n" + _coverage.get_coverage_summary())

	## Save coverage
	var coverage_path := ProjectSettings.globalize_path(
		"res://tools/autoplay/results/coverage.json")
	_coverage.save_to_file(coverage_path)

	_bot.on_game_end(gs, gs.phase == Enums.GamePhase.WON)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed:
		return

	match event.keycode:
		KEY_1:
			_set_speed(1)
		KEY_2:
			_set_speed(2)
		KEY_3:
			_set_speed(3)
		KEY_SPACE:
			_paused = not _paused
			print("Bot %s" % ("PAUSED" if _paused else "RESUMED"))
		KEY_N:
			if _paused:
				_paused = false
				_bot_frame()
				_paused = true
		KEY_Q:
			print("Quitting...")
			get_tree().quit()


func _set_speed(speed: int) -> void:
	_target_speed = speed
	if _game_scene:
		_game_scene.game_speed = float(speed)
	print("Speed: %dx" % speed)


func _unlock_all_research() -> void:
	var sd: SaveData = SaveManager.save
	for i in SaveData.MAX_TOWERS:
		sd.tower_unlocked[i] = true
		sd.tower_tier2[i] = true
		sd.tower_path[i] = [true, true, true]
	for i in SaveData.MAX_ABILITIES:
		sd.ability_unlocked[i] = true
	sd.battery_upgrades = 4
	sd.gold_upgrades = 4
	sd.range_upgrades = 4
	sd.reward_upgrades = 4


func _save_screenshot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var dir_path := ProjectSettings.globalize_path(
		"res://tools/autoplay/results/screenshots")
	DirAccess.make_dir_recursive_absolute(dir_path)
	var path := "%s/level%d_%s.png" % [dir_path, _level, label]
	img.save_png(path)
	print("Screenshot: %s" % path)


func _parse_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--bot="):
			_bot_type = arg.substr(6)
		elif arg.begins_with("--level="):
			_level = int(arg.substr(8))
		elif arg.begins_with("--speed="):
			_target_speed = clampi(int(arg.substr(8)), 1, 3)
		elif arg == "--overlay":
			_show_overlay = true
		elif arg == "--no-overlay":
			_show_overlay = false
