extends RefCounted

## Formal state machine model for NanoLab TD — all 7 concurrent layers.
## NOTE: Use preload() pattern (not class_name) to avoid Godot resolution issues.
## Static methods must be called on an instance: var m = _Model.new(); m.check_...
## Defines states, valid transitions, per-state invariants, and forbidden transitions.
## Used by state_verifier.gd for runtime verification and state_coverage_tracker.gd
## for coverage measurement.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")


## --- Layer Identifiers ---

enum Layer {
	SCENE,
	GAME_PHASE,
	UI,
	WAVE_SPAWNER,
	ENEMY,
	TOWER,
	AUDIO,
	COUNT,
}

const LAYER_NAMES: Array[String] = [
	"Scene", "GamePhase", "UI", "WaveSpawner", "Enemy", "Tower", "Audio",
]


## --- Scene Layer ---

enum ScnState {
	MENU, LEVEL_SELECT, GAME, RESULTS, RESEARCH, SETTINGS, BESTIARY,
	ACHIEVEMENTS, EDITOR,
}

const SCENE_STATE_NAMES: Array[String] = [
	"MENU", "LEVEL_SELECT", "GAME", "RESULTS", "RESEARCH", "SETTINGS",
	"BESTIARY", "ACHIEVEMENTS", "EDITOR",
]

const SCENE_TRANSITIONS: Array[Array] = [
	[ScnState.MENU, ScnState.LEVEL_SELECT],
	[ScnState.MENU, ScnState.RESEARCH],
	[ScnState.MENU, ScnState.SETTINGS],
	[ScnState.MENU, ScnState.BESTIARY],
	[ScnState.MENU, ScnState.ACHIEVEMENTS],
	[ScnState.LEVEL_SELECT, ScnState.MENU],
	[ScnState.LEVEL_SELECT, ScnState.GAME],
	[ScnState.GAME, ScnState.RESULTS],
	[ScnState.GAME, ScnState.MENU],  ## Quit mid-game
	[ScnState.RESULTS, ScnState.LEVEL_SELECT],
	[ScnState.RESULTS, ScnState.MENU],
	[ScnState.RESEARCH, ScnState.MENU],
	[ScnState.SETTINGS, ScnState.MENU],
	[ScnState.BESTIARY, ScnState.MENU],
	[ScnState.ACHIEVEMENTS, ScnState.MENU],
	[ScnState.LEVEL_SELECT, ScnState.EDITOR],
	[ScnState.EDITOR, ScnState.LEVEL_SELECT],
	[ScnState.EDITOR, ScnState.GAME],  ## Play-test custom level
]


## --- Game Phase Layer ---

enum PhaseState {
	PREP, PLAYING, WON, LOST,
}

const PHASE_STATE_NAMES: Array[String] = ["PREP", "PLAYING", "WON", "LOST"]

const PHASE_TRANSITIONS: Array[Array] = [
	[PhaseState.PREP, PhaseState.PLAYING],
	[PhaseState.PLAYING, PhaseState.WON],
	[PhaseState.PLAYING, PhaseState.LOST],
]

## Forbidden: PREP->LOST, PREP->WON, WON->*, LOST->*
const PHASE_FORBIDDEN: Array[Array] = [
	[PhaseState.PREP, PhaseState.LOST],
	[PhaseState.PREP, PhaseState.WON],
	[PhaseState.WON, PhaseState.PREP],
	[PhaseState.WON, PhaseState.PLAYING],
	[PhaseState.WON, PhaseState.LOST],
	[PhaseState.LOST, PhaseState.PREP],
	[PhaseState.LOST, PhaseState.PLAYING],
	[PhaseState.LOST, PhaseState.WON],
]


## --- UI Layer ---

enum UIState {
	IDLE, TOWER_SELECTED, TOWER_INSPECTED, PAUSED, DEFEAT_PROMPT,
}

const UI_STATE_NAMES: Array[String] = [
	"IDLE", "TOWER_SELECTED", "TOWER_INSPECTED", "PAUSED", "DEFEAT_PROMPT",
]

