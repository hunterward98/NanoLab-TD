# 13 — Debugging & Development Tools — IMPLEMENTED

## What Godot Provides Built-In

### Editor Debugger
| Feature | Description | Useful For |
|---------|-------------|-----------|
| **Remote Scene Tree** | Inspect live scene tree of running game | Finding node issues, checking entity counts |
| **Profiler** | Per-function CPU time breakdown | Finding performance bottlenecks |
| **Network Profiler** | N/A (no networking) | — |
| **Monitors** | FPS, draw calls, memory, physics | Performance tracking |
| **Visual Profiler** | GPU frame breakdown | Rendering issues |
| **Breakpoints** | Pause execution at line | Logic debugging |
| **Stack Trace** | View call stack on errors | Crash investigation |
| **Print/Push Warnings** | `print()`, `push_warning()`, `push_error()` | General debugging |

### Editor Tools
| Feature | Description |
|---------|-------------|
| **Remote Inspector** | Change node properties while game runs |
| **Shader Editor** | Live shader editing |
| **Animation Player** | Preview sprite animations |
| **TileMap Editor** | Visual tile placement (if we use TileMap) |

### Command Line
| Command | Use |
|---------|-----|
| `--verbose` | Extra logging output |
| `--debug` | Enable debugging features |
| `--headless` | Run without display (for automated testing) |
| `--path <dir>` | Set project path |
| `--scene <scene>` | Run specific scene |

## Custom Tools We Need

### 1. Balance Verification Tool (EXISTS)
**Location**: `tools/balance/balance_verify.gd`
**Run**: `~/.local/bin/godot --headless --path ~/games --scene res://tools/balance/balance_verify.tscn`
- Validates game balance
- Runs headless (no display needed)
- Uses solution files from `tools/balance/solutions/`

**Needs expansion** for new content:
- Validate all 100 levels are completable
- Test with different tower compositions (at least 20 per level per your answer)
- Verify boss encounters are beatable
- Check RP economy (100% unlockable with all stars + bonuses)

### 2. Wave Generator Tool (NEEDED)
**Purpose**: Programmatically generate wave compositions for 100 levels
**Location**: `tools/wave_generator/`
```
generate_waves.py    — Core wave generation algorithm
wave_config.json     — Parameters per chapter (enemy pools, difficulty curves)
output/              — Generated wave JSON files
```

### 3. Level Generator Tool (NEEDED)
**Purpose**: Procedurally generate level layouts (paths, blocked cells, hazards)
**Location**: `tools/level_generator/`
```
generate_level.py    — Path generation, blocked cell placement
level_editor.tscn    — In-Godot visual editor for hand-tuning
validate_level.py    — Path connectivity, buildable cell count, playability
```

### 4. Debug Overlay (NEEDED)
An in-game overlay toggled by a key combo (Ctrl+D or F12 in dev builds):

```
┌─────────────────────────────┐
│ FPS: 60  Entities: 87       │
│ Enemies: 52  Towers: 20     │
│ Zones: 5   Projectiles: 10  │
│ Draw Calls: 145  RAM: 180MB │
│ Battery: 340/700  Gold: 850 │
│ Wave: 8/15  Phase: PLAYING  │
│ Game Speed: 2.0x            │
│ Active Statuses: 12         │
│ Pool: E:52/150 P:10/50      │
└─────────────────────────────┘
```

**Implementation**:
```gdscript
# scripts/debug/debug_overlay.gd
extends CanvasLayer

var enabled: bool = false
var label: Label

func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed:
        if event.keycode == KEY_F12 and event.ctrl_pressed:
            enabled = !enabled
            visible = enabled

func _process(_delta: float) -> void:
    if not enabled: return
    label.text = "FPS: %d  Entities: %d\n..." % [
        Engine.get_frames_per_second(),
        get_tree().get_node_count(),
    ]
```

### 5. Entity Inspector (NEEDED)
Click on any entity in debug mode to see its full state:

**Enemy inspector**:
```
Rhinovirus #42
HP: 18/30  Armor: 0  Speed: 60
Position: (420, 280)  Path progress: 45%
Weakness: Chemical  Resistance: None
Statuses: [frozen: 1.2s, sterilized: 0.8s]
Abilities: None
```

**Tower inspector**:
```
Halogen Lamp (Tier 2: UV Lamp)
Position: (5, 7)  Range: 100px
Damage: 15/tick  Category: Heat
Battery drain: 3.0/s  Active: true
Target: Rhinovirus #42
Fire rate: continuous  Status applying: sterilized
```

### 6. Level Playtest Commands (NEEDED)
Developer console or key bindings for playtesting:

