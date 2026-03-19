# Automated QA System — NanoLab TD

## Context

All 100 levels are implemented but only 5 hand-written solutions exist. Manual playtesting is prohibitive. Beyond balance testing, the codebase needs automated quality assurance: logic bug detection, state corruption checks, edge case fuzzing, scene flow validation, save/load integrity, achievement triggers, localization coverage, and audio state machine validation.

The system should:
1. Detect bugs automatically across all game systems
2. Auto-fix bugs when possible (Claude via `/loop`)
3. Generate JSON + Markdown reports of all findings
4. Run continuously in the background, silently logging fixes

## Architecture Overview

```
tools/autoplay/
  # --- Shared Infrastructure ---
  sim_harness.gd              — Headless gameplay simulation wrapper
  bot_action.gd               — Action representation (place/upgrade/sell/ability/skip)
  bot_base.gd                 — Abstract bot interface
  sim_metrics.gd              — Per-run metrics collector
  state_snapshot.gd           — Serializable game state for MCTS

  # --- Gameplay Bots ---
  heuristic/
    heuristic_bot.gd          — Rule-based tower placement bot
    heuristic_helpers.gd      — Scoring functions (threat, coverage, economy)
  genetic/
    genetic_bot.gd            — GA runner (population, crossover, mutation)
    genome.gd                 — Chromosome: ordered (action, timing) genes
    fitness_eval.gd           — Multi-objective fitness evaluation
  mcts/
    mcts_bot.gd               — MCTS controller (UCB1 selection, rollout, backprop)
    mcts_node.gd              — Tree node (visits, reward, children)
    rollout_sim.gd            — Fast rollout using heuristic policy

  # --- Quality Testing ---
  qa/
    invariant_checker.gd      — Per-frame state integrity assertions
    edge_case_fuzzer.gd       — Randomized stress testing (sell mid-wave, 0-gold, etc.)
    scene_flow_tester.gd      — Menu→LevelSelect→Game→Results flow validation
    save_load_tester.gd       — Save/load round-trip + corruption recovery
    achievement_tester.gd     — Achievement trigger verification
    audio_validator.gd        — Audio state machine transition validation
    locale_validator.gd       — Wrapper around tools/locale/validate_locale.py

  # --- Bug Reporting ---
  bugs/
    bug_report.gd             — Bug report data structure
    bug_db.gd                 — JSON bug database (dedup, severity, status)
    bug_detector.gd           — Aggregates all checker outputs into bug reports

  # --- Runners ---
  runner/
    autoplay_runner.gd        — Main entry point (all modes)
    autoplay_runner.tscn      — Scene file
    genetic_runner.gd         — GA-specific runner
    genetic_runner.tscn       — Scene file
    qa_runner.gd              — Quality test suite runner
    qa_runner.tscn            — Scene file

  # --- Reports ---
  reports/
    report_formatter.py       — JSON → Markdown reports
  results/                    — Output directory for JSON results
  bugs.json                   — Persistent bug database
```

---

## Part 1: Gameplay Bots (Balance Testing)

### Simulation Harness — `sim_harness.gd` (~120 lines)

Extends the pattern from `tools/balance/balance_verify.gd:57-120`:
```
init_level(level_num) → GameState + containers + GameSystems.game_init()
step(dt) → GameSystems.game_update(gs, dt)
is_done() → gs.phase == WON or LOST
get_result() → {won, stars, gold_left, lives, enemies_killed, frames}
get_state() → GameState
cleanup() → queue_free containers
```

Reuses: `GameSystems.game_init/game_update` (`game_systems.gd:9,50`), `TowerActions.place_tower/upgrade_tower/sell_tower` (`tower_actions.gd`), `LevelDB.get_level()` (`level_db.gd:6`), container pattern from `balance_verify.gd:76-81`.

### Layer 1: Heuristic Bot — `heuristic_bot.gd` (~200 lines)