const UI_TRANSITIONS: Array[Array] = [
	[UIState.IDLE, UIState.TOWER_SELECTED],
	[UIState.TOWER_SELECTED, UIState.IDLE],
	[UIState.IDLE, UIState.TOWER_INSPECTED],
	[UIState.TOWER_INSPECTED, UIState.IDLE],
	[UIState.IDLE, UIState.PAUSED],
	[UIState.PAUSED, UIState.IDLE],
	[UIState.TOWER_SELECTED, UIState.PAUSED],
	[UIState.PAUSED, UIState.TOWER_SELECTED],
	## Defeat can happen from any active state
	[UIState.IDLE, UIState.DEFEAT_PROMPT],
	[UIState.TOWER_SELECTED, UIState.DEFEAT_PROMPT],
	[UIState.TOWER_INSPECTED, UIState.DEFEAT_PROMPT],
]


## --- Wave Spawner Layer ---

enum WaveState {
	WAITING, SPAWNING, WAVE_CLEAR, ALL_DONE,
}

const WAVE_STATE_NAMES: Array[String] = [
	"WAITING", "SPAWNING", "WAVE_CLEAR", "ALL_DONE",
]

const WAVE_TRANSITIONS: Array[Array] = [
	[WaveState.WAITING, WaveState.SPAWNING],
	[WaveState.SPAWNING, WaveState.WAVE_CLEAR],
	[WaveState.SPAWNING, WaveState.WAITING],   ## All groups spawned, wait for next wave
	[WaveState.SPAWNING, WaveState.ALL_DONE],  ## Last wave fully spawned, all enemies dead
	[WaveState.WAVE_CLEAR, WaveState.WAITING],  ## Next wave delay
	[WaveState.WAVE_CLEAR, WaveState.ALL_DONE],  ## Last wave cleared
]

const WAVE_FORBIDDEN: Array[Array] = [
	[WaveState.ALL_DONE, WaveState.SPAWNING],
	[WaveState.ALL_DONE, WaveState.WAITING],
	[WaveState.WAITING, WaveState.WAVE_CLEAR],
]


## --- Enemy Entity Layer (per enemy) ---

enum EnemyState {
	ALIVE, FROZEN, SHIELDED, MUTATED, PHASE_SHIFTED, DEAD, BREACHED,
}

const ENEMY_STATE_NAMES: Array[String] = [
	"ALIVE", "FROZEN", "SHIELDED", "MUTATED", "PHASE_SHIFTED", "DEAD",
	"BREACHED",
]

const ENEMY_TRANSITIONS: Array[Array] = [
	[EnemyState.ALIVE, EnemyState.FROZEN],
	[EnemyState.FROZEN, EnemyState.ALIVE],
	[EnemyState.ALIVE, EnemyState.SHIELDED],
	[EnemyState.SHIELDED, EnemyState.ALIVE],
	[EnemyState.ALIVE, EnemyState.MUTATED],
	[EnemyState.ALIVE, EnemyState.PHASE_SHIFTED],
	[EnemyState.PHASE_SHIFTED, EnemyState.ALIVE],
	[EnemyState.ALIVE, EnemyState.DEAD],
	[EnemyState.FROZEN, EnemyState.DEAD],
	[EnemyState.SHIELDED, EnemyState.DEAD],
	[EnemyState.MUTATED, EnemyState.DEAD],
	[EnemyState.ALIVE, EnemyState.BREACHED],
	[EnemyState.FROZEN, EnemyState.BREACHED],
	[EnemyState.SHIELDED, EnemyState.BREACHED],
	[EnemyState.MUTATED, EnemyState.BREACHED],
	[EnemyState.PHASE_SHIFTED, EnemyState.BREACHED],
]

const ENEMY_FORBIDDEN: Array[Array] = [
	[EnemyState.DEAD, EnemyState.ALIVE],
	[EnemyState.DEAD, EnemyState.FROZEN],
	[EnemyState.DEAD, EnemyState.SHIELDED],
	[EnemyState.DEAD, EnemyState.MUTATED],
	[EnemyState.BREACHED, EnemyState.ALIVE],
	[EnemyState.BREACHED, EnemyState.DEAD],
]


## --- Tower Entity Layer (per tower) ---

