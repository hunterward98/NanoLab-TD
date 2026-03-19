extends RefCounted

## Chromosome: ordered list of (wave, action) genes for a level playthrough.
## Each gene specifies when to act (wave) and what to do (place/upgrade tower).

const _BotAction := preload("res://tools/autoplay/bot_action.gd")
const _Self := preload("res://tools/autoplay/genetic/genome.gd")

var genes: Array = []  ## Array of {wave: int, action: RefCounted (BotAction)}


static func create_random(level_num: int, gene_count: int = 8) -> RefCounted:
	var g: RefCounted = _Self.new()
	var level: LevelDef = LevelDB.get_level(level_num)
	var total_waves: int = level.waves.size()
	var buildable: Array = _find_buildable(level)

	for i in gene_count:
		var wave: int = randi_range(0, total_waves - 1)
		var action: RefCounted = _random_action(buildable)
		g.genes.append({"wave": wave, "action": action})

	## Sort by wave so placements happen in order
	g.genes.sort_custom(func(a, b): return a.wave < b.wave)
	return g


static func crossover(parent_a: RefCounted, parent_b: RefCounted) -> RefCounted:
	## Two-point crossover on gene arrays
	var child: RefCounted = _Self.new()
	var len_a: int = parent_a.genes.size()
	var len_b: int = parent_b.genes.size()
	if len_a == 0 and len_b == 0:
		return child

	var p1: int = randi_range(0, len_a)
	var p2: int = randi_range(0, len_a)
	if p1 > p2:
		var tmp := p1; p1 = p2; p2 = tmp

	## Take genes from parent_a outside the cut points, parent_b inside
	for i in p1:
		if i < len_a:
			child.genes.append(parent_a.genes[i].duplicate())
	for i in range(p1, p2):
		if i < len_b:
			child.genes.append(parent_b.genes[i].duplicate())
		elif i < len_a:
			child.genes.append(parent_a.genes[i].duplicate())
	for i in range(p2, len_a):
		child.genes.append(parent_a.genes[i].duplicate())

	child.genes.sort_custom(func(a, b): return a.wave < b.wave)
	return child


func mutate(level_num: int, rate: float = 0.3) -> void:
	var level: LevelDef = LevelDB.get_level(level_num)
	var total_waves: int = level.waves.size()
	var buildable: Array = _find_buildable(level)

	for i in genes.size():
		if randf() >= rate:
			continue
		var roll := randf()
		if roll < 0.30:
			## Swap tower type
			genes[i].action = _random_action(buildable)
		elif roll < 0.55:
			## Move to different cell
			if not buildable.is_empty():
				var cell: Vector2i = buildable[randi_range(0, buildable.size() - 1)]
				genes[i].action.grid_x = cell.x
				genes[i].action.grid_y = cell.y
		elif roll < 0.70:
			## Add a new gene
			var wave: int = randi_range(0, total_waves - 1)
			genes.insert(i, {"wave": wave, "action": _random_action(buildable)})
		elif roll < 0.85:
			## Remove this gene
			genes.remove_at(i)
			return  ## Array modified, stop iterating
		else:
			## Change wave timing
			genes[i].wave = randi_range(0, total_waves - 1)

	genes.sort_custom(func(a, b): return a.wave < b.wave)


func duplicate_genome() -> RefCounted:
	var g: RefCounted = _Self.new()
	for gene in genes:
		g.genes.append(gene.duplicate())
	return g


static func _find_buildable(level: LevelDef) -> Array:
	## Returns buildable cells as Vector2i array
	var gs := GameState.new()
	gs.init_grid()
	## Mark path cells
	for pdef in level.paths:
		for wp in pdef:
			var gx: int = wp[0]
			var gy: int = wp[1]
			if GameState.grid_in_bounds(gx, gy):
				gs.grid[gy * GameState.GRID_COLS + gx] = 1
	for bc in level.blocked_cells:
		var bx: int = bc[0]
		var by: int = bc[1]
		if GameState.grid_in_bounds(bx, by):
			gs.grid[by * GameState.GRID_COLS + bx] = 3
	var result: Array = []
	for gy in GameState.GRID_ROWS:
		for gx in GameState.GRID_COLS:
			if gs.grid[gy * GameState.GRID_COLS + gx] == 0:
				result.append(Vector2i(gx, gy))
	return result


static func _random_action(buildable: Array) -> RefCounted:
	if buildable.is_empty():
		return _BotAction.skip()
	var cell: Vector2i = buildable[randi_range(0, buildable.size() - 1)]
	## Pick from the 4 starting tower types mostly, with some chance of others
	var available_types: Array[int] = [0, 1, 2, 3]  ## Default unlocked
	for i in range(4, Enums.TowerType.COUNT):
		if randf() < 0.2:
			available_types.append(i)
	var ttype: int = available_types[randi_range(0, available_types.size() - 1)]
	return _BotAction.place(ttype, cell.x, cell.y)
