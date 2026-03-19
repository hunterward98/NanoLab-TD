extends RefCounted

## Tests tower panel UI logic: placement, upgrades, sell, gold tracking.
## Runs headless using sim_harness — no display required.

const _BugReport := preload("res://tools/autoplay/bugs/bug_report.gd")
const _SimHarness := preload("res://tools/autoplay/sim_harness.gd")

var _parent: Node


func run_all(parent: Node) -> Array:
	_parent = parent
	var bugs: Array = []
	bugs.append_array(_test_place_all_tower_types())
	bugs.append_array(_test_upgrade_flow())
	bugs.append_array(_test_sell_refund())
	bugs.append_array(_test_gold_tracking())
	bugs.append_array(_test_double_wide_placement())
	bugs.append_array(_test_cant_place_on_path())
	bugs.append_array(_test_cant_place_on_tower())
	bugs.append_array(_test_cant_afford())
	return bugs


## Place every tower type on level 1, verify each succeeds.
func _test_place_all_tower_types() -> Array:
	var bugs: Array = []
	var harness := _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs
	gs.gold = 99999  ## Unlimited gold for testing

	var placed_count := 0
	for t in Enums.TowerType.COUNT:
		var cell := _find_buildable_cell(gs, placed_count)
		if cell.x < 0:
			break
		var before_towers := gs.get_towers().size()
		var ok := TowerActions.place_tower(gs, t, cell.x, cell.y)
		harness._flush_queued_frees(gs.tower_container)
		if not ok:
			bugs.append(_make_bug(
				"Failed to place tower type %d (%s)" % [
					t, GameData.get_tower_def(t).tower_name],
				"ui_place_type_%d" % t,
				{"tower_type": t}, _BugReport.Severity.HIGH,
				false, "Check TowerActions.place_tower for type %d" % t))
		else:
			var after_towers := gs.get_towers().size()
			if after_towers <= before_towers:
				bugs.append(_make_bug(
					"Tower type %d placed but no node added" % t,
					"ui_place_node_%d" % t,
					{"tower_type": t}, _BugReport.Severity.CRITICAL,
					false, "TowerActions.place_tower doesn't create node"))
			placed_count += 1

	harness.cleanup()
	return bugs


## Place a tower, upgrade to tier2, then path A — verify each step.
func _test_upgrade_flow() -> Array:
	var bugs: Array = []
	var harness := _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs
	gs.gold = 99999

	## Use Halogen Lamp (type 0) — should have tier2 and path upgrades
	var cell := _find_buildable_cell(gs, 0)
	TowerActions.place_tower(gs, Enums.TowerType.HALOGEN_LAMP, cell.x, cell.y)

	var tower: Node2D = _find_tower(gs, cell.x, cell.y)
	if not tower:
		bugs.append(_make_bug(
			"Could not find placed tower for upgrade test",
			"ui_upgrade_no_tower", {}, _BugReport.Severity.CRITICAL,
			false, "Tower node not created"))
		harness.cleanup()
		return bugs

	## Verify initial tier
	if tower.tier != Enums.UPGRADE_BASE:
		bugs.append(_make_bug(
			"New tower has tier %d, expected %d" % [tower.tier, Enums.UPGRADE_BASE],
			"ui_upgrade_init_tier", {}, _BugReport.Severity.HIGH,
			false, "Initial tower tier incorrect"))

	## Upgrade to tier 2
	var ok := TowerActions.upgrade_tower(gs, cell.x, cell.y, Enums.UPGRADE_TIER2)
	if not ok:
		bugs.append(_make_bug(
			"Failed to upgrade Halogen Lamp to tier 2",
			"ui_upgrade_tier2", {}, _BugReport.Severity.HIGH,
			false, "Check TowerActions.upgrade_tower for tier2"))
	elif tower.tier != Enums.UPGRADE_TIER2:
		bugs.append(_make_bug(
			"Upgrade succeeded but tier is %d, expected %d" % [
				tower.tier, Enums.UPGRADE_TIER2],
			"ui_upgrade_tier2_state", {}, _BugReport.Severity.HIGH,
			false, "Tower tier not updated after upgrade"))

	## Upgrade to path A
	ok = TowerActions.upgrade_tower(gs, cell.x, cell.y, Enums.UPGRADE_PATH_A)
	if not ok:
		bugs.append(_make_bug(
			"Failed to upgrade Halogen Lamp to path A",
			"ui_upgrade_path_a", {}, _BugReport.Severity.HIGH,
			false, "Check TowerActions.upgrade_tower for path upgrades"))
	elif tower.tier != Enums.UPGRADE_PATH_A:
		bugs.append(_make_bug(
			"Path A upgrade succeeded but tier is %d, expected %d" % [
				tower.tier, Enums.UPGRADE_PATH_A],
			"ui_upgrade_path_a_state", {}, _BugReport.Severity.HIGH,
			false, "Tower tier not updated after path upgrade"))

	harness.cleanup()
	return bugs


