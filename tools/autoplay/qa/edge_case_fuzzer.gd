extends RefCounted

## Targeted edge case testing for NanoLab TD.
## Each scenario exercises a specific risky interaction.

const _SimHarness := preload("res://tools/autoplay/sim_harness.gd")
const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")
const _InvariantChecker := preload("res://tools/autoplay/qa/invariant_checker.gd")

var _bugs: Array = []
var _parent: Node


func run_all(parent: Node) -> Array:
	_parent = parent
	_bugs.clear()

	_test_sell_last_tower()
	_test_zero_gold_battery()
	_test_all_tower_types()
	_test_sell_replace_cell()
	_test_max_waves()

	return _bugs


func _test_sell_last_tower() -> void:
	## Place 1 tower, start wave, sell during combat
	var harness: RefCounted = _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs

	## Place one tower
	gs.gold += 200
	TowerActions.place_tower(gs, Enums.TowerType.HALOGEN_LAMP, 7, 5)

	## Advance past PREP into PLAYING
	var dt := 1.0 / 60.0
	for i in 400:
		harness.step(dt)
		if gs.phase == Enums.GamePhase.PLAYING:
			break

	## Sell the tower mid-combat
	TowerActions.sell_tower(gs, 7, 5)

	## Check invariants after sell
	var checker: RefCounted = _InvariantChecker.new()
	checker.check(gs, 1, gs.current_wave, 400)

	## Continue simulation — verify no crash
	for i in 300:
		harness.step(dt)
		checker.check(gs, 1, gs.current_wave, 400 + i)

	_bugs.append_array(checker.get_violations())

	## Verify grid cell is properly reset
	if gs.grid[5 * GameState.GRID_COLS + 7] != 0:
		var bug: RefCounted = _BugReport.new()
		bug.title = "Grid not reset after sell_tower"
		bug.severity = _BugReport.Severity.HIGH
		bug.category = _BugReport.Category.STATE_CORRUPTION
		bug.reproduction = "Place tower at (7,5), sell it, check grid cell"
		bug.auto_fixable = true
		bug.fix_hint = "sell_tower must reset grid cell to 0"
		bug.source_file = "scripts/game/tower_actions.gd"
		bug.generate_id()
		_bugs.append(bug)

	harness.cleanup()


func _test_zero_gold_battery() -> void:
	## Place only battery-drain tower, deplete to 0 gold
	var harness: RefCounted = _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs

	## Spend all gold on Halogen Lamp (battery drain tower)
	var placed := 0
	var gx := 5
	while gs.gold >= 100 and gx < 20:
		if gs.grid[5 * GameState.GRID_COLS + gx] == 0:
			if TowerActions.place_tower(gs, Enums.TowerType.HALOGEN_LAMP, gx, 5):
				placed += 1
		gx += 2

	## Advance with no solar cell — battery should deplete
	var dt := 1.0 / 60.0
	var checker: RefCounted = _InvariantChecker.new()
	for i in 600:
		harness.step(dt)
		checker.check(gs, 1, gs.current_wave, i)

	_bugs.append_array(checker.get_violations())

	## Verify gold and battery stayed non-negative
	if gs.gold < 0:
		var bug: RefCounted = _BugReport.new()
		bug.title = "Negative gold after battery drain scenario"
		bug.severity = _BugReport.Severity.HIGH
		bug.category = _BugReport.Category.LOGIC
		bug.reproduction = "Place only battery-drain towers, exhaust gold"
		bug.auto_fixable = true
		bug.fix_hint = "Clamp gold to 0 minimum"
		bug.source_file = "scripts/game/game_systems.gd"
		bug.generate_id()
		_bugs.append(bug)

	harness.cleanup()


func _test_all_tower_types() -> void:
	## Place all 20 tower types, verify no null refs
	var harness: RefCounted = _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs
	gs.gold = 99999  ## Unlimited gold

	var checker: RefCounted = _InvariantChecker.new()
	var col := 0
	for ttype in Enums.TowerType.COUNT:
		var tdef: TowerDef = GameData.get_tower_def(ttype)
		## Find a buildable cell
		var placed := false
		for gy in range(0, GameState.GRID_ROWS):
			for gx in range(col, GameState.GRID_COLS):
				if gs.grid[gy * GameState.GRID_COLS + gx] == 0:
					if TowerActions.place_tower(gs, ttype, gx, gy):
						placed = true
						col = gx + (2 if tdef.double_wide else 1)
						break
			if placed:
				break

	## Run simulation with all towers
	var dt := 1.0 / 60.0
	for i in 600:
		harness.step(dt)
		checker.check(gs, 1, gs.current_wave, i)
		if harness.is_done():
			break

	_bugs.append_array(checker.get_violations())
	harness.cleanup()


func _test_sell_replace_cell() -> void:
	## Sell tower then place new tower same cell
	var harness: RefCounted = _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs
	gs.gold = 5000

	TowerActions.place_tower(gs, Enums.TowerType.HALOGEN_LAMP, 7, 5)
	TowerActions.sell_tower(gs, 7, 5)
	var ok := TowerActions.place_tower(gs, Enums.TowerType.DISINFECTANT_SPRAYER, 7, 5)

	if not ok:
		var bug: RefCounted = _BugReport.new()
		bug.title = "Cannot re-place tower on sold cell"
		bug.severity = _BugReport.Severity.HIGH
		bug.category = _BugReport.Category.LOGIC
		bug.reproduction = "Place tower at (7,5), sell it, try placing another"
		bug.auto_fixable = true
		bug.fix_hint = "sell_tower must reset grid cell to 0"
		bug.source_file = "scripts/game/tower_actions.gd"
		bug.generate_id()
		_bugs.append(bug)

	## Verify grid is correct
	var checker: RefCounted = _InvariantChecker.new()
	checker.check(gs, 1, 0, 0)
	_bugs.append_array(checker.get_violations())
	harness.cleanup()


func _test_max_waves() -> void:
	## Fast-forward through all waves with strong towers, verify victory
	var harness: RefCounted = _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs
	gs.gold = 99999

	## Fill path-adjacent cells with towers
	for gy in range(0, GameState.GRID_ROWS):
		for gx in range(0, GameState.GRID_COLS):
			if gs.grid[gy * GameState.GRID_COLS + gx] == 0:
				TowerActions.place_tower(gs, Enums.TowerType.BUNSEN_BURNER, gx, gy)

	## Run to completion
	var dt := 1.0 / 60.0
	var checker: RefCounted = _InvariantChecker.new()
	for i in 36000:  ## 10 minutes
		harness.step(dt)
		checker.check(gs, 1, gs.current_wave, i)
		if harness.is_done():
			break

	if gs.phase != Enums.GamePhase.WON:
		var bug: RefCounted = _BugReport.new()
		bug.title = "Level 1 not winnable with full tower coverage"
		bug.severity = _BugReport.Severity.CRITICAL
		bug.category = _BugReport.Category.BALANCE
		bug.reproduction = "Fill all buildable cells with Bunsen Burners, run level 1"
		bug.auto_fixable = false
		bug.fix_hint = "Check victory detection or tower damage"
		bug.source_file = "scripts/game/game_systems.gd"
		bug.generate_id()
		_bugs.append(bug)

	_bugs.append_array(checker.get_violations())
	harness.cleanup()