Rule-based decisions at wave boundaries:
1. Analyze upcoming wave (enemy types/weaknesses from `GameData.get_enemy_def()`)
2. Score buildable cells by path proximity + coverage overlap
3. Pick counter-tower type matching dominant enemy weakness
4. Place if affordable, else upgrade existing towers
5. Battery management: ensure Solar Cell Array if drain towers exist

Ability usage during combat: ISO_ALCOHOL on clusters, EMERGENCY_FREEZE on >80% path progress threats, UV_FLASH on bosses.

### Layer 2: Genetic Algorithm — `genetic_bot.gd` (~200 lines)

- Population 50, 100 generations, tournament selection (size 5), elitism top 5
- Genome: ordered genes `{wave, action}` — 3-8 placements per wave
- Crossover: two-point on gene array. Mutation: swap type (30%), move cell (25%), add/remove gene (15%), change upgrade path (15%), reorder (15%)
- Fitness: `stars×1000 + gold_remaining×0.5 + lives×50 - tower_count×10 + unique_types×20`
- Outputs solution JSON compatible with `tools/balance/solutions/level_XX.json`

### Layer 3: MCTS — `mcts_bot.gd` (~200 lines)

- UCB1 selection (C=1.414), 200 iterations per decision point
- Decision points: wave starts + every 5s during combat
- Rollout: `rollout_sim.gd` runs heuristic policy to completion
- Reward: `(stars/3)×0.6 + (lives/lives_max)×0.2 + (gold/1000)×0.2`
- State snapshot via `state_snapshot.gd` captures grid, economy, entity lists

---

## Part 2: Quality Testing

### Invariant Checker — `invariant_checker.gd` (~150 lines)

Called every frame during simulation. Fires assertions:

**Logic invariants:**
- `gs.gold >= 0` (negative gold)
- `gs.lives >= 0` (negative lives)
- `gs.battery >= 0 and gs.battery <= gs.battery_max`
- `gs.enemies_alive >= 0`
- `gs.enemies_alive == gs.enemy_container.get_child_count()` (entity count sync)
- `gs.current_wave <= gs.wave_defs.size()`
- No enemy with `current_hp <= 0` that survived death_update (zombie entity)
- No enemy with `waypoint_index > path.waypoints.size()` (path overrun)
- No tower on cell where `grid[cell] != 2` (grid/tower desync)
- Every cell with `grid[cell] == 2` has exactly one tower child at that position
- No status effect timer < 0 (timer underflow)
- No `dot_damage > 0` when `dot_timer <= 0` (orphaned DOT)

**Performance invariants:**
- `gs.enemy_container.get_child_count() < 500` (spawn chain explosion)
- Frame time tracking (flag if >16ms for 10+ consecutive frames)

**State corruption checks:**
- Grid array size == `GRID_COLS × GRID_ROWS` (442)
- No grid cell with value outside {0, 1, 2, 3}
- All path cells (grid==1) form contiguous paths
- No two towers occupying same grid cell

On violation: creates a `BugReport` with: invariant name, current values, level/wave/frame context, severity (CRITICAL for state corruption, HIGH for logic, MEDIUM for performance).

### Edge Case Fuzzer — `edge_case_fuzzer.gd` (~200 lines)

Runs targeted scenarios designed to trigger bugs:

1. **Sell-last-tower mid-wave** — place 1 tower, start wave, sell during combat
2. **Zero gold + battery drain** — place only battery-drain tower, deplete battery
3. **Simultaneous breach + wave clear** — last enemy breaches on same frame last enemy of wave dies
4. **Spawn-on-death chain** — kill Candida Yeast (splits to MiniYeast) near path end, verify no infinite loop
5. **Upgrade during ability** — use Quarantine Barrier, try upgrading tower inside barrier zone
6. **All-tower-types stress** — place all 20 tower types, verify no null refs in tower_update
7. **Double-wide tower placement** — place Sonic Disruptor at grid edge, verify bounds check
8. **Sell + re-place same cell** — sell tower, place new tower same cell same frame
9. **Max waves skip** — fast-forward through all waves, verify victory detection
10. **Boss with all status effects** — apply all status effects to boss, verify no conflicts