## Place tower, sell it, verify gold refund and grid reset.
func _test_sell_refund() -> Array:
	var bugs: Array = []
	var harness := _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs
	gs.gold = 1000

	var tdef: TowerDef = GameData.get_tower_def(Enums.TowerType.HALOGEN_LAMP)
	var gold_before := gs.gold
	var cell := _find_buildable_cell(gs, 0)
	TowerActions.place_tower(gs, Enums.TowerType.HALOGEN_LAMP, cell.x, cell.y)
	var gold_after_place := gs.gold

	## Verify placement cost
	var expected_cost := tdef.gold_cost
	if gold_before - gold_after_place != expected_cost:
		bugs.append(_make_bug(
			"Placement cost mismatch: spent %d, expected %d" % [
				gold_before - gold_after_place, expected_cost],
			"ui_sell_cost", {}, _BugReport.Severity.HIGH,
			false, "Check gold deduction in place_tower"))

	## Sell
	TowerActions.sell_tower(gs, cell.x, cell.y)
	harness._flush_queued_frees(gs.tower_container)
	var gold_after_sell := gs.gold

	## Verify refund (should be 50% of base cost)
	var refund := gold_after_sell - gold_after_place
	if refund <= 0:
		bugs.append(_make_bug(
			"No gold refund after selling tower (refund=%d)" % refund,
			"ui_sell_no_refund", {}, _BugReport.Severity.HIGH,
			true, "Check sell_tower gold refund calculation"))

	## Verify grid cell reset to 0 (buildable)
	var cell_val := gs.grid[cell.y * GameState.GRID_COLS + cell.x]
	if cell_val != 0:
		bugs.append(_make_bug(
			"Grid cell still %d after selling tower (expected 0)" % cell_val,
			"ui_sell_grid", {}, _BugReport.Severity.CRITICAL,
			true, "sell_tower must reset grid cell to 0"))

	## Verify tower node removed
	var tower := _find_tower(gs, cell.x, cell.y)
	if tower != null:
		bugs.append(_make_bug(
			"Tower node still exists after sell",
			"ui_sell_node", {}, _BugReport.Severity.CRITICAL,
			true, "sell_tower must queue_free the tower node"))

	harness.cleanup()
	return bugs


## Track gold across place/sell/upgrade — should never go negative.
func _test_gold_tracking() -> Array:
	var bugs: Array = []
	var harness := _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs

	## Place towers until gold runs out
	var placements := 0
	for i in 50:
		var cell := _find_buildable_cell(gs, placements)
		if cell.x < 0:
			break
		var tdef: TowerDef = GameData.get_tower_def(Enums.TowerType.HALOGEN_LAMP)
		if gs.gold < tdef.gold_cost:
			break
		TowerActions.place_tower(gs, Enums.TowerType.HALOGEN_LAMP, cell.x, cell.y)
		placements += 1

		if gs.gold < 0:
			bugs.append(_make_bug(
				"Gold went negative (%d) after placement %d" % [gs.gold, placements],
				"ui_gold_negative", {}, _BugReport.Severity.CRITICAL,
				true, "Add gold >= cost check before deduction"))
			break

	harness.cleanup()
	return bugs


## Test double-wide tower placement (Sonic Disruptor etc).
func _test_double_wide_placement() -> Array:
	var bugs: Array = []
	var harness := _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs
	gs.gold = 99999

	## Find all double-wide tower types dynamically from TowerDef
	var double_wide: Array[int] = []
	for t in Enums.TowerType.COUNT:
		var tdef: TowerDef = GameData.get_tower_def(t)
		if tdef.double_wide:
			double_wide.append(t)

	for t in double_wide:
		var tdef: TowerDef = GameData.get_tower_def(t)
		## Find cell that has room for 2x1
		var cell := _find_double_wide_cell(gs)
		if cell.x < 0:
			continue
		var ok := TowerActions.place_tower(gs, t, cell.x, cell.y)
		if not ok:
			bugs.append(_make_bug(
				"Failed to place double-wide tower %s at (%d,%d)" % [
					tdef.tower_name, cell.x, cell.y],
				"ui_dw_place_%d" % t,
				{"tower_type": t}, _BugReport.Severity.MEDIUM,
				false, "Check double-wide placement logic"))

		## Try placing at right edge (should fail)
		var edge_x := GameState.GRID_COLS - 1
		var edge_cell := _find_buildable_row(gs, edge_x)
		if edge_cell.y >= 0:
			ok = TowerActions.place_tower(gs, t, edge_x, edge_cell.y)
			if ok:
				bugs.append(_make_bug(
					"Double-wide tower %s placed at edge (%d,%d) — should fail" % [
						tdef.tower_name, edge_x, edge_cell.y],
					"ui_dw_edge_%d" % t,
					{"tower_type": t}, _BugReport.Severity.HIGH,
					true, "Add bounds check for double-wide at grid edge"))

	harness.cleanup()
	return bugs


