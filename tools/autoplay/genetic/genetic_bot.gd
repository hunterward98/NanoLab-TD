extends RefCounted

## Genetic algorithm for evolving tower placement strategies.
## Population of genomes, evaluated via headless simulation,
## with selection, crossover, and mutation across generations.

const _SimHarness := preload("res://tools/autoplay/sim_harness.gd")
const _BotAction := preload("res://tools/autoplay/bot_action.gd")
const _Genome := preload("res://tools/autoplay/genetic/genome.gd")
const _FitnessEval := preload("res://tools/autoplay/genetic/fitness_eval.gd")

var population_size: int = 50
var generations: int = 100
var elite_count: int = 5
var tournament_size: int = 5
var mutation_rate: float = 0.3
var gene_count: int = 8

var best_genome: RefCounted = null
var best_fitness: float = -INF
var best_result: Dictionary = {}


func run(parent: Node, level_num: int) -> Dictionary:
	print("    GA: pop=%d gen=%d level=%d" % [population_size, generations, level_num])

	## Initialize population
	var pop: Array = []
	for i in population_size:
		pop.append(_Genome.create_random(level_num, gene_count))

	for gen in generations:
		## Evaluate fitness
		var evaluated: Array = []
		for genome in pop:
			var result := _simulate(parent, level_num, genome)
			var fitness := _FitnessEval.evaluate(result)
			evaluated.append({"genome": genome, "fitness": fitness, "result": result})

			if fitness > best_fitness:
				best_fitness = fitness
				best_genome = genome.duplicate_genome()
				best_result = result

		## Sort by fitness (best first)
		evaluated.sort_custom(func(a, b): return a.fitness > b.fitness)

		## Progress report every 10 generations
		if gen % 10 == 0 or gen == generations - 1:
			var top: Dictionary = evaluated[0]
			var status := "%d★" % top.result.stars if top.result.won else "LOST"
			print("    Gen %d: best=%.0f (%s) avg=%.0f" % [
				gen, top.fitness, status,
				_avg_fitness(evaluated)])

		## Early termination: 3-star solution found
		if evaluated[0].result.get("won", false) and evaluated[0].result.get("stars", 0) >= 3:
			print("    3★ solution found at generation %d!" % gen)
			break

		## Next generation
		var next_pop: Array = []

		## Elitism: carry top genomes forward
		for i in elite_count:
			next_pop.append(evaluated[i].genome.duplicate_genome())

		## Fill rest with crossover + mutation
		while next_pop.size() < population_size:
			var parent_a := _tournament_select(evaluated)
			var parent_b := _tournament_select(evaluated)
			var child := _Genome.crossover(parent_a, parent_b)
			child.mutate(level_num, mutation_rate)
			next_pop.append(child)

		pop = next_pop

	## Return best result
	var summary := {
		"level": level_num,
		"won": best_result.get("won", false),
		"stars": best_result.get("stars", 0),
		"gold_left": best_result.get("gold_left", 0),
		"lives_left": best_result.get("lives_left", 0),
		"frames": best_result.get("frames", 0),
		"fitness": best_fitness,
		"generations_run": generations,
		"solution": _genome_to_solution(best_genome, level_num),
	}
	return summary


func _simulate(parent: Node, level_num: int, genome: RefCounted) -> Dictionary:
	var harness: RefCounted = _SimHarness.new()
	harness.init_level(parent, level_num)

	var dt := 1.0 / 60.0
	var max_frames := 60 * 60 * 10  ## 10 minutes
	var gene_index := 0
	var last_wave := -1

	## Execute genes at their designated waves
	for frame in max_frames:
		## Check wave transitions and execute genes
		if harness.gs.current_wave != last_wave:
			last_wave = harness.gs.current_wave
			while gene_index < genome.genes.size():
				var gene: Dictionary = genome.genes[gene_index]
				if gene.wave > last_wave:
					break
				harness.execute_action(gene.action)
				gene_index += 1

		harness.step(dt)

		if harness.is_done():
			break

	var result: Dictionary = harness.get_result()
	harness.cleanup()
	return result


func _tournament_select(evaluated: Array) -> RefCounted:
	var best_idx := randi_range(0, evaluated.size() - 1)
	for _i in tournament_size - 1:
		var idx := randi_range(0, evaluated.size() - 1)
		if evaluated[idx].fitness > evaluated[best_idx].fitness:
			best_idx = idx
	return evaluated[best_idx].genome


func _avg_fitness(evaluated: Array) -> float:
	var total := 0.0
	for e in evaluated:
		total += e.fitness
	return total / maxf(evaluated.size(), 1.0)


func _genome_to_solution(genome: RefCounted, level_num: int) -> Array:
	## Convert genome to solution JSON format compatible with balance_verify
	var solution: Array = []
	if genome == null:
		return solution
	for gene in genome.genes:
		var action: RefCounted = gene.action
		if action.type == _BotAction.Type.PLACE:
			solution.append({
				"wave": gene.wave,
				"action": "place",
				"tower_type": action.tower_type,
				"grid_x": action.grid_x,
				"grid_y": action.grid_y,
			})
		elif action.type == _BotAction.Type.UPGRADE:
			solution.append({
				"wave": gene.wave,
				"action": "upgrade",
				"grid_x": action.grid_x,
				"grid_y": action.grid_y,
				"tier": action.target_tier,
			})
		elif action.type == _BotAction.Type.SELL:
			solution.append({
				"wave": gene.wave,
				"action": "sell",
				"grid_x": action.grid_x,
				"grid_y": action.grid_y,
			})
	return solution
