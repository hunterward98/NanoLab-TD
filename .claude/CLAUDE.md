## Philosophy
This codebase will outlive you. Every shortcut will become someone else's burden. Every hack compounds into technical debt that slows everyone down.

You are not just writing code, but shaping the future of this project. The patterns you establish will likely be copied. The corners you cut could be cut again.

Fight entropy. Leave the codebase better than you found it.

## Git Workflow
**Never commit or push code without explicit permission.** Always wait for the user to review changes and never make a commit. You may stage files with `git add` and show `git status` or `git diff`, but do not run `git commit` or `git push` under any circumstances.

## Project Overview
**NanoLab TD** — 2D pixel art tower defense game built with Godot 4.3 and GDScript.
- Window: 1280x720 (1040px game area + 240px side panel, 40px HUD on top)
- Targets: Steam (Win/Mac/Linux), iOS App Store, Google Play Store

## Tech Stack
- **Godot 4.3** (GDScript, GL Compatibility renderer)
- **Godot binary:** `~/.local/bin/godot`
- Pixel art style with nearest-neighbor filtering

## Run & Test
- Run headless: `~/.local/bin/godot --headless`
- Run with display: `~/.local/bin/godot` (requires X11/Wayland)
- Balance verification: `~/.local/bin/godot --headless --path ~/games --scene res://tools/balance/balance_verify.tscn`
- Validate project (no script errors): `timeout 15 ~/.local/bin/godot --headless 2>&1 | grep "SCRIPT ERROR"`

## Testing
When possible, write unit tests for new code. Do not edit tests without permission.

## Code Size & Modularity Rules
### File Size Limits
1. **No file should exceed 500 lines.** If a file approaches this limit, decompose it before adding more code.
2. **No method/function should exceed 50 lines.**

## File Layout