Each scenario: init level → execute specific action sequence → check invariants → report bugs.

### Scene Flow Tester — `scene_flow_tester.gd` (~150 lines)

Tests scene transitions and data passing. Runs headless:

1. **Meta data integrity:** Set meta values → change scene → read meta values → verify preserved
2. **Results RP award:** Simulate level completion → set result metas → verify `_award_rp()` logic:
   - First completion: RP = stars earned
   - Repeat with higher stars: RP = delta only
   - Repeat with equal/lower stars: RP = 0
3. **Level unlock progression:** Complete level N → verify `highest_level_unlocked = N+1`
4. **Research purchase:** Verify RP deduction, prerequisite checks, tower unlock flags
5. **Navigation completeness:** Every button in every scene leads to a valid scene path

### Save/Load Tester — `save_load_tester.gd` (~120 lines)

1. **Round-trip:** Write save → read save → compare all fields
2. **Corruption recovery:** Write save → corrupt main file → read → verify .bak used
3. **Array bounds:** Verify `level_stars.size() >= 60`, `tower_unlocked.size() >= 20`, etc.
4. **Migration:** Create legacy `nanolab.json` → trigger migration → verify multi-file split
5. **Concurrent saves:** Rapid save_game() calls → verify no data loss

### Achievement Tester — `achievement_tester.gd` (~120 lines)

For each of the 44 achievements, simulate the trigger condition and verify:

- **Progression:** Complete levels → check `ch1_clear` through `ch10_clear`
- **Gameplay:** Complete level at 3x speed → `speed_demon`; ≤5 towers → `tower_minimalist`; 0 breaches → `untouchable`
- **Incremental:** Kill 500 enemies → `exterminator_1`; verify auto-grant at threshold
- **RP rewards:** Verify exact RP amount granted matches `achievement_data.gd` definitions
- **No double-grant:** Call `grant_achievement()` twice → verify RP only awarded once
- **Signal emission:** Verify `achievement_unlocked` signal emitted on grant

### Audio Validator — `audio_validator.gd` (~80 lines)

Validates `audio_state_machine.gd` logic:

1. **Transition matrix:** Test all 64 state pairs (8×8) → verify `is_valid_transition()` matches expected graph
2. **Beat sync:** Verify `should_beat_sync()` returns true only for MENU↔PREP, PREP↔COMBAT_LOW
3. **Music paths:** For each state × chapter, verify `get_music_path()` returns a valid `res://` path template
4. **Reverb presets:** Verify 10 chapter presets exist with valid ranges (0-1)
5. **No stuck states:** From every state, verify at least one outgoing transition exists

### Locale Validator — `locale_validator.gd` (~40 lines)

Wrapper that calls `python3 tools/locale/validate_locale.py` and parses output:
- Missing keys → BugReport (HIGH)
- Orphaned keys → BugReport (LOW)
- Key count mismatch en.po vs es.po → BugReport (MEDIUM)

---

## Part 3: Bug Reporting System

### Bug Report — `bug_report.gd` (~50 lines)
```gdscript
class_name BugReport extends RefCounted
enum Severity { CRITICAL, HIGH, MEDIUM, LOW, INFO }
enum Category { LOGIC, STATE_CORRUPTION, EDGE_CASE, BALANCE, PERFORMANCE, SCENE_FLOW, SAVE_LOAD, ACHIEVEMENT, AUDIO, LOCALE }

var id: String              # Auto-generated hash of category+description
var severity: int
var category: int
var title: String           # One-line summary
var description: String     # Detailed explanation
var reproduction: String    # Steps to reproduce
var context: Dictionary     # {level, wave, frame, action_history}
var auto_fixable: bool      # Whether Claude can likely fix this
var fix_hint: String        # Suggested fix approach for Claude
var timestamp: String       # ISO 8601
var status: String          # "open", "fixed", "wont_fix"
```

