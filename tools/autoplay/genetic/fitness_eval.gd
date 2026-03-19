extends RefCounted

## Multi-objective fitness evaluation for genetic algorithm.

const _Self := preload("res://tools/autoplay/genetic/fitness_eval.gd")


static func evaluate(result: Dictionary) -> float:
	## Higher is better.
	## Weights: winning >> stars > lives > economy > efficiency
	var fitness := 0.0

	if result.won:
		fitness += 10000.0  ## Winning is paramount
		fitness += result.stars * 1000.0
		fitness += result.lives_left * 50.0
		fitness += result.gold_left * 0.5
	else:
		## Partial credit: survived longer = better
		fitness += result.enemies_killed * 10.0
		fitness += result.lives_left * 100.0  ## Lives remaining when lost

	## Efficiency bonuses
	var metrics: Dictionary = result.get("metrics", {})
	var placements: Array = metrics.get("tower_placements", [])
	if placements.size() > 0:
		## Fewer towers = more efficient
		fitness -= placements.size() * 5.0
		## Variety bonus
		var types_used: Dictionary = {}
		for p in placements:
			types_used[p.type] = true
		fitness += types_used.size() * 20.0

	## Frame penalty (faster wins = better)
	fitness -= result.frames * 0.01

	return fitness


static func compare(a: Dictionary, b: Dictionary) -> bool:
	## Returns true if a is better than b. For sorting.
	return a.fitness > b.fitness