```
project.godot                    # 1280x720, stretch canvas_items, pixel snap
_reference/                      # Old C++ source for reference

scripts/
  autoloads/
    game_data.gd                 # Tower/enemy/research/chapter data (autoload)
    save_manager.gd              # JSON save/load (autoload)
    audio_manager.gd             # Adaptive music, crossfade, SFX pool (autoload)
    audio_state_machine.gd       # Music state machine (RefCounted helper)
    sprite_loader.gd             # Loads sprite frames for AnimatedSprite2D (autoload)
    achievement_manager.gd       # Achievement tracking, grants, popup triggers (autoload)
  data/
    enums.gd                     # DamageCategory, TowerType, EnemyType, AbilityType, abilities, phases
    tower_def.gd                 # TowerDef Resource
    tower_upgrade_table.gd       # TowerUpgradeTable Resource (5 tiers)
    enemy_def.gd                 # EnemyDef Resource
    level_def.gd                 # LevelDef Resource
    level_db.gd                  # 60 level definitions (static)
    research_node.gd             # ResearchNodeDef Resource
    save_data.gd                 # SaveData Resource
    settings.gd                  # GameSettings Resource
  game/
    game_state.gd                # Grid, economy, paths, wave state, entity tracking
    game_systems.gd              # 9-phase update loop
    damage.gd                    # calc_damage(), apply_damage_shielded()
    tower_actions.gd             # place, sell, upgrade
    game_camera.gd               # GameCamera (Camera2D) — zoom/pan controls
    ability_manager.gd           # AbilityManager — loadout, cooldowns, activation
  data/
    ability_def.gd               # AbilityDef Resource
    achievement_def.gd           # AchievementDef Resource
    achievement_data.gd          # 44 achievement definitions (static)
    bestiary_data.gd             # Chapter mapping, damage/ability name helpers
  entities/
    enemy.gd                     # Enemy Node2D (health, path following, status, draw)
    tower.gd                     # Tower Node2D (type, tier, attack, buffs, draw)
    zone.gd                      # Zone Node2D (ground effects)
  ui/
    hud.gd, tower_panel.gd, wave_scout.gd, tutorial_overlay.gd
    settings_screen.gd           # Tabbed settings (Audio/Display/Gameplay/Language)
    bestiary.gd                  # Pathogen Database — enemy grid + filters
    bestiary_detail.gd           # Pathogen Database — detail panel (RefCounted)
    achievement_screen.gd        # Achievement grid with category filters
    achievement_popup.gd         # Slide-in popup on achievement unlock
  debug/
    debug_overlay.gd             # F12 debug overlay (FPS, entities, economy)
    debug_commands.gd            # F1-F11 playtest commands
    entity_inspector.gd          # Click-to-inspect entity state popup
    memory_monitor.gd            # RAM usage tracking (RefCounted)
  editor/
    level_editor.gd              # Level editor main scene (grid tools, save/load)
    editor_grid.gd               # 26x17 grid rendering + mouse painting
    wave_editor.gd               # Wave composition UI (add/edit/remove waves)
    level_serializer.gd          # JSON save/load for custom levels
    level_validator.gd           # Path/grid/wave validation
    workshop_stub.gd             # Steam Workshop placeholder

scenes/
  menu/menu.tscn                 # Main menu
  level_select/level_select.tscn # Chapter tabs + level grid
  game/game.tscn                 # Main gameplay scene
  game/enemy_node.tscn           # Enemy entity scene
  game/tower_node.tscn           # Tower entity scene
  game/zone_node.tscn            # Zone entity scene
  results/results.tscn           # Star rating, RP reward
  research/research.tscn         # 61-node tech tree
  settings/settings.tscn         # Tabbed settings screen
  bestiary/bestiary.tscn         # Pathogen Database screen
  achievements/achievements.tscn # Achievement display screen
  debug/debug_overlay.tscn       # Debug overlay (CanvasLayer autoload)
  editor/level_editor.tscn       # Level editor scene

assets/sprites/                  # Raw PNGs (towers, enemies, tiles, ui, effects)
assets/fonts/m3x6.ttf

tools/
  asset_pipeline/                # Python/Pillow sprite generators + validation
    palette_checker.py           # Palette compliance checker (96-color limit)
    asset_validator.py           # Asset completeness checker
    PIXELLAB_PROMPTS.md          # PixelLab generation prompts for all sprites
  stress_test/                   # Performance benchmark tool
  balance/
    balance_verify.gd            # Headless balance verification tool
    balance_verify.tscn          # Scene wrapper for balance tool
    solutions/                   # JSON solution files
```

## NanoLab TD — Architecture

### Grid & Window
- 26x17 grid, 40px cells. Window: 1280x720 (1040px game area + 240px side panel, 40px HUD on top)
- Grid values: 0=buildable, 1=path, 2=tower, 3=blocked
- Coordinate helpers in `GameState`: `grid_to_world()`, `world_to_grid()`, `grid_in_bounds()`

### Scene Flow
- **Menu** → LevelSelect → **Game** → Results
- Menu also navigates to Research and Settings
- Scene data passed via `get_tree().set_meta()` / `get_tree().get_meta()`
- Scene transitions: `get_tree().change_scene_to_file()`

### Autoloads
- **GameData** — all tower upgrade tables (12×5 tiers), 44 enemy defs (33 regular + 1 spawned + 10 bosses), 6 ability defs, 61 research nodes, 10 chapters/themes
- **SaveManager** — Multi-file JSON save/load (save version 4): progress, research, abilities, bestiary, achievements, settings
- **AudioManager** — Adaptive music (7-state machine with crossfade), beat-synced transitions, per-chapter reverb, ambient layer, 8-player SFX pool
- **SpriteLoader** — Loads PNG frames into SpriteFrames for AnimatedSprite2D entities
- **AchievementManager** — 44 achievements (6 categories), grant/progress API, instant RP rewards, achievement_unlocked signal
- **DebugOverlay** — F12 toggle debug overlay (FPS, entities, economy, RAM), entity inspector, F1-F11 playtest commands
- **StoreManager** — Premium unlock state, IAP stubs, platform detection (Steam always premium, mobile freemium)
- **AnalyticsManager** — Firebase stubs, local event log (`user://nanolab/analytics_log.json`), respects consent
- **AdManager** — AdMob stubs, interstitial frequency capping (every 3 levels, 5min cooldown), COPPA child-directed

