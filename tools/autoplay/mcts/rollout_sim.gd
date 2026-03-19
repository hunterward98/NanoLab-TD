extends RefCounted

## Fast rollout simulation using heuristic policy.
## Used by MCTS to estimate value of a game state.

const _SimHarness := preload("res://tools/autoplay/sim_harness.gd")
const _HeuristicBot := preload("res://tools/autoplay/heuristic/heuristic_bot.gd")
const _StateSnapshot := preload("res://tools/autoplay/state_snapshot.gd")


static func rollout(parent: Node, level_num: int,
		snapshot: RefCounted) -> float:
	## Run from snapshot to completion using heuristic bot, return reward.
	var harness: RefCounted = _SimHarness.new()
	harness.init_level(parent, level_num)
	snapshot.restore(harness.gs)

	var bot: RefCounted = _HeuristicBot.new()
	var dt := 1.0 / 60.0
	var max_frames := 60 * 60 * 5  ## 5 minutes
	var last_wave: int = harness.gs.current_wave - 1

	for frame in max_frames:
		if harness.gs.current_wave != last_wave:
			last_wave = harness.gs.current_wave
			bot.on_wave_start(harness.gs, last_wave)
			_execute_bot(harness, bot)

		harness.step(dt)

		if harness.is_done():
			break

	var reward := _calc_reward(harness.gs)
	harness.cleanup()
	return reward


static func _execute_bot(harness: RefCounted, bot: RefCounted) -> void:
	for _attempt in 15:
		var actions: Array = bot.get_actions(harness.gs, harness.metrics)
		if actions.is_empty():
			break
		var any := false
		for action in actions:
			if harness.execute_action(action):
				any = true
		if not any:
			break


static func _calc_reward(gs: GameState) -> float:
	## Reward in [0, 1] range.
	var reward := 0.0
	if gs.phase == Enums.GamePhase.WON:
		reward = 0.6 + (gs.star_rating / 3.0) * 0.2
		if gs.lives_max > 0:
			reward += (float(gs.lives) / float(gs.lives_max)) * 0.1
		reward += minf(float(gs.gold) / 1000.0, 1.0) * 0.1
	else:
		## Partial reward based on progress
		if gs.total_waves > 0:
			reward = (float(gs.current_wave) / float(gs.total_waves)) * 0.4
		reward += minf(float(gs.enemies_killed) / 50.0, 1.0) * 0.1
	return clampf(reward, 0.0, 1.0)
