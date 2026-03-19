# 21 — Implementation Priority & Roadmap

## Why This Plan Exists
With 20 plan documents covering every game system, we need a clear implementation order. Dependencies between systems mean some work must happen before other work can begin. This plan orders everything.

## Critical Path

### Phase 0: Foundation — COMPLETE

1. **Codebase rename** — DONE. `labdefense` → `nanolab` with save migration.
2. **Localization system** — DONE. PO/Gettext with 105 keys, en.po + es.po, validation tool.
3. **Rendering refactor** — DONE. `_draw()` → `AnimatedSprite2D` via `SpriteLoader` autoload.

### Phase 1: Core Expansion — COMPLETE
New game systems that other content depends on:

4. **Camera system** (Plan 11) — DONE
   - `GameCamera` class with 1.0x-2.5x zoom/pan
   - Desktop (scroll/WASD/edge-pan/middle-mouse) + mobile (pinch/drag) input
   - Auto-follow, screen-to-world coordinate conversion
   - Camera sensitivity in settings

5. **Ability system** (Plan 07) — DONE
   - 6 abilities defined (AbilityDef + AbilityManager)
   - Cooldown system scaled by game speed
   - Save data expanded (loadout, unlocks, upgrades)
   - Localization keys added (en + es)

6. **Boss system** (Plan 05) — DONE
   - 8 new regular enemies + Cordyceps Sporeling spawned type
   - 10 boss enemy definitions (48×48, one per chapter)
   - Dual weakness support (weakness2 field)
   - 10 chapters expanded (was 6), boss warning event type
   - damage.gd updated for dual weakness checks

7. **Save system expansion** (Plan 15) — DONE
   - Migrated to multi-file save: `user://nanolab/{progress,research,abilities,bestiary,settings}.json`
   - Backup support (`.bak` files with fallback on corruption)
   - Bestiary tracking: enemies_seen, bosses_defeated, boss_best_time
   - Full migration chain: `labdefense.json` → `nanolab.json` → multi-file split

### Phase 2: Content — COMPLETE
Fill out the game's content:

8. **8 new towers + 3 new mechanics** (Plan 04) — DONE
   - 8 new TowerType entries (UV-C Sterilizer through Containment Drone)
   - 3 new mechanics: CHAIN_LIGHTNING, DEPLOY_SWARM, TETHER_BEAM
   - game_systems.gd split: tower_mechanics.gd + enemy_abilities.gd extracted
   - tower_data_new.gd for new tower definitions, double_wide support

9. **7 new enemies** (Plan 05) — DONE (completed in Phase 1, Item 6)
   - 8 new enemies + Cordyceps Sporeling added
   - Dual-weakness support implemented
   - Prion Sprinter (95 speed) added

10. **Research tree expansion** (Plan 10, 14) — DONE
    - Expanded to 145 nodes (93 tower + 16 global + 52 ability)
    - 6 ability unlocks + 46 ability upgrades in research_data_abilities.gd
    - RP rebalanced: 561 RP cost vs ~612 available (8.3% surplus)
    - Tower 13-20 costs reduced (unlocks 8→6, paths 12→8)

11. **Level generation** (Plan 06) — DONE
    - Python tools: generate_waves.py, generate_level.py, validate_level.py
    - 100 levels across 10 chapters (levels 61-100 in per-chapter GDScript files)
    - Deterministic seed-based generation, boss waves on chapter finals

### Phase 3: Polish & UI — COMPLETE

12. **Audio system** (Plan 09) — DONE
    - AudioManager rewritten with crossfade, beat-sync (140 BPM), per-chapter reverb
    - AudioStateMachine (RefCounted) with 7 states: MENU/PREP/COMBAT_LOW/COMBAT_HIGH/BOSS/VICTORY/DEFEAT
    - Ambient layer on separate bus, chapter preloading, graceful fallback for missing files
    - Audio buses created programmatically: Master, BGM, SFX, Ambient

13. **Settings screen** (Plan 16) — DONE
    - Tabbed settings UI: Audio (4 sliders), Display (text scale, screen shake, FPS), Gameplay (speed, auto-wave, camera), Language
    - GameSettings expanded with 7 new fields, all persisted via SaveManager
    - Save-on-change, language switches TranslationServer locale

14. **Bestiary / Lab Journal** (Plan 17) — DONE
    - "Pathogen Database" screen with enemy grid + detail panel
    - Chapter filter tabs + Boss tab, undiscovered enemies as silhouettes
    - BestiaryData helper (chapter mapping, damage names, ability names)
    - enemy_defeat_count tracking added to SaveData