enum TowerState {
	ACTIVE, INACTIVE_NO_BATTERY, BUFFED, DEBUFFED,
}

const TOWER_STATE_NAMES: Array[String] = [
	"ACTIVE", "INACTIVE_NO_BATTERY", "BUFFED", "DEBUFFED",
]

const TOWER_TRANSITIONS: Array[Array] = [
	[TowerState.ACTIVE, TowerState.INACTIVE_NO_BATTERY],
	[TowerState.INACTIVE_NO_BATTERY, TowerState.ACTIVE],
	[TowerState.ACTIVE, TowerState.BUFFED],
	[TowerState.BUFFED, TowerState.ACTIVE],
	[TowerState.ACTIVE, TowerState.DEBUFFED],
	[TowerState.DEBUFFED, TowerState.ACTIVE],
	[TowerState.BUFFED, TowerState.DEBUFFED],
	[TowerState.DEBUFFED, TowerState.BUFFED],
	[TowerState.DEBUFFED, TowerState.INACTIVE_NO_BATTERY],  ## Power drain while debuffed
	[TowerState.BUFFED, TowerState.INACTIVE_NO_BATTERY],    ## Power drain while buffed
	[TowerState.INACTIVE_NO_BATTERY, TowerState.BUFFED],    ## Power restored while buff active
	[TowerState.INACTIVE_NO_BATTERY, TowerState.DEBUFFED],  ## Power restored while debuff active
]


## --- Audio Layer ---
## Uses AudioStateMachine.State directly (0-7)

const AUDIO_STATE_NAMES: Array[String] = [
	"SILENT", "MENU", "PREP", "COMBAT_LOW", "COMBAT_HIGH", "BOSS",
	"VICTORY", "DEFEAT",
]

const AUDIO_TRANSITIONS: Array[Array] = [
	[AudioStateMachine.State.SILENT, AudioStateMachine.State.MENU],
	[AudioStateMachine.State.MENU, AudioStateMachine.State.PREP],
	[AudioStateMachine.State.MENU, AudioStateMachine.State.SILENT],
	[AudioStateMachine.State.PREP, AudioStateMachine.State.COMBAT_LOW],
	[AudioStateMachine.State.PREP, AudioStateMachine.State.MENU],
	[AudioStateMachine.State.COMBAT_LOW, AudioStateMachine.State.COMBAT_HIGH],
	[AudioStateMachine.State.COMBAT_LOW, AudioStateMachine.State.PREP],
	[AudioStateMachine.State.COMBAT_HIGH, AudioStateMachine.State.COMBAT_LOW],
	[AudioStateMachine.State.COMBAT_HIGH, AudioStateMachine.State.BOSS],
	[AudioStateMachine.State.COMBAT_LOW, AudioStateMachine.State.VICTORY],
	[AudioStateMachine.State.COMBAT_HIGH, AudioStateMachine.State.VICTORY],
	[AudioStateMachine.State.COMBAT_LOW, AudioStateMachine.State.DEFEAT],
	[AudioStateMachine.State.COMBAT_HIGH, AudioStateMachine.State.DEFEAT],
	[AudioStateMachine.State.BOSS, AudioStateMachine.State.VICTORY],
	[AudioStateMachine.State.BOSS, AudioStateMachine.State.DEFEAT],
	[AudioStateMachine.State.VICTORY, AudioStateMachine.State.MENU],
	[AudioStateMachine.State.VICTORY, AudioStateMachine.State.SILENT],
	[AudioStateMachine.State.DEFEAT, AudioStateMachine.State.MENU],
	[AudioStateMachine.State.DEFEAT, AudioStateMachine.State.SILENT],
]


## --- Invariant Definitions ---
## Each returns an Array of bug report Dictionaries (empty = pass).
## These are static check functions, called by state_verifier.gd.


