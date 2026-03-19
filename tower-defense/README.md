# Laboratory Defense TD

A 2D pixel art tower defense game built on the **Wander** engine (C++17, SDL3). Defend your lab against 30+ pathogen types using 12 science-themed towers across 60 levels.

- **Window:** 1280x720 (1040px game area + 240px side panel, 40px top HUD)
- **Grid:** 26x17 cells, 40px each
- **Targets:** Steam (Win/Mac/Linux), iOS, Android

## Build & Run

Requires CMake 3.25+ and SDL3 (built from source).

```bash
cd ~/games
~/.local/bin/cmake -B build -S .
~/.local/bin/cmake --build build --target tower_defense
cd build/tower-defense && ./tower_defense
```

**WSL2 X11 dependencies:**
```bash
sudo apt install libx11-dev libxext-dev libxrandr-dev libxcursor-dev \
    libxi-dev libxfixes-dev libxss-dev libxtst-dev libgl-dev
```

**Headless smoke test:**
```bash
cd build/tower-defense && SDL_VIDEODRIVER=dummy timeout 10 ./tower_defense
```

## Architecture

```
tower-defense/
├── src/
│   ├── main.cpp                       — Entry point, input bindings, save/settings init
│   ├── game/
│   │   ├── components.h               — All data types, enums, TowerDef/EnemyDef tables
│   │   ├── game_session.h/cpp         — Core game loop, all update systems
│   │   ├── level_data.h               — 60 level definitions across 6 chapters
│   │   ├── research.h                 — 61 research node definitions
│   │   ├── save_data.h                — Binary save format (stars, RP, unlocks)
│   │   ├── settings.h                 — Volume/display settings
│   │   ├── sprite_data.h              — SpriteDB, atlas metadata, AnimationSet
│   │   ├── sprite_loader.h/cpp        — Atlas PNG + animation JSON loading
│   │   └── sprite_renderer.h/cpp      — Sprite draw functions per category
│   └── scenes/
│       ├── app_globals.h              — Shared state passed to all scenes
│       ├── game_scene.h/cpp           — Main gameplay (rendering, input, particles)
│       ├── level_select_scene.h/cpp   — Chapter/level grid selection
│       ├── menu_scene.h/cpp           — Main menu
│       ├── research_scene.h/cpp       — Research tree UI
│       ├── results_scene.h/cpp        — Post-level results and star rating
│       └── settings_scene.h/cpp       — Audio/display settings
└── assets/sprites/                    — Atlas PNGs + JSON, raw sprite PNGs
```

### Scene Flow

```
Menu → LevelSelect → GameScene → Results
 ├→ Research
 └→ Settings
```

All scenes receive `AppGlobals&` with shared state: scene manager, input, fonts, save data, settings, sprites.

## Game Update Loop

Executed each frame in `game_update()` (game_session.cpp), in strict order:

1. **wave_update** — Spawn enemies from wave definitions
2. **path_update** — Move enemies along paths, apply speed auras (ChainLink, EnrageAura, SpeedBuff, PowerScaling)
3. **enemy_ability_update** — Special abilities (ToxinTrail, PeriodicShield, Regeneration, DisableTower, etc.)
4. **tower_update** — Fire towers, drain battery, BatteryGen (Solar Cell), Capacitor/Charger logic
5. **tower_buff_update** — Decay buff/debuff timers on TowerBuffState
6. **steam_pipeline_update** — Autoclave Path B linking and line-segment damage
7. **zone_update** — Persistent ground effect damage (Pipette/pH zones)
8. **status_update** — Decay status effects (slow, DoT, mark, sterilize, catalyze, freeze, silence, armor_reduce)
9. **death_update** — Remove dead entities, handle SplitOnDeath/SpawnOnDeath, emit events, award gold

## Tower Types

12 towers, each with a 5-tier upgrade table: base → tier2 → path A / path B / path C.

| Tower | Mechanic | Damage | Base Cost |
|-------|----------|--------|-----------|
| Halogen Lamp | PassiveAOE | Heat | 100 |
| Disinfectant Sprayer | TargetedCone | Chemical | 80 |
| Centrifuge | KnockbackAura | Physical | 120 |
| Microscope Laser | LockOnBeam | Light | 150 |
| Autoclave | BurstAOE | Heat | 130 |
| Pipette Dropper | ZoneDrop | Chemical | 90 |
| Magnetic Stirrer | SlowAura | Physical | 110 |
| Bunsen Burner | Directional | Heat | 100 |
| Cryogenic Cooler | SlowAura | Cold | 100 |
| Antibody Injector | DartShooter | Bio | 120 |
| pH Modulator | ZoneDrop | Chemical | 100 |
| Solar Cell Array | BatteryGen | None | 80 |

**10 Mechanics:** PassiveAOE, TargetedCone, KnockbackAura, LockOnBeam, BurstAOE, ZoneDrop, SlowAura, Directional, DartShooter, BatteryGen

**Battery system:** Towers with `battery_drain > 0` consume power per second. Solar Cell Array generates power (negative drain). Towers deactivate when battery reaches 0.

Towers 1-4 are unlocked by default; towers 5-12 require Research.

## Enemy Types

