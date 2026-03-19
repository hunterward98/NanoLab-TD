extends RefCounted

## Monte Carlo Tree Search for tower defense strategy.
## At each decision point, runs MCTS iterations to choose the best action.

const _SimHarness := preload("res://tools/autoplay/sim_harness.gd")
const _BotAction := preload("res://tools/autoplay/bot_action.gd")
const _MCTSNode := preload("res://tools/autoplay/mcts/mcts_node.gd")
const _RolloutSim := preload("res://tools/autoplay/mcts/rollout_sim.gd")
const _StateSnapshot := preload("res://tools/autoplay/state_snapshot.gd")
const _HeuristicHelpers := preload("res://tools/autoplay/heuristic/heuristic_helpers.gd")

var iterations: int = 200
var _parent: Node


func run(parent: Node, level_num: int) -> Dictionary:
	_parent = parent
	print("    MCTS: iterations=%d level=%d" % [iterations, level_num])

	var harness: RefCounted = _SimHarness.new()
	harness.init_level(parent, level_num)

	var dt := 1.0 / 60.0
	var max_frames := 60 * 60 * 10
	var last_wave := -1
	var decision_count := 0
	const DECISION_INTERVAL := 300  ## Every 5 seconds

	for frame in max_frames:
		## Decision at wave boundaries
		if harness.gs.current_wave != last_wave:
			last_wave = harness.gs.current_wave
			var actions := _mcts_decide(harness, level_num)
			for action in actions:
				harness.execute_action(action)
			decision_count += 1

		harness.step(dt)

		if harness.is_done():
			break

	var result: Dictionary = harness.get_result()
	result["decisions"] = decision_count
	print("    MCTS: %s (%d decisions)" % [
		"%d★" % result.stars if result.won else "LOST", decision_count])
	harness.cleanup()
	return result


func _mcts_decide(harness: RefCounted, level_num: int) -> Array:
	## Run MCTS iterations from current state, return best actions.
	var root: RefCounted = _MCTSNode.new()
	root.untried_actions = _generate_actions(harness.gs)

	if root.untried_actions.is_empty():
		return []

	var snapshot: RefCounted = _StateSnapshot.capture(harness.gs)

	for _iter in iterations:
		var node := root

		## Selection: walk tree using UCB1
		while not node.is_leaf() and node.is_fully_expanded():
			node = node.best_child()

		## Expansion: try an untried action
		if not node.is_fully_expanded() and not node.untried_actions.is_empty():
			var action: RefCounted = node.untried_actions.pop_back()
			node = node.add_child(action)

		## Simulation: rollout from this node
		var sim_snap: RefCounted = _apply_action_chain(snapshot, node, harness.gs)
		var reward := _RolloutSim.rollout(_parent, level_num, sim_snap)

		## Backpropagation
		while node != null:
			node.visits += 1
			node.total_reward += reward
			node = node.parent

	## Choose best action (most visited)
	var best: RefCounted = root.most_visited_child()
	if best and best.action:
		return [best.action]
	return []


func _apply_action_chain(base_snap: RefCounted, leaf: RefCounted,
		gs: GameState) -> RefCounted:
	## Collect actions from root to leaf, apply to snapshot copy
	var actions: Array = []
	var node := leaf
	while node.parent != null:
		if node.action:
			actions.push_front(node.action)
		node = node.parent

	## Create a temporary harness to apply actions
	var harness: RefCounted = _SimHarness.new()
	harness.init_level(_parent, 1)  ## Dummy init
	base_snap.restore(harness.gs)
	## Copy paths from original gs since snapshot doesn't store them
	harness.gs.paths = gs.paths
	harness.gs.wave_defs = gs.wave_defs
	harness.gs.total_waves = gs.total_waves

	for action in actions:
		harness.execute_action(action)

	var result: RefCounted = _StateSnapshot.capture(harness.gs)
	harness.cleanup()
	return result


func _generate_actions(gs: GameState) -> Array:
	## Generate candidate actions for the current state.
	var actions: Array = []

	## Always include skip
	actions.append(_BotAction.skip())

	## Find buildable cells near paths
	var buildable := _HeuristicHelpers.find_buildable_cells(gs)

	## Limit to best 6 cells by score
	var scored: Array = []
	for cell in buildable:
		var score: float = _HeuristicHelpers.score_cell(gs, cell.x, cell.y)
		scored.append({"cell": cell, "score": score})
	scored.sort_custom(func(a, b): return a.score > b.score)

	var top_cells: Array = []
	for i in mini(scored.size(), 6):
		top_cells.append(scored[i].cell)

	## Generate place actions for affordable tower types
	var affordable_types: Array = []
	for ttype in Enums.TowerType.COUNT:
		var tdef: TowerDef = GameData.get_tower_def(ttype)
		if tdef.gold_cost <= gs.gold:
			affordable_types.append(ttype)

	## Limit tower types to 4 most relevant
	affordable_types = affordable_types.slice(0, mini(affordable_types.size(), 4))

	for cell in top_cells:
		for ttype in affordable_types:
			actions.append(_BotAction.place(ttype, cell.x, cell.y))

	## Upgrade actions for existing towers
	for tower in gs.get_towers():
		if tower.is_queued_for_deletion():
			continue
		if tower.tier < Enums.UPGRADE_TIER2:
			var next_def: TowerDef = GameData.get_tower_tier_def(
				tower.tower_type, Enums.UPGRADE_TIER2)
			if next_def and next_def.gold_cost <= gs.gold:
				actions.append(_BotAction.upgrade(
					tower.grid_x, tower.grid_y, Enums.UPGRADE_TIER2))

	return actions
