extends RefCounted

## Combined QA report generator.
## Aggregates: bug database, state machine coverage, feature coverage,
## visual regression results, asset status, and bot win rates.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")

## Data sources (set before calling generate)
var bug_db_path: String = ""
var coverage_path: String = ""
var feature_coverage_path: String = ""
var regression_path: String = ""
var bot_results_path: String = ""


func generate() -> String:
	var lines: Array[String] = []
	lines.append("# NanoLab TD — QA Report")
	lines.append("Generated: %s" % Time.get_datetime_string_from_system(true))
	lines.append("")

	lines.append_array(_section_bugs())
	lines.append_array(_section_state_coverage())
	lines.append_array(_section_feature_coverage())
	lines.append_array(_section_regression())
	lines.append_array(_section_bot_results())

	return "\n".join(lines)


func save_report(output_path: String) -> bool:
	var text := generate()
	var dir := output_path.get_base_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(output_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	return true


## --- Bug Database Section ---

func _section_bugs() -> Array[String]:
	var lines: Array[String] = []
	lines.append("## Bug Database")
	var data := _load_json(bug_db_path)
	if data.is_empty():
		lines.append("  No bug database found at: %s" % bug_db_path)
		lines.append("")
		return lines

	var bugs: Array = data.get("bugs", {}).values() \
		if data.get("bugs") is Dictionary else []
	var open := 0
	var fixed := 0
	var critical := 0
	for bug in bugs:
		var status: String = bug.get("status", "open")
		if status == "open":
			open += 1
			if bug.get("severity", 4) <= _BugReport.Severity.HIGH:
				critical += 1
		elif status == "fixed":
			fixed += 1

	lines.append("  Total: %d | Open: %d (critical: %d) | Fixed: %d" % [
		bugs.size(), open, critical, fixed])
	lines.append("")

	## List critical open bugs
	if critical > 0:
		lines.append("### Critical Open Bugs")
		for bug in bugs:
			if bug.get("status", "open") == "open" \
					and bug.get("severity", 4) <= _BugReport.Severity.HIGH:
				lines.append("  - [%s] %s" % [
					bug.get("severity_name", "?"), bug.get("title", "?")])
		lines.append("")

	return lines


## --- State Machine Coverage Section ---

func _section_state_coverage() -> Array[String]:
	var lines: Array[String] = []
	lines.append("## State Machine Coverage")
	var data := _load_json(coverage_path)
	if data.is_empty():
		lines.append("  No coverage data found at: %s" % coverage_path)
		lines.append("")
		return lines

	var layers: Array = data.get("layers", [])
	for layer_data in layers:
		if layer_data is not Dictionary:
			continue
		var name: String = layer_data.get("name", "?")
		var states_visited: int = layer_data.get("states_visited", 0)
		var states_total: int = layer_data.get("states_total", 0)
		var trans_exercised: int = layer_data.get("transitions_exercised", 0)
		var trans_total: int = layer_data.get("transitions_total", 0)

		var state_pct: float = _pct(states_visited, states_total)
		var trans_pct: float = _pct(trans_exercised, trans_total)
		lines.append("  %s: states %d/%d (%.0f%%) | transitions %d/%d (%.0f%%)" % [
			name, states_visited, states_total, state_pct,
			trans_exercised, trans_total, trans_pct])

	## Cross-layer combos
	var combos: int = data.get("combo_count", 0)
	if combos > 0:
		lines.append("  Cross-layer combinations seen: %d" % combos)

	## Gaps
	var unvisited: Array = data.get("unvisited_states", [])
	if not unvisited.is_empty():
		lines.append("\n### Unvisited States")
		for entry in unvisited:
			lines.append("  - %s" % str(entry))

	lines.append("")
	return lines


## --- Feature Coverage Section ---

func _section_feature_coverage() -> Array[String]:
	var lines: Array[String] = []
	lines.append("## Feature Coverage")
	var data := _load_json(feature_coverage_path)
	if data.is_empty():
		lines.append("  No feature coverage data found")
		lines.append("")
		return lines

	var tower_placed: int = data.get("tower_types_placed", {}).size()
	var enemy_seen: int = data.get("enemy_types_encountered", {}).size()
	var tier_ex: int = data.get("tower_tiers_exercised", {}).size()
	var events: int = data.get("game_events_generated", {}).size()
	var abilities: int = data.get("abilities_used", {}).size()

	lines.append("  Tower types placed: %d/20" % tower_placed)
	lines.append("  Tower tiers exercised: %d/100" % tier_ex)
	lines.append("  Enemy types encountered: %d/44" % enemy_seen)
	lines.append("  Game event types: %d/7" % events)
	lines.append("  Abilities used: %d/6" % abilities)
	lines.append("")
	return lines


## --- Visual Regression Section ---

func _section_regression() -> Array[String]:
	var lines: Array[String] = []
	lines.append("## Visual Regression")
	var data := _load_json(regression_path)
	if data.is_empty():
		lines.append("  No regression results found")
		lines.append("")
		return lines

	var total_bugs: int = data.get("total_bugs", 0)
	var levels: Array = data.get("levels", [])
	lines.append("  Levels tested: %d | Total issues: %d" % [
		levels.size(), total_bugs])

	for level_data in levels:
		if level_data is not Dictionary:
			continue
		lines.append("  Level %d: %s (%d checkpoints)" % [
			level_data.get("level", 0),
			level_data.get("status", "?"),
			level_data.get("checkpoints", []).size()])

	## Bug breakdown
	var bugs: Array = data.get("bugs", [])
	var by_sev: Dictionary = {}
	for bug in bugs:
		if bug is not Dictionary:
			continue
		var sev: String = bug.get("severity_name", "?")
		by_sev[sev] = by_sev.get(sev, 0) + 1
	if not by_sev.is_empty():
		lines.append("\n  Issues by severity:")
		for sev_name: String in by_sev:
			lines.append("    %s: %d" % [sev_name, by_sev[sev_name]])

	lines.append("")
	return lines


## --- Bot Win Rates Section ---

func _section_bot_results() -> Array[String]:
	var lines: Array[String] = []
	lines.append("## Bot Win Rates")
	var data := _load_json(bot_results_path)
	if data.is_empty():
		lines.append("  No bot results found")
		lines.append("")
		return lines

	var results: Array = data.get("results", [])
	var wins := 0
	var total := 0
	var star_sum := 0
	for r in results:
		if r is not Dictionary:
			continue
		total += 1
		if r.get("won", false):
			wins += 1
			star_sum += r.get("stars", 0)

	var win_rate: float = _pct(wins, total)
	var avg_stars: float = float(star_sum) / maxf(float(wins), 1.0)
	lines.append("  Win rate: %d/%d (%.0f%%)" % [wins, total, win_rate])
	if wins > 0:
		lines.append("  Average stars (wins): %.1f" % avg_stars)
	lines.append("")
	return lines


## --- Helpers ---

func _load_json(path: String) -> Dictionary:
	if path.is_empty() or not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		return {}
	if json.data is Dictionary:
		return json.data
	return {}


func _pct(num: int, denom: int) -> float:
	if denom <= 0:
		return 0.0
	return float(num) / float(denom) * 100.0