### GameState (`scripts/game/game_state.gd`)
- RefCounted (not a Node), created per game session
- Holds: grid array, paths, wave state, economy (gold, battery, lives), phase, events, entity container refs
- Entities accessed via `gs.get_enemies()` / `gs.get_towers()` (typed helpers on container children)

### Game Update Loop (`game_systems.gd` → `tower_mechanics.gd` + `enemy_abilities.gd`)
1. `wave_update` — spawn enemies from wave definitions
2. `path_update` — move enemies along paths, speed auras, breach detection
3. `EnemyAbilities.update()` — 21 ability flags (bitmask), extracted to `enemy_abilities.gd`
4. `TowerMechanics.update()` — targeting, firing (13 mechanics), battery drain/gen, extracted to `tower_mechanics.gd`
5. `tower_buff_update` — decay buff/debuff timers
6. `steam_pipeline_update` — Autoclave Path B linking
7. `zone_update` — persistent ground effect damage
8. `status_update` — decay status effects
9. `death_update` — remove dead, SplitOnDeath/SpawnOnDeath, award gold

### Tower System
- 20 tower types, `TowerUpgradeTable` with 5 tiers: [base, tier2, pathA, pathB, pathC]
- 13 mechanics: PassiveAOE, TargetedCone, KnockbackAura, LockOnBeam, BurstAOE, ZoneDrop, SlowAura, Directional, DartShooter, BatteryGen, ChainLightning, DeploySwarm, TetherBeam
- Towers 1-4 unlocked by default; 5-20 require Research
- Battery: 5 towers drain power (Halogen, Laser, UV-C Sterilizer, Photocatalytic Oxidizer, Electroporation Array)
- 4 towers are double-wide (2x1 cells): Sonic Disruptor, Photocatalytic Oxidizer, Electroporation Array, Autoclave
- Tower mechanics extracted to `tower_mechanics.gd`, enemy abilities to `enemy_abilities.gd`
- New tower data in `tower_data_new.gd` (towers 13-20)

### Enemy System
- 44 types: 38 regular + 4 spawned (MiniYeast, TinySpore, PoxNode, CordycepsSporeling) + 10 bosses
- 8 new enemies: Ringworm, Amoeba, Tapeworm, Toxoplasma, Botulinum, Cordyceps, Naegleria, Prion Sprinter
- 10 boss enemies (one per chapter, 48×48 sprites): MEGA-RHINOVIRUS through PATIENT ZERO
- Dual weakness support (`weakness2` field on EnemyDef)
- 7 damage categories: Heat, Chemical, Cold, Light, Physical, Bio, None
- Weakness (1.5x) and resistance (0.5x) per enemy
- 21 ability flags (bitmask in `Enums.EnemyAbility`)

### Player Ability System
- 6 abilities: Iso Alcohol Wash, Emergency Freeze, UV Flash, Quarantine Barrier, Adrenaline Surge, Emergency Power
- Max 3 equipped at once (loadout), managed by `AbilityManager` (RefCounted)
- 3 story-gated (Iso Alcohol, Emergency Freeze, UV Flash) + 3 RP-locked
- Cooldowns scale with game speed; abilities unusable during wave pause
- Ability data: `AbilityDef` Resource, definitions in `GameData.ability_defs`
- Save: `ability_loadout`, `ability_unlocked`, `ability_upgrades` in SaveData

### Camera System
- `GameCamera` (Camera2D subclass) in `scripts/game/game_camera.gd`
- Zoom: 1.0x-2.5x with smooth interpolation, 0.25 step
- Desktop: scroll wheel zoom, WASD/edge pan, middle-mouse drag, Home reset
- Mobile: pinch zoom, one-finger drag pan, double-tap reset
- Auto-follow when zoomed in (lerps toward enemy center, overridden by manual input)
- Camera sensitivity configurable in settings (`camera_pan_sensitivity`, `camera_zoom_sensitivity`)
- `screen_to_world()` helper for coordinate conversion (used by tower placement)