30 types across 5 tiers + 3 spawned types. Each enemy has a weakness (1.5x damage) and resistance (0.5x damage) from 7 damage categories: Heat, Chemical, Cold, Light, Physical, Bio, None.

**Tier 1 — Common:** Rhinovirus, E. Coli, Dust Mite, Candida Yeast, Pollen Spore, Staphylococcus

**Tier 2 — Uncommon:** Influenza, Salmonella, Strep Chain, Aspergillus, Rotavirus, Giardia

**Tier 3 — Dangerous:** MRSA, Norovirus, Tuberculosis, Plasmodium, Hookworm, H. Pylori

**Tier 4 — Severe:** HIV, Rabies Virus, Anthrax Spore, C. Difficile, Prion, Necrotizing Fasciitis

**Tier 5 — Boss:** Ebola Virus, Bubonic Plague, Smallpox, Biofilm Colony, Superbug, Pandemic Omega

**Spawned:** MiniYeast (from Candida split), TinySpore (from Pollen/Aspergillus), PoxNode (from Smallpox)

### Enemy Abilities (21 flags, bitmask)

SplitOnDeath, RangeDebuff, MutateAtHalf, ToxinTrail, ChainLink, SpawnOnDeath, SpeedBuff, PeriodicShield, Regeneration, ChemicalHeals, DisableTower, EnrageAura, ToxicDeath, Unkillable, Hemorrhage, InfectTower, CreateNodes, ShieldAura, RequireDebuff, PhaseShift, PowerScaling

### Damage Flow

1. `calc_damage(base, category, hp, edef, status)` — Applies weakness/resistance multipliers, status bonuses (sterilized +30%, catalyzed +50%, mark bonus), armor reduction
2. `apply_damage_shielded(gs, entity, pos, hp, dmg)` — Redirects damage through nearby Biofilm Colony shields before applying to HP

## Upgrade System

Each tower has a `TowerUpgradeTable` with 5 tiers:

```
[0] base    — Default placement stats
[1] tier2   — Straight upgrade (better stats)
[2] path A  — Specialization A (often changes mechanic)
[3] path B  — Specialization B (different approach)
[4] path C  — Specialization C (some towers have 2 paths, empty slot)
```

Upgrades are unlocked via the Research tree. Each tier has its own cost, stats, and sometimes a different mechanic entirely (e.g., Halogen Lamp path A becomes a LockOnBeam).

## Research & Progression

61 research nodes organized into 4 categories:

| Category | Count | Cost | Description |
|----------|-------|------|-------------|
| Tower Unlock | 8 | 3-5 RP | Unlock towers 5-12 |
| Tier 2 Upgrade | 12 | 3 RP | Unlock tier 2 for each tower |
| Path Specialization | 25 | 5 RP | Unlock path A/B/C for each tower |
| Global Bonus | 16 | 2-3 RP | +100 battery (x5), +50 gold (x5), +5% range (x3), +10% reward (x3) |

**RP earned from level stars:**
- 3 stars: lives remaining >= 80%
- 2 stars: lives remaining >= 50%
- 1 star: level completed

### Chapters (60 levels)

| Chapter | Levels | Name | Enemy Tiers |
|---------|--------|------|-------------|
| 1 | 1-10 | Orientation | Tier 1 |
| 2 | 11-20 | Escalation | Tier 1-2 |
| 3 | 21-30 | Arms Race | Tier 2-3 |
| 4 | 31-40 | Critical Mass | Tier 3-4 |
| 5 | 41-50 | Containment Breach | Tier 3-5 |
| 6 | 51-60 | Pandemic Protocol | All tiers |

## Balance Tool

Headless simulation tool at `tools/td_balance/` for verifying level solvability.

**Build & run:**
```bash
~/.local/bin/cmake --build build --target td_balance
cd build/tools/td_balance
./td_balance --verify-all --solutions ~/games/tools/td_balance/solutions
./td_balance --level 5 --verbose --solutions ~/games/tools/td_balance/solutions
```

**Flags:**
- `--verify-all` — Test all levels with solution files
- `--level N` — Test a specific level
- `--verbose` — Detailed placement/simulation output
- `--solutions DIR` — Path to solution JSON directory

**Solution JSON format:**
```json
{
    "level": 5,
    "towers": [
        {"type": "HalogenLamp", "gx": 6, "gy": 5, "place_before_wave": 0},
        {"type": "DisinfectantSprayer", "gx": 4, "gy": 5, "place_before_wave": 0}
    ]
}
```

## Key Constants

| Constant | Value | Location |
|----------|-------|----------|
| GRID_COLS | 26 | components.h |
| GRID_ROWS | 17 | components.h |
| CELL_SIZE | 40px | components.h |
| WINDOW_W | 1280px | main.cpp |
| WINDOW_H | 720px | main.cpp |
| PANEL_W | 240px | game_scene.cpp |
| HUD_H | 40px | game_scene.cpp |
| ENEMY_VISUAL_SIZE | 16px | game_scene.cpp |
| TOWER_VISUAL_SIZE | 32px | game_scene.cpp |

## Persistence

- **Save:** `labdefense.sav` (binary) — Level stars, RP spent, tower unlocks, global upgrades
- **Settings:** `labdefense_settings.bin` (binary) — Master/BGM/SFX volumes