static func check_phase_invariants(gs: GameState, ctx: Dictionary) -> Array:
	var bugs: Array = []
	match gs.phase:
		Enums.GamePhase.PREP:
			if gs.enemies_alive != 0:
				bugs.append(_inv_bug("PREP but enemies_alive=%d" % gs.enemies_alive,
					"phase_prep_enemies", ctx))
			if gs.spawning_active:
				bugs.append(_inv_bug("PREP but spawning_active=true",
					"phase_prep_spawning", ctx))
		Enums.GamePhase.PLAYING:
			if gs.lives <= 0:
				bugs.append(_inv_bug("PLAYING but lives=%d" % gs.lives,
					"phase_playing_lives", ctx))
		Enums.GamePhase.WON:
			if gs.enemies_alive > 0:
				bugs.append(_inv_bug("WON but enemies_alive=%d" % gs.enemies_alive,
					"phase_won_enemies", ctx))
			if gs.lives <= 0:
				bugs.append(_inv_bug("WON but lives=%d" % gs.lives,
					"phase_won_lives", ctx))
		Enums.GamePhase.LOST:
			if gs.lives > 0:
				bugs.append(_inv_bug("LOST but lives=%d" % gs.lives,
					"phase_lost_lives", ctx))
	return bugs


static func check_wave_invariants(gs: GameState, ctx: Dictionary) -> Array:
	var bugs: Array = []
	var wave_state := get_wave_state(gs)

	match wave_state:
		WaveState.WAITING:
			if gs.spawning_active:
				bugs.append(_inv_bug("WAITING but spawning_active=true",
					"wave_waiting_spawning", ctx))
		WaveState.SPAWNING:
			if not gs.spawning_active:
				bugs.append(_inv_bug("SPAWNING but spawning_active=false",
					"wave_spawning_inactive", ctx))
			if gs.current_wave > gs.wave_defs.size():
				bugs.append(_inv_bug("SPAWNING but wave %d > total %d" % [
					gs.current_wave, gs.wave_defs.size()],
					"wave_spawning_overflow", ctx))
		WaveState.ALL_DONE:
			if gs.enemies_alive > 0 and gs.phase != Enums.GamePhase.LOST:
				bugs.append(_inv_bug("ALL_DONE but enemies_alive=%d" % gs.enemies_alive,
					"wave_done_enemies", ctx))
	return bugs


static func check_enemy_invariants(enemy: Node2D, ctx: Dictionary) -> Array:
	var bugs: Array = []
	if enemy.is_queued_for_deletion():
		return bugs

	var state := get_enemy_state(enemy)

	match state:
		EnemyState.FROZEN:
			if enemy.status.get("freeze_timer", 0.0) <= 0:
				bugs.append(_inv_bug("FROZEN enemy but freeze_timer<=0",
					"enemy_frozen_timer", ctx))
		EnemyState.DEAD:
			bugs.append(_inv_bug("DEAD enemy (hp=%.1f) not removed" % enemy.current_hp,
				"enemy_zombie", ctx))
		EnemyState.SHIELDED:
			## shielded=true (periodic ability) OR shield>0 (HP pool) — both valid
			if not enemy.shielded and enemy.shield <= 0:
				bugs.append(_inv_bug("SHIELDED enemy but shielded=false and shield<=0",
					"enemy_shield_zero", ctx))
	return bugs


static func check_tower_invariants(tower: Node2D, gs: GameState,
		ctx: Dictionary) -> Array:
	var bugs: Array = []
	if tower.is_queued_for_deletion():
		return bugs

	var state := get_tower_state(tower, gs)
	var tdef: TowerDef = GameData.get_tower_tier_def(tower.tower_type, tower.tier)

	if state == TowerState.INACTIVE_NO_BATTERY:
		if tdef and not tdef.battery_drain:
			bugs.append(_inv_bug("INACTIVE tower %s but not a drain tower" %
				tdef.tower_name, "tower_inactive_no_drain", ctx))

	## Grid position consistency
	var gx: int = tower.grid_x
	var gy: int = tower.grid_y
	if GameState.grid_in_bounds(gx, gy):
		var idx: int = gy * GameState.GRID_COLS + gx
		if gs.grid[idx] != 2:
			bugs.append(_inv_bug("Tower at (%d,%d) but grid=%d" % [
				gx, gy, gs.grid[idx]], "tower_grid_desync", ctx))
	return bugs


## --- State Detection Helpers ---
## Determine current state from game data.


static func get_phase_state(gs: GameState) -> int:
	return gs.phase  ## Direct mapping: Enums.GamePhase matches PhaseState