### Damage System (`damage.gd`)
- `calc_damage()` — weakness/resistance, status bonuses (sterilized +30%, catalyzed +50%, mark), armor reduction
- `apply_damage_shielded()` — Biofilm Colony shield redirect

### Event System
- `gs.events` array of Dictionaries: {type, pos, pos2, color, param, iparam}
- Types: EnemyDeath, EnemyBreach, TowerFired, TowerHit, WaveStart, AbilityUsed, BossWarning
- `game_systems.gd` pushes events; `game.gd` drains for particles/audio

### Research & Progression
- 145 nodes: tower unlocks (16), tier2 upgrades (20), path specs (41), global bonuses (16), ability unlocks (6), ability upgrades (46)
- Ability research in `research_data_abilities.gd` (separate helper class)
- RP economy: ~561 cost vs ~612 available (8.3% surplus, 100% unlockable)
- RP from level stars (1-3 stars = 1-3 RP), boss kills (8 RP each), chapter completions (15 RP each), achievements (~82 RP)

### Persistence
- Save: `user://nanolab/` directory with multi-file architecture (version 4):
  - `progress.json` — stars, RP, highest level, tutorial step
  - `research.json` — tower unlocks, upgrades, path specs, global bonuses
  - `abilities.json` — ability loadout, unlocks, upgrade levels
  - `bestiary.json` — enemies seen, bosses defeated, boss best times, defeat counts
  - `achievements.json` — unlock state, incremental progress (44 achievements)
  - `settings.json` — volumes, camera sensitivity, display, gameplay, language
- Backup: `.bak` files written before each save, used as fallback on corruption
- Migration: `labdefense.json` → `nanolab.json` → multi-file split (automatic)

### Audio System
- 7-state music machine: SILENT, MENU, PREP, COMBAT_LOW, COMBAT_HIGH, BOSS, VICTORY, DEFEAT
- Beat-synced transitions at 140 BPM (bar = 1.714s), crossfade between two BGM players
- Per-chapter reverb presets (10 configs in AudioStateMachine.CHAPTER_REVERB)
- Ambient layer on separate bus, auto-loaded per chapter
- Audio buses: Master, BGM, SFX, Ambient (created programmatically)
- Graceful fallback: missing audio files log warning, game continues silently
- Audio file paths: `res://assets/audio/music/{state}_ch{N}.ogg`, `res://assets/audio/ambient/ch{N}.ogg`

### Achievement System
- 44 achievements across 6 categories: Progression, Research, Gameplay, Collection, Bonus, Incremental
- ~82 RP from achievements (instant grant on unlock)
- AchievementManager autoload: check/grant/progress API, `achievement_unlocked` signal
- Achievement popup: CanvasLayer 90, slide-in animation, 3s display, queued
- Achievement data in `achievement_data.gd` (static definitions), `achievement_def.gd` (Resource)
- Uses `preload()` pattern (not class_name) to avoid Godot resolution issues

### Debug Tools
- DebugOverlay autoload (CanvasLayer 100): F12 toggle, secret "debug" combo for release builds
- Shows: FPS, entity counts, battery/gold, wave/phase, game speed
- Entity inspector: click enemy/tower for full state popup (Escape to dismiss)
- F1-F11 commands: gold (+500), battery (+50), kill all, skip wave, invincibility, unlock towers/abilities/research, screenshot, slow-mo

### Settings
- 4 tabs: Audio (master/music/sfx/ambient volume), Display (text scale, screen shake, FPS), Gameplay (speed, auto-wave, camera sensitivity, edge pan), Language (en/es)
- Settings save immediately on change via SaveManager
- GameSettings Resource with 13 fields