### Bug Database — `bug_db.gd` (~80 lines)

Persistent JSON file at `tools/autoplay/bugs.json`:
- Deduplication by `id` hash — same bug found twice → increment `occurrence_count`
- Status tracking: open → fixed → verified
- Query: `get_open_bugs()`, `get_bugs_by_category()`, `get_critical_bugs()`

### Bug Detector — `bug_detector.gd` (~100 lines)

Aggregates outputs from all checkers:
```
func run_all(level_num: int) -> Array[BugReport]:
    var bugs: Array[BugReport] = []
    bugs.append_array(invariant_checker.get_violations())
    bugs.append_array(edge_case_fuzzer.run_all_scenarios())
    bugs.append_array(scene_flow_tester.run_all())
    bugs.append_array(save_load_tester.run_all())
    bugs.append_array(achievement_tester.run_all())
    bugs.append_array(audio_validator.run_all())
    bugs.append_array(locale_validator.run_all())
    return bugs
```

---

## Part 4: Auto-Fix Loop (Claude via `/loop`)

### How It Works

The `/loop` command runs Claude periodically. Each iteration:

1. **Run QA suite:** `~/.local/bin/godot --headless --path ~/games --scene res://tools/autoplay/runner/qa_runner.tscn -- --all --output=tools/autoplay/results/latest.json`
2. **Parse results:** Read `tools/autoplay/results/latest.json`
3. **For each new bug with `auto_fixable: true`:**
   - Read the relevant source file (path in `fix_hint`)
   - Analyze the bug description and reproduction steps
   - Apply a fix using Edit tool
   - Re-run the specific test that caught the bug
   - If fix works: update `bugs.json` status → "fixed", log the diff
   - If fix fails: revert, mark as "needs_human", continue
4. **Generate report:** Append to `tools/autoplay/reports/run_YYYY-MM-DD_HH-MM.md`
5. **Silent log:** All fixes accumulated in report file, no interruption

### Auto-Fixable Bug Patterns

| Bug Pattern | Fix Strategy |
|-------------|-------------|
| Negative gold after sell | Add `gs.gold = maxi(gs.gold, 0)` guard |
| Enemy count desync | Fix death_update to decrement correctly |
| Grid/tower desync | Ensure sell_tower resets grid cell |
| Status timer underflow | Add `maxf(timer, 0.0)` clamp |
| Orphaned DOT damage | Clear dot_damage when dot_timer expires |
| Missing tr() key | Add key to en.po and es.po |
| Invalid audio transition | Add missing edge to transition matrix |
| Achievement double-grant | Add `if is_unlocked()` guard |

### What Claude Won't Auto-Fix

- Balance issues (subjective — reported for human review)
- Performance regressions (need profiling context)
- Architectural problems (too complex for single-edit fix)
- Anything requiring new features or APIs

---

## Part 5: Reports

### `report_formatter.py` (~300 lines)

**Per-Run Report (Markdown):**
```markdown
# QA Run — 2026-03-18 14:30

## Summary
- Levels tested: 100
- Bugs found: 7 (2 critical, 3 high, 2 medium)
- Auto-fixed: 4
- Remaining: 3

## Bug Details
### [CRITICAL] Negative gold after selling tower during wave spawn
- Category: LOGIC
- Level: 42, Wave: 5, Frame: 3847
- Reproduction: Place Centrifuge at (12,8), start wave 5, sell at frame 3840
- Fix applied: Added `gs.gold = maxi(gs.gold, 0)` in sell_tower()

## Balance Report
### Difficulty Curve
[ASCII chart: stars vs level number]

### Tower Usage
| Tower | Usage % | Notes |
|-------|---------|-------|
| Halogen Lamp | 95% | Used in nearly every level |
| Containment Drone | 2% | Rarely useful — balance warning |

### Economy Balance
- Levels too easy (>50% gold surplus): 15, 22, 31
- Levels too hard (gold deficit by wave 3): 67, 89, 94
```

