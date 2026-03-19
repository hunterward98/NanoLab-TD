extends Node

## Genetic algorithm runner.
## Run: godot --headless --path ~/games --scene res://tools/autoplay/runner/genetic_runner.tscn
##   -- --level=1 --generations=100 --population=50 --output=tools/autoplay/results/

const _GeneticBot := preload("res://tools/autoplay/genetic/genetic_bot.gd")

var _level: int = 1
var _generations: int = 100
var _population: int = 50
var _output_dir: String = "res://tools/autoplay/results"


func _ready() -> void:
	_parse_args()
	print("=== NanoLab TD Genetic Optimizer ===")
	print("Level: %d | Pop: %d | Gen: %d" % [_level, _population, _generations])

	var bot: RefCounted = _GeneticBot.new()
	bot.population_size = _population
	bot.generations = _generations

	var result: Dictionary = bot.run(self, _level)

	var status := "%d★" % result.stars if result.won else "LOST"
	print("\n--- Best Solution ---")
	print("  Result: %s | Fitness: %.0f" % [status, result.fitness])
	print("  Gold: %d | Lives: %d | Frames: %d" % [
		result.gold_left, result.lives_left, result.frames])

	## Write solution file
	_write_solution(result)

	get_tree().quit()


func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--level="):
			_level = int(arg.substr(8))
		elif arg.begins_with("--generations="):
			_generations = int(arg.substr(14))
		elif arg.begins_with("--population="):
			_population = int(arg.substr(13))
		elif arg.begins_with("--output="):
			_output_dir = arg.substr(9)


func _write_solution(result: Dictionary) -> void:
	var output_path := _output_dir + "/genetic_level_%d.json" % _level
	if output_path.begins_with("res://"):
		output_path = ProjectSettings.globalize_path(output_path)

	var data := {
		"level": result.level,
		"won": result.won,
		"stars": result.stars,
		"fitness": result.fitness,
		"solution": result.solution,
		"timestamp": Time.get_datetime_string_from_system(true),
	}

	var dir := output_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)

	var json_str := JSON.stringify(data, "  ")
	var file := FileAccess.open(output_path, FileAccess.WRITE)
	if file:
		file.store_string(json_str)
		file.close()
		print("  Solution written to: %s" % output_path)
	else:
		print("  WARNING: Could not write to: %s" % output_path)
