extends RefCounted

## Translates BotAction into game scene method calls for visual bot playthrough.
## Instead of synthesizing InputEvents, directly calls game scene methods.
## This ensures the full rendering pipeline runs while remaining reliable.

const _BotAction := preload("res://tools/autoplay/bot_action.gd")

## Decision context logged for the overlay
var last_action_text: String = ""
var last_action_success: bool = false


func execute_action(game_scene: Node, action: RefCounted) -> bool:
	last_action_text = str(action)
	last_action_success = false

	match action.type:
		_BotAction.Type.PLACE:
			last_action_success = _do_place(game_scene, action)
		_BotAction.Type.UPGRADE:
			last_action_success = _do_upgrade(game_scene, action)
		_BotAction.Type.SELL:
			last_action_success = _do_sell(game_scene, action)
		_BotAction.Type.USE_ABILITY:
			last_action_success = _do_ability(game_scene, action)
		_BotAction.Type.SKIP:
			last_action_success = true

	return last_action_success


func _do_place(game: Node, action: RefCounted) -> bool:
	var gs: GameState = game.gs
	if gs == null:
		return false

	## Select tower type via the game's button handler
	game._on_tower_btn_pressed(action.tower_type)

	## Verify cell is buildable
	var gx: int = action.grid_x
	var gy: int = action.grid_y
	if not GameState.grid_in_bounds(gx, gy):
		return false
	var idx: int = gy * GameState.GRID_COLS + gx
	if gs.grid[idx] != 0:
		return false

	## Check cost
	var tdef: TowerDef = GameData.get_tower_def(action.tower_type)
	if tdef == null or gs.gold < tdef.gold_cost:
		return false

	## Place via game scene method
	game._place_tower(gx, gy, action.tower_type)
	return true


func _do_upgrade(game: Node, action: RefCounted) -> bool:
	var gs: GameState = game.gs
	if gs == null:
		return false

	## Find tower at grid position
	var tower: Node2D = _find_tower_at(gs, action.grid_x, action.grid_y)
	if tower == null:
		return false

	## Upgrade via game scene method
	game._upgrade_tower(tower, action.target_tier)
	return tower.tier == action.target_tier


func _do_sell(game: Node, action: RefCounted) -> bool:
	var gs: GameState = game.gs
	if gs == null:
		return false

	## Verify tower exists at position
	var tower: Node2D = _find_tower_at(gs, action.grid_x, action.grid_y)
	if tower == null:
		return false

	game._sell_tower_at(action.grid_x, action.grid_y)
	return true


func _do_ability(game: Node, action: RefCounted) -> bool:
	## Ability usage requires AbilityManager integration
	## For now, mark as not implemented — abilities are less critical for visual bot
	return false


func _find_tower_at(gs: GameState, gx: int, gy: int) -> Node2D:
	for tower in gs.get_towers():
		if tower.is_queued_for_deletion():
			continue
		if tower.grid_x == gx and tower.grid_y == gy:
			return tower
	return null
