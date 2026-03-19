extends RefCounted

## Abstract base class for all autoplay bots.
## Subclasses override get_actions() to return decisions for the current state.

const _BotAction := preload("res://tools/autoplay/bot_action.gd")

## Enable verbose debug output for bot decisions.
var _debug: bool = false


## Called at each decision point. Returns an array of actions to execute.
func get_actions(_gs: GameState, _metrics: RefCounted) -> Array:
	return []


## Called when a new wave begins. Bots can prepare strategy here.
func on_wave_start(_gs: GameState, _wave_num: int) -> void:
	pass


## Called when the game ends. Bots can finalize metrics here.
func on_game_end(_gs: GameState, _won: bool) -> void:
	pass
