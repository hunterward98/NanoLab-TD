# 22 — Next Steps (Resume Point)

## Status as of 2026-03-17

### All Implementation Phases COMPLETE
- Phase 0 (Foundation): Codebase rename, localization, rendering refactor
- Phase 1 (Core Expansion): Camera, abilities, bosses, save system
- Phase 2 (Content): 20 towers, 44 enemies, 145 research nodes, 100 levels
- Phase 3 (Polish & UI): Audio system, settings, bestiary, achievements, debug tools
- Phase 4 (Platform & Release): Performance, store integration, privacy/legal, asset pipeline tools, level editor

### Zero script errors — full codebase validates clean

---

## What Remains (All Require External Tools)

### 1. Sprite Generation via PixelLab MCP — READY TO START
- PixelLab MCP is configured in `~/.claude.json` for the `/home/hunter/games` project
- Prompts are ready: `tools/asset_pipeline/PIXELLAB_PROMPTS.md`
- After generation, run: `python3 tools/asset_pipeline/palette_checker.py --fix`
- Then validate: `python3 tools/asset_pipeline/asset_validator.py -v`
- Priority order: Towers (20 types × 5 tiers) → Enemies (44 types) → Tiles (10 chapters) → Effects → UI icons
- Sprite sizes: towers 32×32, enemies 32×32, bosses 48×48, spawned 16×16, tiles 40×40, projectiles 8×8

### 2. Audio Creation — USER TASK (FL Studio)
- 33-43 music tracks (7 states × 10 chapters, some shared)
- 100+ SFX (tower attacks, enemy deaths, UI clicks, abilities, achievements)
- Audio file paths: `assets/audio/music/{state}_ch{N}.ogg`, `assets/audio/sfx/`, `assets/audio/ambient/ch{N}.ogg`

### 3. Store Dashboard Setup — USER TASK
- Google Play Console: app listing, IAP product `com.nanolab.td.premium`
- Steamworks: app setup, achievements, Workshop
- App Store Connect (after Mac Mini acquired)

### 4. Legal / Business — USER TASK
- Replace placeholders in `assets/legal/privacy_policy.txt`: [EMAIL], [WEBSITE], [DEVELOPER NAME]
- LLC formation, domain registration

### 5. Final Integration (After sprites + audio exist)
- Verify all AnimatedSprite2D rendering works with real sprites
- Full playtest at M5 milestone
- Export builds for each platform
- Submit to stores

## Files Created/Modified in Phase 4

### New Files
- `scripts/autoloads/store_manager.gd` — IAP stubs, premium state
- `scripts/autoloads/analytics_manager.gd` — Firebase stubs, local event log
- `scripts/autoloads/ad_manager.gd` — AdMob stubs, frequency capping
- `scripts/game/entity_pool.gd` — object pooling (150 max)
- `scripts/game/render_culler.gd` — off-screen entity culling
- `scripts/game/frame_budget.gd` — adaptive quality flags
- `scripts/debug/memory_monitor.gd` — RAM tracking
- `scripts/ui/consent_screen.gd` — analytics consent UI
- `scripts/editor/level_editor.gd` — level editor main
- `scripts/editor/editor_grid.gd` — grid rendering + mouse interaction
- `scripts/editor/wave_editor.gd` — wave composition UI
- `scripts/editor/level_serializer.gd` — JSON save/load custom levels
- `scripts/editor/level_validator.gd` — path/grid/wave validation
- `scripts/editor/workshop_stub.gd` — Steam Workshop placeholder
- `tools/asset_pipeline/palette_checker.py` — 96-color palette enforcement
- `tools/asset_pipeline/asset_validator.py` — asset completeness checker
- `tools/asset_pipeline/PIXELLAB_PROMPTS.md` — all sprite generation prompts
- `tools/stress_test/stress_test.gd` + `.tscn` — performance benchmark
- `assets/legal/privacy_policy.txt` — full privacy policy
- `scenes/editor/level_editor.tscn` — level editor scene
