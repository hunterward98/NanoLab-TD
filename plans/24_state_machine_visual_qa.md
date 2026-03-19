# State Machine QA & Visual Verification — NanoLab TD

## Context

NanoLab TD already has extensive automated QA (~4,600 lines across 12 test modules, 3 gameplay bots, a bug database, and CI integration). However, the existing system has gaps:

1. **No formal state machine model** — invariant checks exist but aren't organized around explicit states/transitions
2. **Bots only play headless** — you can't watch them play or see what decisions they make
3. **Visual testing is basic** — checks "not blank" and "sprites load", but no screenshot comparison or semantic visual verification
4. **No coverage tracking** — no way to know what % of states/mechanics have been exercised

The goal is to expand QA so thoroughly that it drives development: every new mechanic, tower, enemy, or UI change is automatically verified both logically and visually.

---

## Questions

### Round 1

1. **Display environment**: Do you have X11/Wayland available for the visual bot runner, or is this WSL2-only? If WSL2, do you have WSLg or an X server installed? (Visual testing requires display mode — the bot can't render visually in `--headless`)
A: No setup needed — WSLg is already working. DISPLAY=:0, WAYLAND_DISPLAY=wayland-0, X11 socket present. Godot renders visually out of the box.

2. **Scope of "every possible state"**: There are ~7 concurrent state machine layers (scene, game phase, UI, wave spawner, per-enemy, per-tower, audio). Do you want the formal model to cover all 7, or focus on the most impactful ones (scene flow, game phase, UI state)?
A: All 7 layers — fully comprehensive.

3. **Reference screenshots**: For visual regression testing, who captures the "golden" reference screenshots? Options:
   - (A) You manually play to key checkpoints and capture them
   - (B) Bot plays and captures them automatically — you review and approve
   - (C) Both — bot-captured as baseline, with manual overrides for specific states
A: B — bot-captured, user reviews and approves.

4. **Visual verification granularity**: For the semantic visual checker, how deep should it go?
   - (A) **Smoke test**: viewport not blank, major UI regions present, sprites load
   - (B) **Entity verification**: every tower/enemy in state is visible on screen at correct position
   - (C) **Full visual audit**: sprites match expected animation frame, health bars correct, status effect icons visible, particle effects playing after events
A: C — full visual audit, plus verify assets are updated and coherent.

5. **Bot overlay complexity**: When watching the bot play, how much decision info do you want displayed?
   - (A) **Minimal**: current action text ("Placing Bunsen Burner at 7,5")
   - (B) **Strategic**: action + reasoning ("Heat counters 4 weak enemies, coverage 85%")
   - (C) **Full analysis**: candidate scores, threat matrix, coverage heatmap overlay on grid
A: C — full analysis with heatmap overlay.

6. **Replay system**: Do you want full record/replay (save bot decisions to JSON, play back later), or is watching live sufficient?
A: Live only — no replay system needed.

7. **Integration with PixelLab**: Since sprites are generated via PixelLab, should the visual verification system flag sprites that don't exist yet (placeholder/missing) separately from sprites that exist but render incorrectly?
A: Yes, separate categories. Note: animations are fully generated (2,100+ tower frames, 723+ enemy frames), but 15/20 towers are missing static `base_base.png` files. SpriteLoader falls back to a white 1x1 pixel for missing sprites.

---

## Part 1: Formal State Machine Model

### Layered State Machines — All 7 Layers

Model **7 concurrent layers** that compose hierarchically:

| Layer | States | Location | Invariant Count |
|-------|--------|----------|-----------------|
| Scene | MENU, LEVEL_SELECT, GAME, RESULTS, RESEARCH, SETTINGS, BESTIARY, ACHIEVEMENTS, EDITOR (9) | Scene tree | ~9 |
| Game Phase | PREP, PLAYING, WON, LOST (4) | `gs.phase` | ~8 |
| UI | IDLE, TOWER_SELECTED, TOWER_INSPECTED, PAUSED, DEFEAT_PROMPT (5) | `gs.has_tower_selected`, game.gd | ~10 |
| Wave Spawner | WAITING, SPAWNING, WAVE_CLEAR, ALL_DONE (4) | `gs.spawning_active`, `gs.current_wave` | ~6 |
| Enemy (per) | ALIVE, FROZEN, SHIELDED, MUTATED, PHASE_SHIFTED, DEAD, BREACHED (7) | enemy status fields | ~12 |
| Tower (per) | ACTIVE, INACTIVE_NO_BATTERY, BUFFED, DEBUFFED (4) | tower state fields | ~6 |
| Audio | SILENT, MENU, PREP, COMBAT_LOW, COMBAT_HIGH, BOSS, VICTORY, DEFEAT (8) | `AudioStateMachine` | ~8 |

**Total: 41 states, ~59 invariants, ~80+ transitions across all layers.**

### Per-State Invariants (Examples)

**Scene layer:**
- GAME: `selected_level` meta exists, game scene loaded, `gs != null`
- RESULTS: `result_level`, `result_stars` metas exist
- RESEARCH: SaveManager initialized, RP balance >= 0

**Game Phase layer:**
- PREP: `enemies_alive == 0`, `spawning_active == false`
- PLAYING: `lives > 0`, `current_wave >= 0`
- WON: `enemies_alive == 0`, `lives > 0`, all waves complete
- LOST: `lives <= 0`

**UI layer:**
- TOWER_SELECTED: `has_tower_selected == true`, `selected_tower_type` in valid range
- TOWER_INSPECTED: `inspected_tower != null`, `is_instance_valid(inspected_tower)`
- PAUSED: `get_tree().paused == true` (or game speed == 0)

**Wave Spawner layer:**
- WAITING: `wave_delay_timer > 0`, `spawning_active == false`
- SPAWNING: `spawning_active == true`, `current_wave < wave_defs.size()`
- ALL_DONE: `current_wave >= wave_defs.size()`, `enemies_alive == 0`

**Enemy layer (per entity):**
- FROZEN: `freeze_timer > 0`, speed effectively 0
- SHIELDED: shield HP > 0, damage redirected
- DEAD: `current_hp <= 0`, should be queued for deletion within 1 frame
- BREACHED: reached path end, lives decremented

**Tower layer (per entity):**
- ACTIVE: battery available (or non-drain tower), fire timer counting
- INACTIVE_NO_BATTERY: drain tower + `gs.battery <= 0`
- BUFFED: `buff_timer > 0`, damage/range multiplied

**Audio layer:**
- Already formally modeled in `AudioStateMachine` — validate transition matrix (64 pairs)
- BOSS: only entered when boss enemy spawns
- VICTORY/DEFEAT: only from COMBAT states, matches `gs.phase`

### Transition Guards & Forbidden Transitions

Each transition has a guard. Invalid transitions flagged as CRITICAL:
- Scene: GAME -> RESULTS only via WON/LOST (not directly from PREP)
- Game Phase: PREP -> LOST is forbidden (must go through PLAYING)
- Wave: WAVE_CLEAR -> SPAWNING requires `current_wave < total_waves`
- Enemy: DEAD -> ALIVE is forbidden (no resurrection)

### Coverage Tracking

Cumulative across all bot runs, persisted to `tools/autoplay/results/coverage.json`:
- Per-layer: states visited / total, transitions exercised / total
- Cross-layer: state combinations seen (e.g., PLAYING + SPAWNING + TOWER_SELECTED)
- Gap detection: which states/transitions have NEVER been reached across all runs

### New Files

| File | Lines | Purpose |
|------|-------|---------|
| `tools/autoplay/qa/state_machine_model.gd` | ~400 | State/transition/invariant definitions for all 7 layers |
| `tools/autoplay/qa/state_verifier.gd` | ~350 | Runtime verification engine |
| `tools/autoplay/qa/state_coverage_tracker.gd` | ~250 | Coverage recording, gap detection, reporting |

---

## Part 2: Visual Bot Playthrough

### Architecture

The existing bots use `sim_harness.gd` which creates a headless `GameState` and calls `GameSystems.game_update()` directly. For visual playthrough, we need a **bot input bridge** that translates `BotAction` into real UI input events so the full rendering pipeline runs.

```
VisualBotRunner (Node, process_mode=ALWAYS)
  -> loads game.tscn as child scene
  -> holds bot instance (heuristic/GA/MCTS)
  -> each _process frame:
     1. read game_scene.gs (the actual game state)
     2. call bot.get_actions(gs, metrics)
     3. BotInputBridge translates BotAction -> simulated clicks
     4. BotOverlay renders full analysis overlay
```

### Input Bridge

Translates bot decisions to UI interactions:
- `PLACE` -> click tower type button + click grid cell
- `UPGRADE` -> click existing tower + click upgrade button
- `SELL` -> right-click tower cell
- `USE_ABILITY` -> click ability button + click target
- Must handle camera transforms (`GameCamera.screen_to_world()`)
- Actions are multi-step (select, then place) — bridge maintains its own mini state machine

### Speed Control

- CLI args: `--speed=1` (realtime), `--speed=2`, `--speed=3`
- Keyboard during playback: 1/2/3 for speed, Space to pause, N for step-forward
- Step mode pauses `SceneTree` but keeps bot runner in `PROCESS_MODE_ALWAYS`

### Decision Overlay — Full Analysis (CanvasLayer 50)

Shows:
- **Current action** with full reasoning text ("Placing Bunsen Burner at 7,5 — Heat counters 4 weak enemies in wave 3")
- **Candidate scores**: colored circles on every buildable cell showing placement score (green=high, red=low)
- **Coverage heatmap**: semi-transparent overlay showing which cells are covered by existing towers
- **Threat matrix**: compact table showing damage type demand vs supply for upcoming wave
- **Decision timeline**: scrolling list of last 10 actions with timestamps
- **State machine indicators**: current state per layer (7 small badges)
- Toggle with Tab key to cycle overlay detail levels (off / minimal / full)

### New Files

| File | Lines | Purpose |
|------|-------|---------|
| `tools/autoplay/runner/visual_bot_runner.gd` | ~400 | Main visual bot scene controller |
| `tools/autoplay/runner/visual_bot_runner.tscn` | — | Scene file |
| `tools/autoplay/runner/bot_input_bridge.gd` | ~250 | BotAction -> InputEvent translation with mini state machine |
| `tools/autoplay/runner/bot_overlay.gd` | ~400 | Full analysis overlay (heatmap, threat matrix, scores) |

### Command

```bash
~/.local/bin/godot --path ~/games --scene res://tools/autoplay/runner/visual_bot_runner.tscn \
  -- --bot=heuristic --level=15 --speed=2 --overlay
```

---

## Part 3: Automated Visual Verification

### Pixel Art Advantage

NanoLab TD uses nearest-neighbor filtering with no anti-aliasing. This means identical game state produces **identical pixels** for static elements. Exact pixel matching is viable.

### Sprite Asset Status Awareness

The visual system must distinguish two failure categories:
- **MISSING**: Sprite file doesn't exist (15/20 tower `base_base.png` missing). SpriteLoader falls back to white 1x1 pixel. Reported as `ASSET_MISSING` (MEDIUM severity).
- **BROKEN**: Sprite file exists but renders incorrectly (wrong position, wrong animation frame, not visible). Reported as `VISUAL_BUG` (HIGH severity).

### Layer 1: Bot-Captured Reference Screenshots

**Workflow:**
1. **Capture mode** (`--capture-reference`): Bot plays level, at defined checkpoints saves viewport PNGs to `tools/autoplay/references/level_{N}/{checkpoint}.png`
2. **Review**: User reviews captured screenshots, approves or retakes
3. **Compare mode** (`--visual-regression`): At same checkpoints, compare current against approved reference
4. **Update mode** (`--update-reference`): Bot recaptures and overwrites

**Checkpoints** (triggered by game state transitions):
- `prep_start` — first frame of PREP phase
- `wave_1_combat` — 3s after first wave spawns
- `mid_game` — wave N/2 with entities on screen
- `boss_wave` — when boss spawns (if applicable)
- `victory` / `defeat` — first frame of terminal phase

### Layer 2: Pixel-Level Comparison

| Strategy | Use Case | Tolerance |
|----------|----------|-----------|
| **Exact region match** | Static UI (HUD, tower panel) | 0 different pixels |
| **Histogram similarity** | Game area (has moving entities) | Chi-squared distance < 0.3 |
| **Mask-based comparison** | Static elements only (grid tiles, tower positions) | Mask excludes dynamic entities |

**Perceptual hash pre-check**: Resize to 8x8 grayscale, 64-bit hash, Hamming distance < 5 = skip detailed comparison.

### Layer 3: Full Visual Audit (Semantic Checks)

Game-state-aware visual verification — the deepest level:

**Entity rendering:**
1. **Tower presence**: For each tower in `gs.get_towers()`, verify screen position has non-background pixels
2. **Enemy presence**: For each enemy in `gs.get_enemies()`, verify screen position has colored pixels
3. **No-overlap**: Towers at different grid positions don't render in each other's cells

**Animation correctness:**
4. **Attack animation**: Tower sprite region changes when TOWER_FIRED event occurs
5. **Enemy move animation**: Enemy sprite region changes between frames (not frozen)
6. **Death animation**: After ENEMY_DEATH event, death position region shows variation (particles/animation)
7. **Placement animation**: New tower plays placement animation (sprite differs from idle for first ~0.5s)

**HUD & UI correctness:**
8. **Gold label**: Region contains digit-like pixels, value plausible for game state
9. **Battery bar**: Fill percentage matches `gs.battery / gs.battery_max` within 10%
10. **Lives display**: Matches `gs.lives`
11. **Wave counter**: Matches `gs.current_wave`

**Status effect visuals:**
12. **Frozen enemies**: Frozen enemies should have blue tint or ice overlay pixels
13. **Poisoned/DOT enemies**: Should have green tint or particle effect
14. **Shielded enemies**: Should have shield visual (different color region around entity)

**Grid rendering:**
15. **Cell type colors**: Center pixel of each cell matches expected tile for cell type (path/floor/blocked)
16. **Tower placement indicators**: During TOWER_SELECTED state, hover cell shows valid/invalid color

**Asset coherence:**
17. **Sprite size validation**: Tower sprites fit within 32x32, enemy sprites within expected bounds
18. **Palette compliance**: Sampled pixels fall within the 96-color palette
19. **Missing asset detection**: Flag any entity rendering as 1x1 white pixel (SpriteLoader fallback)
20. **Animation frame count**: Verify expected frames loaded per animation type

**Performance**: Run visual checks every 60 frames (1Hz). `viewport.get_texture().get_image()` costs ~2ms per call.

### New Files

| File | Lines | Purpose |
|------|-------|---------|
| `tools/autoplay/qa/visual_reference.gd` | ~250 | Golden screenshot capture/compare/approve workflow |
| `tools/autoplay/qa/image_comparator.gd` | ~300 | Pixel diff, histogram, perceptual hash |
| `tools/autoplay/qa/visual_semantic_checker.gd` | ~450 | Full visual audit — all 20 checks above |
| `tools/autoplay/qa/asset_coherence_checker.gd` | ~200 | Missing vs broken sprite detection, palette, sizes |
| `tools/autoplay/runner/regression_runner.gd` | ~300 | Full regression test runner |
| `tools/autoplay/runner/regression_runner.tscn` | — | Scene file |

### Command

```bash
# Capture bot-generated golden references
~/.local/bin/godot --path ~/games --scene res://tools/autoplay/runner/regression_runner.tscn \
  -- --capture-reference --levels=1-10

# Run visual regression against references
~/.local/bin/godot --path ~/games --scene res://tools/autoplay/runner/regression_runner.tscn \
  -- --visual-regression --levels=1-10 --output=tools/autoplay/results/regression/
```

---

## Part 4: Development-Driven QA Integration

### Feature Coverage Proxy

Since GDScript has no code coverage tool, track feature-level coverage:

| Metric | Total | Tracked By |
|--------|-------|------------|
| Tower types placed | 20 | Bot run logs |
| Tower upgrade tiers exercised | 100 (20x5) | Bot run logs |
| Enemy types encountered | 44 | Bot run logs |
| Enemy abilities triggered | 21 | Invariant checker |
| Tower mechanics fired | 13 | Event tracking |
| Game events generated | 7 types | Event tracking |
| UI states entered | ~8 | State coverage tracker |
| Scene transitions | ~12 | Scene flow tester |
| Visual checks passed | 20 | Semantic checker |

### Quick Pre-Commit Check (~30s)

```bash
~/.local/bin/godot --headless --path ~/games --scene res://tools/autoplay/runner/qa_quick_runner.tscn
```

Runs:
1. Script validation (catches syntax/type errors)
2. State machine invariant checks on 3 levels (early, mid, late)
3. Asset coherence check (missing sprites flagged)
4. Returns exit code 0 (pass) or 1 (fail)

### Combined Report Generator

Generates one human-readable report combining:
- Bug database summary (new, fixed, regressions)
- State machine coverage per layer (% states visited, % transitions exercised)
- Feature coverage (tower/enemy/mechanic coverage %)
- Visual regression results (pass/fail per checkpoint)
- Asset status (missing vs present vs broken)
- Bot win rates across all levels

### New Files

| File | Lines | Purpose |
|------|-------|---------|
| `tools/autoplay/qa/code_coverage_proxy.gd` | ~200 | Feature-level coverage tracking |
| `tools/autoplay/runner/qa_quick_runner.gd` | ~200 | Fast pre-commit QA check |
| `tools/autoplay/runner/qa_quick_runner.tscn` | — | Scene file |
| `tools/autoplay/qa/qa_report_generator.gd` | ~250 | Combined report generation |

---

## Implementation Order

### Phase 1: State Machine Model (Foundation)
1. `state_machine_model.gd` — formal state/transition/invariant definitions for all 7 layers
2. `state_verifier.gd` — runtime verification engine
3. `state_coverage_tracker.gd` — coverage recording and gap detection
4. Wire into `autoplay_runner.gd` as `--mode=state-verify`

**Verify**: Run state verification on levels 1-10, confirm all invariants hold, review coverage report.

### Phase 2: Visual Bot Playthrough
5. `bot_input_bridge.gd` — action -> input translation
6. `visual_bot_runner.gd` + `.tscn` — visual bot scene
7. `bot_overlay.gd` — full analysis overlay (heatmap, threat matrix, scores)

**Verify**: Watch bot play level 1 with overlay, confirm actions execute correctly, test speed controls and overlay toggle.

### Phase 3: Visual Verification
8. `asset_coherence_checker.gd` — missing vs broken sprite detection
9. `visual_reference.gd` — golden screenshot system
10. `image_comparator.gd` — pixel comparison engine
11. `visual_semantic_checker.gd` — full visual audit (20 checks)
12. `regression_runner.gd` + `.tscn` — regression test runner

**Verify**: Capture references for levels 1-5, run regression, confirm no false positives. Intentionally break a sprite, confirm detection. Verify missing `base_base.png` flagged as ASSET_MISSING.

### Phase 4: Dev Integration
13. `code_coverage_proxy.gd` — feature coverage
14. `qa_quick_runner.gd` + `.tscn` — pre-commit check
15. `qa_report_generator.gd` — combined reporting

**Verify**: Run quick check, review combined report, confirm coverage numbers are reasonable.

---

## Files Summary

| Category | New Files | Total Lines |
|----------|-----------|-------------|
| State machine model | 3 | ~1,000 |
| Visual bot playthrough | 4 (+1 tscn) | ~1,050 |
| Visual verification | 6 (+2 tscn) | ~1,500 |
| Dev integration | 3 (+1 tscn) | ~650 |
| **Total** | **~16 + 4 tscn** | **~4,200** |

No existing files are replaced. Extends the existing `tools/autoplay/` infrastructure.

---

## Verification

After all phases:
1. Run `--mode=state-verify` on all 100 levels — 0 invariant violations, coverage report shows all 7 layers
2. Watch visual bot play levels 1, 25, 50, 75, 100 — full analysis overlay visible, correct behavior
3. Run visual regression on levels 1-10 — all checkpoints pass, missing assets flagged separately
4. Run quick pre-commit — completes in <30s, exit code 0
5. Review combined report — all coverage metrics populated, asset status accurate
