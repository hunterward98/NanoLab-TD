extends Node
## Manages all audio: adaptive music with crossfading, ambient layers,
## SFX pooling, beat synchronization, and per-chapter reverb.

const _AudioStateMachine := preload("res://scripts/autoloads/audio_state_machine.gd")

const MAX_SFX := 8

var state_machine: RefCounted = _AudioStateMachine.new()

## Two BGM players for crossfading.
var bgm_player_a: AudioStreamPlayer
var bgm_player_b: AudioStreamPlayer
var _active_bgm: AudioStreamPlayer  ## Currently audible player.

## Ambient layer player.
var ambient_player: AudioStreamPlayer

## SFX pool.
var sfx_players: Array[AudioStreamPlayer] = []

## Crossfade state.
var _fading: bool = false
var _fade_elapsed: float = 0.0
var _fade_duration: float = 1.0
var _fade_from: AudioStreamPlayer
var _fade_to: AudioStreamPlayer

## Preloaded audio streams keyed by resource path.
var _stream_cache: Dictionary = {}

## Pending beat-synced transition.
var _pending_state: int = -1
var _beat_sync_timer: SceneTreeTimer


func _ready() -> void:
	_ensure_audio_buses()
	_create_bgm_players()
	_create_ambient_player()
	_create_sfx_pool()


func _process(delta: float) -> void:
	if _fading:
		_update_crossfade(delta)


# --- Public Music API ---

## Transition to a new music state. Beat-syncs if appropriate.
func set_music_state(new_state: int) -> void:
	if new_state == state_machine.current_state:
		return
	if not state_machine.is_valid_transition(new_state):
		push_warning("AudioManager: invalid transition %d -> %d" %
			[state_machine.current_state, new_state])
		return
	if state_machine.should_beat_sync(state_machine.current_state, new_state):
		_queue_beat_synced_transition(new_state)
	else:
		_execute_transition(new_state)


## Set the current chapter and load its audio. Call before set_music_state.
func set_chapter(chapter: int) -> void:
	if chapter == state_machine.current_chapter:
		return
	state_machine.current_chapter = chapter
	_preload_chapter(chapter)
	_apply_chapter_reverb(chapter)
	_start_ambient(chapter)


## Immediately stop all music and reset to SILENT.
func stop_all_music() -> void:
	_cancel_pending_sync()
	_fading = false
	bgm_player_a.stop()
	bgm_player_b.stop()
	state_machine.current_state = _AudioStateMachine.State.SILENT


## Stop ambient layer.
func stop_ambient() -> void:
	ambient_player.stop()


# --- Public SFX API ---

## Play a one-shot SFX by stream reference.
func play_sfx(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	var player: AudioStreamPlayer = _get_free_sfx_player()
	player.stream = stream
	player.volume_db = volume_db
	player.play()


## Play SFX by file path with graceful fallback.
func play_sfx_path(path: String, volume_db: float = 0.0) -> void:
	var stream: AudioStream = _load_stream(path)
	if stream:
		play_sfx(stream, volume_db)


# --- Public BGM Convenience ---

## Play a specific BGM stream directly (bypasses state machine).
func play_bgm(stream: AudioStream) -> void:
	if stream == null:
		return
	if _active_bgm.stream == stream and _active_bgm.playing:
		return
	_active_bgm.stream = stream
	_active_bgm.volume_db = 0.0
	_active_bgm.play()


## Stop the active BGM player.
func stop_bgm() -> void:
	stop_all_music()


## Get seconds until the next bar downbeat (for external beat sync).
func get_next_downbeat_delay() -> float:
	if not _active_bgm.playing:
		return 0.0
	var pos: float = _active_bgm.get_playback_position()
	return state_machine.get_next_downbeat_delay(pos)


## Sync a callback to the next bar downbeat.
func sync_to_downbeat(callback: Callable) -> void:
	var delay: float = get_next_downbeat_delay()
	if delay <= 0.0:
		callback.call()
		return
	get_tree().create_timer(delay).timeout.connect(callback)


# --- Bus Setup ---

func _ensure_audio_buses() -> void:
	_ensure_bus("BGM")
	_ensure_bus("SFX")
	_ensure_bus("Ambient")


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	var idx: int = AudioServer.bus_count
	AudioServer.add_bus(idx)
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, "Master")


# --- Player Creation ---

func _create_bgm_players() -> void:
	bgm_player_a = AudioStreamPlayer.new()
	bgm_player_a.bus = "BGM"
	bgm_player_a.name = "BGMPlayerA"
	add_child(bgm_player_a)

	bgm_player_b = AudioStreamPlayer.new()
	bgm_player_b.bus = "BGM"
	bgm_player_b.name = "BGMPlayerB"
	add_child(bgm_player_b)

	_active_bgm = bgm_player_a


func _create_ambient_player() -> void:
	ambient_player = AudioStreamPlayer.new()
	ambient_player.bus = "Ambient"
	ambient_player.name = "AmbientPlayer"
	ambient_player.volume_db = linear_to_db(0.6)
	add_child(ambient_player)


func _create_sfx_pool() -> void:
	for i in MAX_SFX:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		p.name = "SFXPlayer%d" % i
		add_child(p)
		sfx_players.append(p)


# --- Crossfade ---