15. **Achievement system** (Plan 18) — DONE
    - 44 achievements across 6 categories, ~82 RP from achievements
    - AchievementManager autoload with grant/progress/check API
    - Achievement popup (CanvasLayer 90, slide animation, queue system)
    - Achievement screen with filter tabs, progress bars for incremental
    - achievements.json save file with unlock state + progress

16. **Debug tools** (Plan 13) — DONE
    - DebugOverlay autoload (CanvasLayer 100) with F12 toggle, secret combo for release builds
    - Entity inspector (click enemy/tower for full state popup)
    - F1-F11 playtest commands (gold, battery, kill all, skip wave, invincibility, unlock all, screenshot, slow-mo)

### Phase 4: Platform & Release — COMPLETE
Ship it:

17. **Asset pipeline tools** (Plan 08) — DONE
    - Palette checker (`tools/asset_pipeline/palette_checker.py`)
    - Asset validator (`tools/asset_pipeline/asset_validator.py`)
    - PixelLab prompts file (`tools/asset_pipeline/PIXELLAB_PROMPTS.md`)
    - Actual sprite generation requires PixelLab MCP (user task)

18. **Audio creation** (Plan 09) — USER TASK (FL Studio)
    - FL Studio: 33-43 music tracks
    - SFX: 100+ sound effects
    - Audio system code complete

19. **Performance optimization** (Plan 12) — DONE
    - EntityPool (`scripts/game/entity_pool.gd`) — 150-entity pre-allocation
    - RenderCuller (`scripts/game/render_culler.gd`) — off-screen culling
    - MemoryMonitor (`scripts/debug/memory_monitor.gd`) — RAM tracking
    - FrameBudget (`scripts/game/frame_budget.gd`) — adaptive quality
    - Stress test tool (`tools/stress_test/`)

20. **Store integration** (Plan 02) — DONE
    - StoreManager autoload (IAP stubs, premium state, platform detection)
    - AnalyticsManager autoload (Firebase stubs, local event log)
    - AdManager autoload (AdMob stubs, frequency capping, COPPA)
    - SaveData expanded: is_premium, analytics_consent

21. **Privacy policy & legal** (Plan 19) — DONE
    - Privacy policy (`assets/legal/privacy_policy.txt`)
    - Consent screen (`scripts/ui/consent_screen.gd`)
    - Localized consent UI (en + es)

22. **Level editor** (Plan 06) — DONE
    - Level editor UI (`scripts/editor/level_editor.gd`) — grid painting, tool selection
    - Editor grid (`scripts/editor/editor_grid.gd`) — 26x17 grid rendering + mouse interaction
    - Wave editor (`scripts/editor/wave_editor.gd`) — wave composition UI
    - Level serializer (`scripts/editor/level_serializer.gd`) — JSON save/load
    - Level validator (`scripts/editor/level_validator.gd`) — path/grid/wave validation
    - Steam Workshop stub (`scripts/editor/workshop_stub.gd`)
    - Scene: `scenes/editor/level_editor.tscn`

## Parallel Work Opportunities

These can happen alongside any phase:
- **FL Studio music creation** — Independent of code
- **PixelLab sprite generation** — Independent after rendering refactor
- **Spanish translations** — Can be done after CSV system is in place
- **Level design** (hand-tuning) — After generator tool exists
- **Balance testing** — Ongoing throughout

## Milestones

| Milestone | Phase | What's Playable |
|-----------|-------|-----------------|
| M1: Sprite System | 0 | Game works with placeholder sprites instead of _draw() |
| M2: Core Systems | 1 | Camera, abilities, bosses all functional |
| M3: Full Content | 2 | 20 towers, 40 enemies, 100 levels, research tree |
| M4: Polished | 3 | Audio, settings, bestiary, achievements |
| M5: Ship Android+Steam | 4 | Store listings live, IAP working |
| M6: Ship iOS | 4+ | After Mac Mini acquired |

## Questions

1. **Parallel vs sequential**: Some phases can overlap. Should we try to parallelize (e.g., content creation alongside core expansion) or keep it strictly sequential for simplicity?
A: Parallelize.

2. **MVP scope**: If you wanted to ship a playable demo/beta faster, which features would you cut? Suggested MVP: Phase 0 + Phase 1 + first 3 chapters (30 levels) + 12 towers + no achievements/bestiary.
A: No features will be cut. This will be a complete game on launch.

3. **Testing cadence**: After each phase, should we do a full playtest pass? Or only at milestones?
A: Only at milestones.

4. **Art timing**: Should sprite generation happen in Phase 2 (alongside content) or Phase 4 (all at once)? Generating alongside lets you see art early, but generating all at once is more efficient for PixelLab batch processing.
A: Let's do Phase 4.

5. **Music timing**: You'll be creating music in FL Studio. Should this start during Phase 2 (one chapter at a time) or after all chapters are designed?
A: This will be done continuously throughout and will continue right up until launch.