| Key/Command | Effect |
|-------------|--------|
| F1 | Add 500 gold |
| F2 | Add 50 battery |
| F3 | Kill all enemies |
| F4 | Skip to next wave |
| F5 | Toggle invincibility (0 life loss) |
| F6 | Unlock all towers (session only) |
| F7 | Unlock all abilities (session only) |
| F8 | Spawn specific enemy at cursor |
| F9 | Toggle all research unlocked |
| F10 | Save screenshot |
| F11 | Toggle slow motion (0.25x speed) |
| F12 | Toggle debug overlay |

**CRITICAL**: All debug features must be **disabled in release builds**. Use:
```gdscript
if OS.is_debug_build():
    _enable_debug_tools()
```

### 7. Automated Test Runner (NEEDED)
Headless tests that validate game correctness:

```
tools/tests/
  test_damage_calc.gd       — Verify damage formula edge cases
  test_enemy_abilities.gd   — Test all 21 ability flags
  test_tower_mechanics.gd   — Test all 10+ tower mechanics
  test_research_tree.gd     — Verify prerequisite chains, RP costs
  test_ability_interactions.gd — Test ability-tower combos
  test_status_stacking.gd   — Verify multiplicative stacking
  test_wave_completion.gd   — Verify all levels completable
  test_save_load.gd         — Save/load round-trip integrity
  test_localization.gd      — All keys have translations
```

**Run**: `~/.local/bin/godot --headless --path ~/games --scene res://tools/tests/test_runner.tscn`

### 8. Asset Validation Tool (NEEDED)
Verify all required assets exist and match specifications:

```python
# tools/asset_validator/validate_assets.py

Checks:
- All 20 towers have idle + fire sprite sheets
- All 40 enemies have walk + death sprite sheets
- All 10 chapter themes have floor/path/blocked tiles
- All sprite sheets have correct frame counts
- All sprites within 96-color palette
- All sprites are correct dimensions (32x32 towers, 32x32 enemies, etc.)
- All audio files exist and match format specs
- No missing translation keys
```

### 9. Performance Stress Test (NEEDED)
Automated performance benchmarking:

```gdscript
# tools/stress_test/stress_test.gd
# Spawns increasing numbers of enemies and measures FPS

func run_stress_test() -> void:
    for count in [10, 25, 50, 75, 100, 150, 200]:
        _spawn_enemies(count)
        await get_tree().create_timer(2.0).timeout
        var fps := Engine.get_frames_per_second()
        print("Enemies: %d  FPS: %d" % [count, fps])
        _clear_enemies()
```

### 10. RP Economy Calculator (NEEDED)
Tool to verify the research tree economy:

```python
# tools/balance/rp_calculator.py

Total RP from levels: 100 × 3 = 300
Boss RP bonuses: 10 × ? = ?
Chapter completion bonuses: 10 × ? = ?
Achievement RP: ? × ? = ?
TOTAL AVAILABLE: ???

Total RP cost of all research: ???
Unlock percentage: ???%

Target: 100% (per user decision)
```

## Development Workflow

### Pre-Commit Checks
Before any code change:
1. Run `timeout 15 ~/.local/bin/godot --headless 2>&1 | grep "SCRIPT ERROR"` — no script errors
2. Run balance verification
3. Run asset validation (if sprites changed)

### Playtesting Workflow
1. Open game in Godot editor
2. Enable debug overlay (F12)
3. Use playtest commands to fast-forward to specific scenarios
4. Inspect entities by clicking them
5. Take screenshots of bugs/issues

## Questions

1. **Debug mode access**: Should debug tools be accessible via a secret key combo in release builds (for QA testing)? Or strictly dev-only?
A: Yes, should be accessible in builds.

2. **Crash reporting**: Should the game send crash reports automatically (with user consent) when it crashes on mobile? Services like Firebase Crashlytics are free.
A: Yes, crash reports will be key.

3. **Remote debugging**: When testing on Android, do you want to use Godot's remote debugger (connects over USB/WiFi) or just check logcat?
A: Whatever will yield best debugging results.

4. **Test coverage goal**: How many of the automated tests should pass before we consider a build "shippable"? 100%?
A: Yes, we should have 100% of tests passing. We can just change tests if we need to when behavior changes.

5. **Replay system**: Should we implement a replay recording system where each level playthrough is logged (actions + random seed) so bugs can be reproduced exactly?
A: I think that is a great idea.

6. **Analytics as debugging**: Should analytics events also log to a local file for development debugging? This would let you see exactly what events fired during a session.
A: Yes.

7. **Hot reload**: Godot 4.3 supports limited hot reload. Should we design our data systems (tower defs, enemy defs, wave data) to support hot reloading without restarting the game?
A: Yes.

8. **CI/CD**: Any interest in automated builds? E.g., push to Git → auto-build Android APK → upload to Google Play internal testing?
A: Yes.