func _update_crossfade(delta: float) -> void:
	_fade_elapsed += delta
	var t: float = clampf(_fade_elapsed / _fade_duration, 0.0, 1.0)
	_fade_from.volume_db = linear_to_db(1.0 - t)
	_fade_to.volume_db = linear_to_db(t)
	if t >= 1.0:
		_finish_crossfade()


func _finish_crossfade() -> void:
	_fading = false
	_fade_from.stop()
	_fade_from.volume_db = 0.0
	_fade_to.volume_db = 0.0
	_active_bgm = _fade_to


func _start_crossfade(new_stream: AudioStream, duration: float) -> void:
	if new_stream == null:
		return
	var incoming: AudioStreamPlayer = _get_inactive_bgm()
	incoming.stream = new_stream
	incoming.volume_db = linear_to_db(0.0)
	incoming.play()

	_fade_from = _active_bgm
	_fade_to = incoming
	_fade_elapsed = 0.0
	_fade_duration = maxf(duration, 0.05)
	_fading = true


func _get_inactive_bgm() -> AudioStreamPlayer:
	if _active_bgm == bgm_player_a:
		return bgm_player_b
	return bgm_player_a


# --- State Transitions ---

func _execute_transition(new_state: int) -> void:
	var fade_time: float = state_machine.get_fade_time(
		state_machine.current_state, new_state)
	var path: String = state_machine.get_music_path(
		new_state, state_machine.current_chapter)
	var stream: AudioStream = _load_stream(path)

	if stream == null and new_state != _AudioStateMachine.State.SILENT:
		push_warning("AudioManager: missing audio file '%s', continuing silently" % path)

	state_machine.current_state = new_state

	if new_state == _AudioStateMachine.State.SILENT:
		stop_all_music()
		return

	if stream == null:
		return

	if _active_bgm.playing:
		_start_crossfade(stream, fade_time)
	else:
		_active_bgm.stream = stream
		_active_bgm.volume_db = 0.0
		_active_bgm.play()


func _queue_beat_synced_transition(new_state: int) -> void:
	_cancel_pending_sync()
	_pending_state = new_state
	var delay: float = get_next_downbeat_delay()
	if delay <= 0.0:
		_execute_transition(new_state)
		_pending_state = -1
		return
	_beat_sync_timer = get_tree().create_timer(delay)
	_beat_sync_timer.timeout.connect(_on_beat_sync_timeout)


func _on_beat_sync_timeout() -> void:
	if _pending_state < 0:
		return
	var target: int = _pending_state
	_pending_state = -1
	_beat_sync_timer = null
	_execute_transition(target)


func _cancel_pending_sync() -> void:
	_pending_state = -1
	if _beat_sync_timer != null:
		if _beat_sync_timer.timeout.is_connected(_on_beat_sync_timeout):
			_beat_sync_timer.timeout.disconnect(_on_beat_sync_timeout)
		_beat_sync_timer = null


# --- Chapter Audio ---

func _preload_chapter(chapter: int) -> void:
	var paths: Array[String] = state_machine.get_chapter_preload_paths(chapter)
	for path in paths:
		_load_stream(path)


func _apply_chapter_reverb(chapter: int) -> void:
	var bus_idx: int = AudioServer.get_bus_index("BGM")
	if bus_idx < 0:
		return
	_clear_bus_effects(bus_idx)
	var settings: Dictionary = state_machine.get_reverb_settings(chapter)
	var reverb := AudioEffectReverb.new()
	reverb.room_size = settings["room_size"]
	reverb.damping = settings["damping"]
	reverb.wet = settings["wet"]
	AudioServer.add_bus_effect(bus_idx, reverb)


func _clear_bus_effects(bus_idx: int) -> void:
	while AudioServer.get_bus_effect_count(bus_idx) > 0:
		AudioServer.remove_bus_effect(bus_idx, 0)


func _start_ambient(chapter: int) -> void:
	var path: String = state_machine.get_ambient_path(chapter)
	var stream: AudioStream = _load_stream(path)
	if stream == null:
		push_warning("AudioManager: missing ambient file '%s', continuing silently" % path)
		ambient_player.stop()
		return
	if ambient_player.stream == stream and ambient_player.playing:
		return
	ambient_player.stream = stream
	ambient_player.play()


# --- Stream Loading ---

func _load_stream(path: String) -> AudioStream:
	if path.is_empty():
		return null
	if _stream_cache.has(path):
		return _stream_cache[path]
	if not ResourceLoader.exists(path):
		return null
	var stream: AudioStream = load(path) as AudioStream
	if stream != null:
		_stream_cache[path] = stream
	return stream


## Clear cached streams (call on chapter change if memory is tight).
func clear_stream_cache() -> void:
	_stream_cache.clear()


# --- SFX Pool ---

func _get_free_sfx_player() -> AudioStreamPlayer:
	for p in sfx_players:
		if not p.playing:
			return p
	# All busy — steal first player.
	sfx_players[0].stop()
	return sfx_players[0]


# --- Volume Application ---

## Apply volume settings from SaveManager. Called by SaveManager._apply_settings().
func apply_ambient_volume(volume_linear: float) -> void:
	var bus_idx: int = AudioServer.get_bus_index("Ambient")
	if bus_idx >= 0:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(volume_linear))