**JSON Output Schema:**
```json
{
  "run_id": "2026-03-18T14:30:00",
  "mode": "full",
  "bugs": [
    {
      "id": "abc123",
      "severity": "CRITICAL",
      "category": "LOGIC",
      "title": "Negative gold after sell",
      "level": 42, "wave": 5, "frame": 3847,
      "auto_fixed": true,
      "fix_diff": "--- a/scripts/game/tower_actions.gd\n+++ b/..."
    }
  ],
  "balance": {
    "level_results": [...],
    "tower_usage": {...},
    "difficulty_curve": [...],
    "warnings": [...]
  }
}
```

---

## Part 6: Runner CLI

```bash
# Full QA (heuristic gameplay + all quality tests + reports)
~/.local/bin/godot --headless --path ~/games \
  --scene res://tools/autoplay/runner/autoplay_runner.tscn \
  -- --mode=full --levels=all --output=tools/autoplay/results/

# Gameplay only (heuristic bot, all 100 levels)
... -- --mode=heuristic --levels=all

# Genetic optimization (specific level)
... -- --mode=genetic --level=15 --generations=100 --population=50

# MCTS deep probe (specific level)
... -- --mode=mcts --level=15 --iterations=200

# Quality tests only (no gameplay bots)
~/.local/bin/godot --headless --path ~/games \
  --scene res://tools/autoplay/runner/qa_runner.tscn \
  -- --all --output=tools/autoplay/results/latest.json

# Generate report from results
python3 tools/autoplay/reports/report_formatter.py \
  tools/autoplay/results/ --aggregate > balance_report.md

# Claude /loop integration (runs every 10 minutes)
# /loop 10m "run QA suite, fix auto-fixable bugs, update reports"
```

---

## Additional QA Layers (Added 2026-03-18)

### Script/Scene Compilation Validator — `qa/script_validator.gd`

Validates that ALL GDScript files and scenes compile without errors. This catches:
- Type inference failures (`:=` with Variant operations)
- Missing preloads and syntax errors
- Scene instantiation problems
- `tr()` called from static functions

**Why this matters:** A `:=` type inference bug in `tile_loader.gd` caused a cascade failure: script fails to compile → game.gd (which preloads it) fails → `_ready()` crashes → all UI is nil → every frame throws errors. None of the existing 11 QA testers caught this because they all assume the game loads successfully.

Runs as the FIRST test in the QA suite. If scripts don't compile, nothing else matters.

### Python GDScript Linter — `tools/qa/gdscript_linter.py`

Static analysis without Godot (instant, CI-friendly):
- `:=` with Variant operations in untyped for loops
- Hardcoded player-visible strings (should use `tr()`)
- Auto-fix mode: `--fix` flag

### Comprehensive Test Runner — `tools/qa/run_all_tests.sh`

4-layer test pyramid:
1. **Python static analysis** (instant) — linter, locale, palette
2. **Godot compilation** (~5s) — load project + game scene
3. **QA test suite** (~30s) — all 10 testers including script validator
4. **Balance verification** (~60s) — heuristic bot on all levels

```bash
bash tools/qa/run_all_tests.sh          # Full suite
bash tools/qa/run_all_tests.sh --quick  # Skip balance (layers 1-3 only)
bash tools/qa/run_all_tests.sh --fix    # Auto-fix where possible
```

---

## Implementation Order

### Phase 1: Foundation (~370 lines, 6 files)
1. `sim_harness.gd` (~120) — headless sim wrapper
2. `bot_action.gd` (~40) — action representation
3. `bot_base.gd` (~30) — abstract interface
4. `sim_metrics.gd` (~80) — metrics collector
5. `runner/autoplay_runner.gd` (~90) + `.tscn` — main entry (heuristic mode only)
6. `bugs/bug_report.gd` (~50) — bug data structure

