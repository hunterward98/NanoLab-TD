class_name AudioStateMachine
extends RefCounted
## Music state machine for adaptive audio transitions.
## Manages states, crossfading, and beat-synchronized transitions.

enum State {
	SILENT,
	MENU,
	PREP,
	COMBAT_LOW,
	COMBAT_HIGH,
	BOSS,
	VICTORY,
	DEFEAT,
}

## Chapter reverb presets: room_size, damping, wet
const CHAPTER_REVERB: Array[Dictionary] = [
	{"room_size": 0.3, "damping": 0.7, "wet": 0.15},  # Ch1: Clean Lab - small bright
	{"room_size": 0.45, "damping": 0.5, "wet": 0.2},   # Ch2: Culture Lab - medium warm
	{"room_size": 0.7, "damping": 0.4, "wet": 0.25},   # Ch3: Biohazard Wing - large metallic
	{"room_size": 0.25, "damping": 0.8, "wet": 0.15},  # Ch4: Containment Zone - tight dampened
	{"room_size": 0.5, "damping": 0.6, "wet": 0.2},    # Ch5: Outbreak Ward - corridor
	{"room_size": 0.8, "damping": 0.35, "wet": 0.3},   # Ch6: Core Facility - large hall
	{"room_size": 0.75, "damping": 0.3, "wet": 0.35},  # Ch7: Fungal Cavern - cave wet
	{"room_size": 0.65, "damping": 0.25, "wet": 0.3},  # Ch8: Neural Lab - icy bright
	{"room_size": 0.35, "damping": 0.6, "wet": 0.2},   # Ch9: Biofilm Depths - industrial
	{"room_size": 0.6, "damping": 0.45, "wet": 0.25},  # Ch10: Ground Zero - digital
]

## Default crossfade durations per transition (seconds).
const FADE_TIMES: Dictionary = {
	"menu_to_prep": 2.0,
	"prep_to_combat_low": 0.5,
	"combat_low_to_high": 1.0,
	"combat_high_to_boss": 1.0,
	"combat_high_to_low": 1.0,
	"combat_low_to_prep": 1.0,
	"to_victory": 0.5,
	"to_defeat": 0.5,
	"default": 1.0,
}

## Beat sync constants at 140 BPM.
const BPM: float = 140.0
const BEAT_LENGTH: float = 60.0 / BPM  # ~0.4286s
const BAR_LENGTH: float = BEAT_LENGTH * 4.0  # ~1.714s
const NEAR_DOWNBEAT_THRESHOLD: float = 0.05

var current_state: int = State.SILENT
var current_chapter: int = 0

## Track path templates.
const MUSIC_DIR := "res://assets/audio/music/"
const AMBIENT_DIR := "res://assets/audio/ambient/"

## Returns the fade duration for a given transition.
func get_fade_time(from: int, to: int) -> float:
	var key := _transition_key(from, to)
	if FADE_TIMES.has(key):
		return FADE_TIMES[key]
	return FADE_TIMES["default"]

## Returns whether a transition should be beat-synced.
func should_beat_sync(from: int, to: int) -> bool:
	if from == State.MENU and to == State.PREP:
		return true
	if from == State.PREP and to == State.COMBAT_LOW:
		return true
	if from == State.COMBAT_LOW and to == State.PREP:
		return true
	return false

## Calculates the delay until the next bar downbeat.
func get_next_downbeat_delay(playback_pos: float) -> float:
	if playback_pos <= 0.0:
		return 0.0
	var bar_progress: float = fmod(playback_pos, BAR_LENGTH)
	var delay: float = BAR_LENGTH - bar_progress
	if delay < NEAR_DOWNBEAT_THRESHOLD:
		delay += BAR_LENGTH
	return delay

## Returns the music file path for a given state and chapter.
func get_music_path(state: int, chapter: int) -> String:
	match state:
		State.MENU:
			return MUSIC_DIR + "menu.ogg"
		State.PREP:
			return MUSIC_DIR + "calm_ch%d.ogg" % (chapter + 1)
		State.COMBAT_LOW:
			return MUSIC_DIR + "medium_ch%d.ogg" % (chapter + 1)
		State.COMBAT_HIGH:
			return MUSIC_DIR + "intense_ch%d.ogg" % (chapter + 1)
		State.BOSS:
			return MUSIC_DIR + "boss_ch%d.ogg" % (chapter + 1)
		State.VICTORY:
			return MUSIC_DIR + "victory.ogg"
		State.DEFEAT:
			return MUSIC_DIR + "defeat.ogg"
	return ""

## Returns the ambient file path for a chapter.
func get_ambient_path(chapter: int) -> String:
	return AMBIENT_DIR + "ch%d.ogg" % (chapter + 1)

## Returns the reverb settings for a chapter.
func get_reverb_settings(chapter: int) -> Dictionary:
	var idx: int = clampi(chapter, 0, CHAPTER_REVERB.size() - 1)
	return CHAPTER_REVERB[idx]

## Returns all music paths that should be preloaded for a chapter.
func get_chapter_preload_paths(chapter: int) -> Array[String]:
	var paths: Array[String] = []
	paths.append(get_music_path(State.PREP, chapter))
	paths.append(get_music_path(State.COMBAT_LOW, chapter))
	paths.append(get_music_path(State.COMBAT_HIGH, chapter))
	paths.append(get_music_path(State.BOSS, chapter))
	paths.append(get_music_path(State.VICTORY, chapter))
	paths.append(get_music_path(State.DEFEAT, chapter))
	paths.append(get_ambient_path(chapter))
	return paths

## Validates whether a transition from current_state to target is allowed.
func is_valid_transition(to: int) -> bool:
	match current_state:
		State.SILENT:
			return true
		State.MENU:
			return to in [State.PREP, State.SILENT]
		State.PREP:
			return to in [State.COMBAT_LOW, State.VICTORY, State.DEFEAT,
				State.MENU, State.SILENT]
		State.COMBAT_LOW:
			return to in [State.COMBAT_HIGH, State.PREP, State.DEFEAT,
				State.SILENT]
		State.COMBAT_HIGH:
			return to in [State.COMBAT_LOW, State.BOSS, State.DEFEAT,
				State.SILENT]
		State.BOSS:
			return to in [State.COMBAT_LOW, State.DEFEAT, State.SILENT]
		State.VICTORY:
			return to in [State.MENU, State.SILENT]
		State.DEFEAT:
			return to in [State.MENU, State.SILENT]
	return false

func _transition_key(from: int, to: int) -> String:
	if from == State.MENU and to == State.PREP:
		return "menu_to_prep"
	if from == State.PREP and to == State.COMBAT_LOW:
		return "prep_to_combat_low"
	if from == State.COMBAT_LOW and to == State.COMBAT_HIGH:
		return "combat_low_to_high"
	if from == State.COMBAT_HIGH and to == State.BOSS:
		return "combat_high_to_boss"
	if from == State.COMBAT_HIGH and to == State.COMBAT_LOW:
		return "combat_high_to_low"
	if from == State.COMBAT_LOW and to == State.PREP:
		return "combat_low_to_prep"
	if to == State.VICTORY:
		return "to_victory"
	if to == State.DEFEAT:
		return "to_defeat"
	return "default"
