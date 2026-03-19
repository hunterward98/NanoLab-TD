# 10 — Core Systems

## Decided

| Item | Decision |
|------|----------|
| **Battery prominence** | Important internally, not a marketing feature. Only 5 towers use it. |
| **Status effects** | Creative visual indicators needed (beyond colored squares) |
| **Research rebalance** | Defer until all content is added |
| **Damage feedback** | Health bars + tiny hit effects. No damage numbers. |
| **Tutorial depth** | Level 2 covers advanced mechanics (battery, status, damage types) |
| **MasterPlan update** | Yes, update to include all undocumented systems |
| **Stacking formula** | `total = base_effect ^ (1 + log2(count))` — diminishing returns |
| **Settings layout** | Tabbed (Audio / Display / Gameplay / Language / Privacy) |
| **Save format** | Multiple JSON files in `user://nanolab/` directory |
| **Research prerequisites** | Must unlock tower before its path specializations appear (cross-category) |

## System 1: Battery / Power

### Updated Design (5 Battery Towers)
Currently 3 towers drain battery. You said "only 5 towers." Final battery tower list:

| Tower | Drain | Notes |
|-------|------:|-------|
| Halogen Lamp | 2.0-5.0 | Existing |
| Microscope Laser | 3.0-8.0 | Existing |
| Cryogenic Cooler | 2.0-5.0 | Existing |
| UV-C Sterilizer (new #13) | 3.0-6.0 | New Light AOE |
| Photocatalytic Oxidizer (new #17) | 4.0-7.0 | New Light Directional |

Solar Cell Array generates: -3.0 to -5.0 (unchanged)

**Removed from battery drain consideration**: Cryo Jet (#16) and Electroporation Array (#19) will NOT drain battery, keeping the count at 5.

### Battery Economy
- 5 drain towers competing for limited battery
- Solar Cell generates 3-5/s per cell
- A player using all 5 battery towers needs multiple Solar Cells
- Battery capacity starts at 200, upgradeable via research (+100 × 5 = 700 max)
- This creates a "power grid management" subgame within the TD

### For MasterPlan
> "Five specialized nanobot towers require battery power to operate. The Solar Cell Array generates power, while other battery towers drain it continuously. If battery reaches zero, all powered towers deactivate until power is restored. Players must balance offensive power against energy generation — too many power-hungry towers without Solar Cells means a blackout at the worst possible moment."

## System 2: Status Effects

### Current Status Effects

| Status | Effect | Duration | Source | Visual (Current) | Visual (Proposed) |
|--------|--------|----------|--------|------------------|-------------------|
| Sterilized | +30% damage taken | 3-5s | Tower paths | Colored square | Subtle green aura, "clean" sparkle particles |
| Catalyzed | +50% damage taken | 3-5s | Pipette Path B | Colored square | Bright green bubble particles, fizzing |
| Mark | +N% damage (variable) | Varies | Tower abilities | Colored square | Red crosshair/target above enemy |
| Armor Reduction | Reduces armor | Varies | Tower abilities | None | Cracked/broken armor icon |
| Frozen | 0 speed + visual | 2-3s | Cryo Cooler/Freeze ability | Blue tint | Ice encasement, frost particles, blue overlay |
| Slowed | Reduced speed | Varies | Slow aura towers | None | Speed lines (reversed), slight blue trail |
| Burning | DPS over time | From fire interactions | Ability combos | None | Flame particles, orange glow |

### New Status Effects (From New Towers/Abilities)
| Status | Effect | Source | Visual |
|--------|--------|--------|--------|
| Infected | +20% Bio damage taken | Phage Deployer Path A | Green/purple virus particles orbiting enemy |
| Disrupted | -30% speed + -50% abilities | Sonic Disruptor | Vibration lines, dazed stars |
| Electrified | Chain damage to nearby enemies | Electroporation Array | Electric arcs jumping between close enemies |
| Quarantined | Cannot use abilities (silenced) | Containment Drone Path A | Yellow caution tape icon, hazard symbol |

### Status Effect Communication Strategy

**Priority 1**: Effects must be readable at 16×16 enemy size (very small).
**Priority 2**: Multiple stacked effects must not obscure the enemy sprite.
**Priority 3**: Color-blind friendly (don't rely solely on red/green distinction).

**Proposed system:**
1. **Particle effects** around the enemy (not on it) — visible even at small sizes
2. **Small icon** above health bar (8×8 icons, max 3 shown at once)
3. **Color tint** on the enemy sprite itself (subtle)
4. **Priority rendering**: If more than 3 statuses, show the most impactful 3

## System 3: Damage Calculation (Unchanged)

```
1. Base damage from tower/ability
2. Check ChemicalHeals (C. difficile healed by Chemical)
3. Weakness (1.5x) or Resistance (0.5x)
4. Status multipliers: sterilized (+30%), catalyzed (+50%), mark, infected (+20%)
5. Subtract armor (base - armor_reduction)
6. Floor at 0
7. Biofilm Colony shield redirect
```

### Hit Effect System (New)
Per your request: "tiny effects when enemies take damage"

| Damage Type | Hit Effect |
|-------------|-----------|
| Heat | Small orange/red flash, 1-2 ember particles |
| Chemical | Green splash, 1 drip particle |
| Cold | Blue crystallization flash |
| Light | White/purple flash, brief glow |
| Physical | Gray impact spark, slight knockback visual |
| Bio | Pink/magenta pulse |
| None | White flash |

Implementation: On each `apply_damage_shielded()` call, push a `TOWER_HIT` event with the damage category. The rendering layer draws a 2-3 frame hit effect at the enemy's position.

## System 4: Research Tree (Massive Expansion Needed)

### Current Tree: 61 nodes, ~255 RP total cost
### New Tree Estimate with All Additions:

| Category | Items | RP Cost | Total |
|----------|------:|--------:|------:|
| Tower Unlocks (existing 8) | 8 | 3-5 each | ~32 |
| Tower Unlocks (new 8) | 8 | 8 each | 64 |
| Tier 2 Upgrades (all 20) | 20 | 3 each | 60 |
| Path Specializations (existing ~25) | 25 | 5-8 each | ~150 |
| Path Specializations (new ~16) | 16 | 12 each | ~192 |
| Ability Unlocks | 6 | 1-8 each | ~30 |
| Ability Upgrades | ~50 nodes | 3-10 each | ~210 |
| Global: Battery (5 tiers) | 5 | 2 each | 10 |
| Global: Gold (5 tiers) | 5 | 2 each | 10 |
| Global: Range (3 tiers) | 3 | 3 each | 9 |
| Global: Reward (3 tiers) | 3 | 3 each | 9 |
| **TOTAL** | **~149 nodes** | | **~776 RP** |

### RP Available
- 100 levels × 3 stars = **300 RP**
- Player can unlock **~39%** of the tree

**This is very restrictive.** Players will feel locked out of most content. Options:
1. Reduce costs across the board
2. Add RP sources (boss kills, achievements, chapter completion bonuses)
3. Accept 39% as intentional (extreme specialization)
4. Defer rebalancing (your stated preference)

### For MasterPlan
> "The research tree contains ~149 nodes spanning tower unlocks, upgrades, path specializations, ability unlocks and upgrades, and global bonuses. With ~300 RP available from completing all 100 levels with 3 stars, players can unlock roughly 40% of the tree, forcing deep specialization. This creates radically different playstyles — a player who invests in abilities plays very differently from one who invests in tower paths."

## System 5: Wave / Spawn System

### Wave Generation Tool (Aligned with Enemies Plan)

The wave system needs to support:
- Variable wave counts (5-30 per level)
- Boss spawns on chapter-final levels
- Mixed enemy types per wave
- Difficulty scaling across 100 levels
- Enemy type availability per chapter

### Wave Definition Format
```json
{
  "level": 25,
  "chapter": 3,
  "waves": [
    {
      "wave_num": 1,
      "groups": [
        {"enemy_type": "RHINOVIRUS", "count": 8, "spawn_delay": 1.0},
        {"enemy_type": "E_COLI", "count": 5, "spawn_delay": 1.2}
      ]
    },
    {
      "wave_num": 15,
      "groups": [
        {"enemy_type": "MRSA", "count": 3, "spawn_delay": 2.0},
        {"enemy_type": "TUBERCULOSIS", "count": 1, "spawn_delay": 0}
      ],
      "boss": "OMEGA_TUBERCULOSIS",
      "boss_spawn_percent": 0.4
    }
  ]
}
```

## System 6: Event System (Expanded)

### Current Events
ENEMY_DEATH, ENEMY_BREACH, TOWER_FIRED, TOWER_HIT, WAVE_START

### New Events Needed
| Event | Trigger | Data |
|-------|---------|------|
| ABILITY_USED | Player uses ability | type, position, radius |
| ABILITY_TOWER_COMBO | Ability interacts with tower | combo_type, position |
| BOSS_WARNING | Boss about to spawn | boss_type |
| BOSS_SPAWN | Boss enters map | boss_type, path |
| LEVEL_EVENT | Dynamic event triggers | event_type, affected_cells |
| HAZARD_DESTROYED | Player removes hazard | hazard_type, position |
| STATUS_APPLIED | Status effect applied to enemy | status_type, enemy_id |
| CAMERA_SHAKE | Explosion or boss entrance | intensity, duration |

## System 7: Localization System (NEW)

### Architecture
Godot has built-in localization via `tr()` function and CSV/PO files.

```
Required files:
  assets/locale/en.csv       — English strings
  assets/locale/es.csv       — Spanish strings

CSV format:
  key,en,es
  TOWER_HALOGEN_LAMP,"Halogen Lamp","Lámpara Halógena"
  ENEMY_RHINOVIRUS,"Rhinovirus","Rinovirus"
  TUTORIAL_WELCOME,"Welcome to NanoLab!","¡Bienvenido a NanoLab!"
```

### Scope of Translatable Strings
| Category | Estimated Strings |
|----------|------------------:|
| Tower names (20 × 5 tiers) | 100 |
| Tower descriptions | 20 |
| Enemy names | 40 |
| Enemy flavor text | 40 |
| Research node names | ~149 |
| Research descriptions | ~149 |
| Ability names | 6 |
| Ability descriptions | 6 |
| Tutorial messages | ~30 |
| UI labels | ~50 |
| Chapter names | 10 |
| Level event messages | ~15 |
| Boss warning text | 10 |
| Misc UI | ~25 |
| **Total** | **~650 strings** |

### Implementation Priority
**Do this BEFORE adding more content.** Every new string added without a translation key is technical debt.

## Suggestions & Feedback

### 1. 39% Research Unlock Is Too Low
Players who complete the entire game can only access 39% of the research tree. This means:
- They can't try 61% of upgrade paths
- Many towers will remain at base/tier2 forever
- Abilities will be mostly unupgraded
- This feels punishing, not strategic

**Recommendation**: Target 55-65% unlockable. Either:
- Add RP bonus sources (chapter completion = +10 RP, boss kills = +3 RP)
- Reduce late-game costs (path specializations from 12 to 8 for new towers)
- Add RP from replaying levels (small diminishing returns)

### 2. Hit Effects Need Performance Budget
20 towers firing simultaneously, each generating hit effects with particles — this could be 60+ particle effects per frame on mobile. Consider:
- Pool particle effects (reuse, don't create new)
- Limit concurrent hit effects to 20
- Simplify effects on mobile (fewer particles, shorter duration)

### 3. Localization Architecture Must Come First
If you add 40 new enemies, 8 new towers, 6 abilities, and 100 levels of wave text — and THEN try to add localization — you'll have 650+ hardcoded strings to extract. Start the translation system now.

## New Questions

1. **RP economy goal**: What percentage of the research tree should a "completionist" player (100 levels, all 3-starred) be able to unlock? 40%, 55%, 70%?
A: Let's do 100%.

2. **RP bonus sources**: Should bosses, chapter completions, or achievements grant bonus RP beyond the level star system?
A: Yes to all three.

3. **Research tree UI**: With ~149 nodes, the current research tree UI (designed for 61 nodes) won't fit. Should it scroll, zoom, or use tabbed categories?
A: Tabbed categories to start.

4. **Localization timing**: Should we implement the translation CSV system now (before adding more content) or after the content is finalized?
A: Add it now, and add an instruction to CLAUDE.md to always consider localization for new content, menus, and anything else that might apply.

5. **Hit effect budget**: On mobile, how many simultaneous visual effects are acceptable before performance degrades? This affects particle counts, effect duration, and pooling strategy.
A: I am unsure. I feel like more than 20 effects at the same time could feel cluttered so we probably want to limit in there just for the visual appeal.

6. **Status effect stacking**: Can the same status be applied multiple times? E.g., two Cryo Coolers both applying "frozen" — does it stack (double slow) or refresh (reset timer)?
A: Yes they can stack, but they do not stack additively. They will stack multiplicatively. I also want to make sure that stacking will not be too powerful, for example: if a cooler slows an enemy 2x, a second cooler will not slow them 4x. It will only slow them 3x. That is just an example and should not be how much the cooler actually slows enemies, but how the coolers effect stacking should behave and scale.

7. **New events integration**: The event system needs expansion for abilities, bosses, and level events. Should these be additional `GameEventType` enum values, or a separate event system?
A: Whatever is best that fits our development philosophy.

8. **Camera shake**: Should explosions, boss entrances, and ability-tower combos trigger camera shake? How intense — subtle or dramatic?
A: No

9. **Settings expansion**: With new features, the settings menu needs to grow. Text scaling, speed options, camera sensitivity, individual volume sliders, language selection. Should I design the updated settings screen?
A: Yes please add those.

10. **Save data expansion**: The save file needs to store ability unlocks, ability upgrades, ability loadouts, hazard removal progress, boss defeats, and localization preference. Should this be a single JSON file or split into multiple?
A: Whatever will be the most modular, maintainable, and most performant.

## Round 3 Questions

1. **Multiplicative stacking formula**: You gave the example: 2 coolers should slow 3x, not 4x (diminishing returns). Proposed formula:
   `total_multiplier = 1 + (base_effect × count) / (1 + 0.5 × (count - 1))`
   - 1 cooler (2x slow): result = 2x
   - 2 coolers: result = 3.67x (close to your 3x example)
   - 3 coolers: result = 4x (heavy diminishing returns)

   Alternative simpler formula: `total = base_effect ^ (1 + log2(count))`
   - 1 cooler: 2x
   - 2 coolers: 2^1.5 = 2.83x
   - 3 coolers: 2^1.58 = 3x

   Which formula feels better, or should I adjust to match your 3x example exactly?
A: The alternative, simpler formula seems ideal.

2. **Settings screen layout**: You requested a settings design. Should settings be a single scrollable page, or tabbed (Audio / Display / Gameplay / Controls)?
A: Tabbed.

3. **Save data format**: You said "most modular, maintainable, and performant." Options:
   - **Single JSON file** with sections (current approach, simple)
   - **Multiple JSON files** (progress.json, settings.json, loadouts.json — modular but more I/O)
   - **SQLite database** (most performant for complex queries, overkill for this scope)
   Which approach?
A: Multiple JSON files.

4. **Research tree prerequisite chains**: With tabbed categories, should there be cross-category prerequisites? E.g., must unlock a tower before its path specializations appear? Or should each tab be independent?
A: Must unlock a tower before path specializations appear.