## Verify can't place on path cells.
func _test_cant_place_on_path() -> Array:
	var bugs: Array = []
	var harness := _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs
	gs.gold = 99999

	## Find a path cell
	for i in gs.grid.size():
		if gs.grid[i] == 1:
			var gx := i % GameState.GRID_COLS
			var gy := i / GameState.GRID_COLS
			var ok := TowerActions.place_tower(gs, Enums.TowerType.HALOGEN_LAMP, gx, gy)
			if ok:
				bugs.append(_make_bug(
					"Placed tower on path cell (%d,%d)" % [gx, gy],
					"ui_place_on_path", {}, _BugReport.Severity.CRITICAL,
					true, "place_tower must check grid[cell] == 0"))
			break

	harness.cleanup()
	return bugs


## Verify can't place on existing tower cell.
func _test_cant_place_on_tower() -> Array:
	var bugs: Array = []
	var harness := _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs
	gs.gold = 99999

	var cell := _find_buildable_cell(gs, 0)
	TowerActions.place_tower(gs, Enums.TowerType.HALOGEN_LAMP, cell.x, cell.y)

	## Try placing again on same cell
	var ok := TowerActions.place_tower(gs, Enums.TowerType.HALOGEN_LAMP, cell.x, cell.y)
	if ok:
		bugs.append(_make_bug(
			"Placed tower on occupied cell (%d,%d)" % [cell.x, cell.y],
			"ui_place_on_tower", {}, _BugReport.Severity.CRITICAL,
			true, "place_tower must check grid[cell] != 2"))

	harness.cleanup()
	return bugs


## Verify placement fails when gold is insufficient.
func _test_cant_afford() -> Array:
	var bugs: Array = []
	var harness := _SimHarness.new()
	harness.init_level(_parent, 1)
	var gs: GameState = harness.gs
	gs.gold = 0  ## No gold

	var cell := _find_buildable_cell(gs, 0)
	var ok := TowerActions.place_tower(gs, Enums.TowerType.HALOGEN_LAMP, cell.x, cell.y)
	if ok:
		bugs.append(_make_bug(
			"Placed tower with 0 gold",
			"ui_place_no_gold", {}, _BugReport.Severity.CRITICAL,
			true, "place_tower must check gold >= cost"))

	harness.cleanup()
	return bugs


# --- Helpers ---

func _find_buildable_cell(gs: GameState, skip: int) -> Vector2i:
	var found := 0
	for i in gs.grid.size():
		if gs.grid[i] == 0:
			if found >= skip:
				return Vector2i(i % GameState.GRID_COLS, i / GameState.GRID_COLS)
			found += 1
	return Vector2i(-1, -1)


func _find_double_wide_cell(gs: GameState) -> Vector2i:
	for gy in GameState.GRID_ROWS:
		for gx in range(GameState.GRID_COLS - 1):
			var i1 := gy * GameState.GRID_COLS + gx
			var i2 := gy * GameState.GRID_COLS + gx + 1
			if gs.grid[i1] == 0 and gs.grid[i2] == 0:
				return Vector2i(gx, gy)
	return Vector2i(-1, -1)


func _find_buildable_row(gs: GameState, gx: int) -> Vector2i:
	for gy in GameState.GRID_ROWS:
		if gs.grid[gy * GameState.GRID_COLS + gx] == 0:
			return Vector2i(gx, gy)
	return Vector2i(-1, -1)


func _find_tower(gs: GameState, gx: int, gy: int) -> Node2D:
	for tower in gs.get_towers():
		if tower.grid_x == gx and tower.grid_y == gy:
			return tower
	return null


func _make_bug(title: String, bug_id: String, ctx: Dictionary,
		severity: int, fixable: bool, hint: String) -> RefCounted:
	var bug := _BugReport.new()
	bug.title = title
	bug.severity = severity
	bug.category = _BugReport.Category.LOGIC
	bug.context = ctx
	bug.auto_fixable = fixable
	bug.fix_hint = hint
	bug.source_file = "scripts/game/tower_actions.gd"
	bug.reproduction = "UI logic tester"
	bug.generate_id()
	return bug
