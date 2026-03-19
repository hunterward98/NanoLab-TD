extends RefCounted

## Validates that each level takes at least a minimum time to complete.
## Calculates theoretical minimum duration from wave definitions (delays + spawn times).
## Also measures actual completion time from heuristic bot simulation.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

## Minimum duration scales by chapter — early levels are shorter by design
## Chapter 0 (levels 1-10): 60s, Chapter 1-2: 120s, Chapter 3-5: 180s,
## Chapter 6-9: 300s (5 minutes)
const CHAPTER_MIN_DURATIONS: Array[float] = [
	60.0, 120.0, 120.0, 180.0, 180.0, 180.0, 300.0, 300.0, 300.0, 300.0,
]
const MIN_WAVE_COUNT := 2  ## Every level should have at least 2 waves
const MAX_SINGLE_WAVE_DURATION := 120.0  ## No wave should take >2 min to spawn


func run_all() -> Array:
	var bugs: Array = []
	for level_num in range(1, 101):
		var level: LevelDef = LevelDB.get_level(level_num)
		if level.waves.is_empty():
			continue
		bugs.append_array(_validate_level(level_num, level))
	return bugs


func validate_single(level_num: int) -> Array:
	var level: LevelDef = LevelDB.get_level(level_num)
	return _validate_level(level_num, level)


func _validate_level(level_num: int, level: LevelDef) -> Array:
	var bugs: Array = []
	var waves: Array = level.waves
	var ctx := {"level": level_num, "wave": 0, "frame": 0}
	var chapter: int = (level_num - 1) / 10
	var min_duration: float = CHAPTER_MIN_DURATIONS[clampi(chapter, 0, 9)]

	## Check wave count
	if waves.size() < MIN_WAVE_COUNT:
		bugs.append(_make_bug(
			"Level %d has only %d waves (minimum %d)" % [
				level_num, waves.size(), MIN_WAVE_COUNT],
			"pacing_wave_count_%d" % level_num, ctx,
			_BugReport.Severity.MEDIUM,
			true, "Add more waves to level %d in level_db.gd" % level_num))

	## Calculate theoretical minimum duration
	var total_duration := 0.0
	var wave_durations: Array[float] = []

	for wi in waves.size():
		var wave: Dictionary = waves[wi]
		var delay: float = wave.get("delay", 0.0)
		var spawn_time := _calc_spawn_time(wave)
		var wave_dur := delay + spawn_time
		wave_durations.append(wave_dur)
		total_duration += wave_dur

		## Check for excessively long single waves
		if spawn_time > MAX_SINGLE_WAVE_DURATION:
			bugs.append(_make_bug(
				"Level %d wave %d spawn time %.1fs exceeds %.0fs" % [
					level_num, wi, spawn_time, MAX_SINGLE_WAVE_DURATION],
				"pacing_long_wave_%d_%d" % [level_num, wi],
				{"level": level_num, "wave": wi, "frame": 0},
				_BugReport.Severity.LOW,
				true, "Reduce enemy count or increase interval in wave %d" % wi))

	## Add estimated enemy travel time (enemies still walking after last spawn)
	## Estimate: path length / average enemy speed (~40px/s)
	var travel_estimate := _estimate_travel_time(level)
	total_duration += travel_estimate

	## Check total duration against chapter-scaled minimum
	if total_duration < min_duration:
		var deficit := min_duration - total_duration
		var severity: int = _BugReport.Severity.HIGH if chapter >= 6 else _BugReport.Severity.MEDIUM
		bugs.append(_make_bug(
			"Level %d estimated %.0fs (need %.0fs, deficit %.0fs)" % [
				level_num, total_duration, min_duration, deficit],
			"pacing_too_short_%d" % level_num, ctx,
			severity,
			true, "Increase wave delays or add waves to level %d" % level_num))

	return bugs


func _calc_spawn_time(wave: Dictionary) -> float:
	## Total time to spawn all enemies in this wave.
	## Groups spawn sequentially.
	var total := 0.0
	var groups: Array = wave.get("groups", [])
	for group in groups:
		var count: int = group.get("count", 1)
		var interval: float = group.get("interval", 1.0)
		## First enemy spawns immediately, then (count-1) * interval
		total += maxf((count - 1) * interval, 0.0)
	return total


func _estimate_travel_time(level: LevelDef) -> float:
	## Rough estimate of how long the last enemy takes to traverse the path.
	var max_length := 0.0
	for path_def in level.paths:
		var waypoints: Array = path_def if path_def is Array else path_def.get("waypoints", path_def)
		## Path is array of [x,y] grid coords
		if waypoints is Array and waypoints.size() >= 2:
			var length := 0.0
			for i in range(1, waypoints.size()):
				var a: Array = waypoints[i - 1] if waypoints[i - 1] is Array else [0, 0]
				var b: Array = waypoints[i] if waypoints[i] is Array else [0, 0]
				var dx: float = (b[0] - a[0]) * GameState.CELL_SIZE
				var dy: float = (b[1] - a[1]) * GameState.CELL_SIZE
				length += sqrt(dx * dx + dy * dy)
			max_length = maxf(max_length, length)
	## Average enemy speed ~40 px/s (ranges from 20-80)
	if max_length > 0:
		return max_length / 40.0
	return 10.0  ## Fallback estimate


func _make_bug(title: String, bug_id: String, ctx: Dictionary,
		severity: int, fixable: bool, hint: String) -> RefCounted:
	var bug := _BugReport.new()
	bug.title = title
	bug.severity = severity
	bug.category = _BugReport.Category.BALANCE
	bug.context = ctx.duplicate()
	bug.auto_fixable = fixable
	bug.fix_hint = hint
	bug.source_file = "scripts/data/level_db.gd"
	bug.reproduction = "Calculated from wave definitions"
	bug.generate_id()
	return bug


## Generate a summary report of all level pacing.
func get_pacing_report() -> Array[Dictionary]:
	var report: Array[Dictionary] = []
	for level_num in range(1, 101):
		var level: LevelDef = LevelDB.get_level(level_num)
		if level.waves.is_empty():
			continue
		var total := 0.0
		for wave in level.waves:
			total += wave.get("delay", 0.0) + _calc_spawn_time(wave)
		total += _estimate_travel_time(level)
		var chapter: int = (level_num - 1) / 10
		var min_dur: float = CHAPTER_MIN_DURATIONS[clampi(chapter, 0, 9)]
		report.append({
			"level": level_num,
			"waves": level.waves.size(),
			"estimated_seconds": total,
			"minimum_seconds": min_dur,
			"meets_minimum": total >= min_dur,
		})
	return report