static func get_wave_state(gs: GameState) -> int:
	if gs.phase == Enums.GamePhase.PREP:
		return WaveState.WAITING
	if gs.current_wave >= gs.wave_defs.size() and gs.enemies_alive <= 0:
		return WaveState.ALL_DONE
	if gs.spawning_active:
		return WaveState.SPAWNING
	if gs.enemies_alive > 0:
		return WaveState.WAVE_CLEAR  ## Between waves, enemies still alive
	return WaveState.WAITING


static func get_enemy_state(enemy: Node2D) -> int:
	if enemy.current_hp <= 0:
		return EnemyState.DEAD
	if enemy.status.get("frozen", false) and enemy.status.get("freeze_timer", 0.0) > 0:
		return EnemyState.FROZEN
	if enemy.shielded or enemy.shield > 0:
		return EnemyState.SHIELDED
	if enemy.mutated:
		return EnemyState.MUTATED
	if enemy.phase > 0 and enemy.status.get("phase_shifted", false):
		return EnemyState.PHASE_SHIFTED
	return EnemyState.ALIVE


static func get_tower_state(tower: Node2D, gs: GameState) -> int:
	if not tower.active:
		return TowerState.INACTIVE_NO_BATTERY
	if tower.buff_timer > 0:
		return TowerState.BUFFED
	if tower.fire_rate_debuff_timer > 0 or tower.range_debuff_timer > 0:
		return TowerState.DEBUFFED
	return TowerState.ACTIVE


## --- Transition Validation ---


static func is_valid_transition(layer: int, from_state: int,
		to_state: int) -> bool:
	if from_state == to_state:
		return true  ## Self-transition always valid (no change)
	var transitions := _get_transitions(layer)
	for t in transitions:
		if t[0] == from_state and t[1] == to_state:
			return true
	return false


static func is_forbidden_transition(layer: int, from_state: int,
		to_state: int) -> bool:
	var forbidden := _get_forbidden(layer)
	for t in forbidden:
		if t[0] == from_state and t[1] == to_state:
			return true
	return false


static func get_state_name(layer: int, state: int) -> String:
	var names := _get_state_names(layer)
	if state >= 0 and state < names.size():
		return names[state]
	return "UNKNOWN(%d)" % state


static func get_state_count(layer: int) -> int:
	return _get_state_names(layer).size()


static func get_transition_count(layer: int) -> int:
	return _get_transitions(layer).size()


## --- Private Helpers ---


static func _get_transitions(layer: int) -> Array:
	match layer:
		Layer.SCENE: return SCENE_TRANSITIONS
		Layer.GAME_PHASE: return PHASE_TRANSITIONS
		Layer.UI: return UI_TRANSITIONS
		Layer.WAVE_SPAWNER: return WAVE_TRANSITIONS
		Layer.ENEMY: return ENEMY_TRANSITIONS
		Layer.TOWER: return TOWER_TRANSITIONS
		Layer.AUDIO: return AUDIO_TRANSITIONS
	return []


static func _get_forbidden(layer: int) -> Array:
	match layer:
		Layer.GAME_PHASE: return PHASE_FORBIDDEN
		Layer.WAVE_SPAWNER: return WAVE_FORBIDDEN
		Layer.ENEMY: return ENEMY_FORBIDDEN
	return []


static func _get_state_names(layer: int) -> Array[String]:
	match layer:
		Layer.SCENE: return SCENE_STATE_NAMES
		Layer.GAME_PHASE: return PHASE_STATE_NAMES
		Layer.UI: return UI_STATE_NAMES
		Layer.WAVE_SPAWNER: return WAVE_STATE_NAMES
		Layer.ENEMY: return ENEMY_STATE_NAMES
		Layer.TOWER: return TOWER_STATE_NAMES
		Layer.AUDIO: return AUDIO_STATE_NAMES
	return []


static func _inv_bug(title: String, bug_id: String,
		ctx: Dictionary) -> Dictionary:
	return {
		"title": title,
		"bug_id": bug_id,
		"severity": _BugReport.Severity.HIGH,
		"category": _BugReport.Category.LOGIC,
		"context": ctx,
	}