### Performance System
- EntityPool (`scripts/game/entity_pool.gd`) — pre-allocated Node2D pools (default 150 max), acquire/release pattern
- RenderCuller (`scripts/game/render_culler.gd`) — hides off-screen entities when camera zoomed in, pauses AnimatedSprite2D
- MemoryMonitor (`scripts/debug/memory_monitor.gd`) — polls OS.get_static_memory_usage() every 5s, thresholds: 180MB mobile / 512MB desktop
- FrameBudget (`scripts/game/frame_budget.gd`) — tracks slow frames, provides should_skip_particles/should_reduce_animations flags
- Stress test: `~/.local/bin/godot --headless --path ~/games --scene res://tools/stress_test/stress_test.tscn`

### Store & Monetization
- Steam: premium ($4.99-$6.99), all content unlocked
- Android/iOS: free Chapter 1 (10 levels), $2.99 IAP for full game
- AdManager: interstitials every 3 levels (5min cooldown), banners on level select, disabled for premium
- AnalyticsManager: opt-in only, consent screen on first launch, Firebase stubs with local JSON log

### Level Editor (Steam Exclusive)
- Full grid editor: paint paths, blocked cells, erasure tools
- Wave composition: add/remove waves, configure enemy groups (type, count, interval)
- Level validation: path connectivity, bounds, minimum buildable cells, economy checks
- JSON serialization to `user://custom_levels/`
- Steam Workshop stub (requires Steamworks GDExtension for actual integration)
- Play-test: instantly load custom level into game scene

### Pathogen Database (Bestiary)
- Enemy grid with 48px portraits, detail panel with stats/weaknesses/abilities/flavor text
- Chapter filter tabs + Boss tab, undiscovered enemies as silhouettes
- BestiaryData helper: chapter mapping, damage category names, ability flag names
- Accessible from main menu, tracks defeat counts

### GDScript Type Inference
- Use explicit types (`: float`, `: Vector2`, etc.) instead of `:=` when the right-hand side involves Variant operations (e.g., `enemy.position - tower.position`). The `:=` operator cannot infer types from Variant expressions.

## Sprite System

### Asset Pipeline (`tools/asset_pipeline/`)
- **Requires**: `pip3 install Pillow`
- **Regenerate sprites**: `python3 tools/asset_pipeline/generate_all.py --all`
- Godot imports PNGs directly — no atlas packing needed (Godot handles it)
- Raw PNGs in `assets/sprites/{towers,enemies,tiles,ui,effects}/`

### Sprite Dimensions
| Category | Size | Notes |
|----------|------|-------|
| Tower | 32×32 | Fits in 40×40 cell with padding |
| Enemy | 16×16 | Matches entity visual size |
| Tile | 40×40 | Matches CELL_SIZE |
| UI Icon | 16×16 | Resource icons, status effects |
| Projectile | 8×8 | Darts, droplets |
| Effect/Zone | 32×32 | AOE overlays |

### Critical Sync Points
Type enums must match across:
1. `tools/asset_pipeline/config.py` — `TOWER_TYPES[]`, `ENEMY_TYPES[]`
2. `scripts/data/enums.gd` — `TowerType` and `EnemyType` enums (order matters)

## Localization
Every player-facing string MUST use Godot's `tr()` translation system.
- PO files: `assets/locale/en.po` (English), `assets/locale/es.po` (Spanish)
- Use `tr("KEY")` in GDScript, never hardcode player-visible text
- Key naming convention: `TOWER_`, `ENEMY_`, `ABILITY_`, `UI_`, `TUTORIAL_`, `CHAPTER_`, `BOSS_`, `ACH_`, `SETTINGS_`, `EVENT_`, `HAZARD_` (see `plans/20_localization_workflow.md`)
- When adding new content, add keys to both en.po and es.po
- Validate: `python3 tools/locale/validate_locale.py`
- Target languages: English + Latin American Spanish

## Assets
- When adding new visual or audio content, check `plans/08_assets.md` and `plans/09_audio.md` for specifications
- All sprites use PixelLab for generation — see `plans/08_assets.md` for pipeline details
- Sprite sizes: towers 32×32, enemies 32×32, bosses 48×48, spawned minions 16×16, tiles 40×40, projectiles 8×8
- 96-color palette enforced — run palette verification tool after adding sprites
- All audio assets should be documented — update audio inventory when adding new sounds