### Phase 2: Heuristic Bot + Invariant Checker (~500 lines, 4 files)
7. `heuristic/heuristic_helpers.gd` (~150) — scoring utilities
8. `heuristic/heuristic_bot.gd` (~200) — rule-based bot
9. `qa/invariant_checker.gd` (~150) — per-frame assertions (wired into sim_harness)

**Verify:** Run heuristic on levels 1-20, check Ch1-2 all beaten, invariant checker catches no false positives.

### Phase 3: Quality Test Suite (~510 lines, 5 files)
10. `qa/edge_case_fuzzer.gd` (~200) — targeted bug scenarios
11. `qa/save_load_tester.gd` (~120) — save round-trip
12. `qa/achievement_tester.gd` (~120) — trigger verification
13. `qa/audio_validator.gd` (~80) — state machine validation
14. `qa/locale_validator.gd` (~40) + `runner/qa_runner.gd` + `.tscn`

**Verify:** Run QA suite, confirm all tests pass on current codebase (or identify real bugs).

### Phase 4: Bug Database + Reports (~430 lines, 4 files)
15. `bugs/bug_db.gd` (~80) — persistent JSON bug DB
16. `bugs/bug_detector.gd` (~100) — aggregator
17. `reports/report_formatter.py` (~300) — JSON → Markdown

**Verify:** Generate full report from Phase 2+3 results.

### Phase 5: Genetic Algorithm (~340 lines, 4 files)
18. `genetic/genome.gd` (~80)
19. `genetic/fitness_eval.gd` (~60)
20. `genetic/genetic_bot.gd` (~200)
21. `runner/genetic_runner.gd` + `.tscn`

**Verify:** GA on level 1 finds 3-star solution. GA on level 15 improves over heuristic.

### Phase 6: MCTS (~340 lines, 4 files)
22. `state_snapshot.gd` (~100)
23. `mcts/mcts_node.gd` (~60)
24. `mcts/rollout_sim.gd` (~80)
25. `mcts/mcts_bot.gd` (~200)

**Verify:** MCTS on level 1 produces valid strategy.

### Phase 7: Scene Flow Testing (~150 lines, 1 file)
26. `qa/scene_flow_tester.gd` (~150) — scene transition validation

**Verify:** All scene transitions work correctly in headless mode.

---

## Files Summary

| Category | Files | Total Lines |
|----------|-------|-------------|
| Shared infrastructure | 6 | ~370 |
| Heuristic bot | 2 | ~350 |
| Genetic algorithm | 4 | ~340 |
| MCTS | 4 | ~340 |
| Quality testers | 7 | ~660 |
| Bug system | 3 | ~230 |
| Reports | 1 | ~300 |
| Runners | 4+4 tscn | ~280 |
| **Total** | **~31 files** | **~2,870** |

## Files NOT Modified

No existing game files modified. The QA system is entirely additive — it imports from existing modules but doesn't change them. Bug fixes will modify game files, but only through the auto-fix loop (Claude edits, not the test scripts).

## Key Design Decisions

- **Reuse GameSystems directly** — no approximation. Bots play through the exact `game_update()` loop.
- **Invariant checker per-frame** — catches bugs the moment they happen, not after symptoms appear.
- **Edge case fuzzer uses specific scenarios** — not random fuzzing. Each scenario targets a known-risky interaction.
- **Bug dedup by ID hash** — same bug found across runs doesn't create duplicate reports.
- **GA outputs solution JSONs** — compatible with existing `balance_verify.gd` format for regression testing.
- **Scene flow tests are limited by headless mode** — can test data flow and logic, but not visual rendering. Scene flow tester focuses on meta passing, RP awards, save integrity.
- **Auto-fix is conservative** — only fixes patterns with clear, safe edits. Complex issues are reported for human review.
