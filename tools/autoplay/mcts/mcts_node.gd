extends RefCounted

## Tree node for Monte Carlo Tree Search.
## Tracks visit count, cumulative reward, and children.

const _Self := preload("res://tools/autoplay/mcts/mcts_node.gd")
const _BotAction := preload("res://tools/autoplay/bot_action.gd")

var action: RefCounted = null  ## BotAction that led to this node
var parent: RefCounted = null  ## _Self
var children: Array = []       ## Array of _Self
var visits: int = 0
var total_reward: float = 0.0
var untried_actions: Array = []  ## Array of BotAction


func ucb1(c: float = 1.414) -> float:
	if visits == 0:
		return INF
	var exploit := total_reward / float(visits)
	var explore := c * sqrt(log(float(parent.visits)) / float(visits))
	return exploit + explore


func best_child(c: float = 1.414) -> RefCounted:
	var best: RefCounted = null
	var best_val := -INF
	for child in children:
		var val: float = child.ucb1(c)
		if val > best_val:
			best_val = val
			best = child
	return best


func most_visited_child() -> RefCounted:
	var best: RefCounted = null
	var best_visits := -1
	for child in children:
		if child.visits > best_visits:
			best_visits = child.visits
			best = child
	return best


func add_child(child_action: RefCounted) -> RefCounted:
	var child: RefCounted = _Self.new()
	child.action = child_action
	child.parent = self
	children.append(child)
	return child


func is_leaf() -> bool:
	return children.is_empty()


func is_fully_expanded() -> bool:
	return untried_actions.is_empty()
