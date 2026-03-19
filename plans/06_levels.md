# 06 — Levels & Stage Design — IMPLEMENTED

## Decided

| Item | Decision |
|------|----------|
| **Chapters** | 10 (expanded from 6) |
| **Levels per chapter** | 10 (= 100 total levels) |
| **Lab names** | Real names when legal; parody names when needed |
| **Blocked cells** | Fixed per level (for optimization) |
| **Exits** | Up to 2 exits; dual-exit levels rare, late chapter only |
| **Waves per level** | Variable: 5 minimum → 30 for final level |
| **Environmental hazards** | Yes, destroyable/removable by player |
| **Dynamic level events** | Yes, including permanent path changes |
| **Level editor** | Yes, for Steam (justifies higher price) |
| **Level generation** | Procedural but repeatable; tool to modify easily |

## 10 Chapters — Lab Theme Proposals

| Ch | Name | Real Lab Inspiration | Parody Name | Theme | Color Vibe |
|----|------|---------------------|-------------|-------|------------|
| 1 | Orientation | Teaching hospital lab | Newcomb General Research | Clean Lab | White/gray/blue |
| 2 | Escalation | CDC Atlanta | Center for Disease Control (public, OK to use) | Culture Lab | Tan/brown |
| 3 | Arms Race | USAMRIID (Fort Detrick) | Fort Derrick Bio Lab | Biohazard Wing | Yellow-green |
| 4 | Critical Mass | Institut Pasteur | Pasteur Institute (public, OK) | Containment Zone | Dark purple |
| 5 | Containment Breach | Wuhan Institute of Virology | Wushan Institute of Viral Research | Outbreak Ward | Red-brown |
| 6 | Pandemic Protocol | Porton Down (UK) | Porton Downs Defence Lab | Core Facility | Navy blue |
| 7 | Dark Research | NIH (Bethesda) | National Institutes of Health (public, OK) | Underground Lab | Dark gray/green |
| 8 | Frozen Archive | Svalbard (seed vault concept) | Svalbard Pathogen Archive | Cryo Facility | Ice blue/white |
| 9 | Final Containment | VECTOR (Russia) | Vektor Biocontainment | Red Zone | Red/black |
| 10 | Ground Zero | Fictional (no real equivalent) | NanoLab Prime | Nanobot Core | Neon blue/white |

**Legal notes:**
- CDC, NIH, Pasteur Institute are public/government institutions — names can be referenced freely
- USAMRIID, WIV, VECTOR, Porton Down are more sensitive — parody names recommended
- Chapter 10 should be fictional (the player's own lab) for narrative closure

## Wave Scaling Formula

```
waves_for_level(chapter: int, level_in_chapter: int) -> int:
    base = 5
    chapter_bonus = (chapter - 1) * 1  # +1 wave per chapter
    level_bonus = (level_in_chapter - 1) * scale

    # Scale increases with chapter
    if chapter <= 3: scale = 1.5
    elif chapter <= 6: scale = 2.0
    else: scale = 2.5

    return clamp(base + chapter_bonus + floor(level_bonus), 5, 30)
```

**Example wave counts:**
| Level | Ch 1 | Ch 5 | Ch 10 |
|-------|------|------|-------|
| 1 | 5 | 9 | 14 |
| 5 | 11 | 17 | 24 |
| 10 | 18 | 27 | 30 |

## Environmental Hazards System

### Core Concept
Hazards are interactive map objects that occupy grid cells. They affect gameplay and can be destroyed/removed by the player for a gold cost or by using abilities.

### Proposed Hazard Types

| Hazard | Effect | Removal | Chapter Introduced |
|--------|--------|---------|-------------------|
| **Leaking Pipe** | Floods adjacent path cells, slowing enemies 20% but also reducing tower range by 15% | 50 gold to repair | 2 |
| **Exposed Wiring** | Periodically electrifies adjacent cells, dealing 10 Physical dmg to enemies AND disabling adjacent towers for 1s | 75 gold to insulate | 3 |
| **Chemical Spill** | Blocks a buildable cell. Enemies passing adjacent cells take 5 Chemical DPS | 100 gold to clean | 4 |
| **Power Conduit** | Drains 2 battery/s while active. Destroying it removes drain but also removes power to adjacent tower cells (they lose battery bonus) | 60 gold to reroute | 5 |
| **Containment Breach** | Spawns 2-3 weak enemies every 30s from this cell | 150 gold to seal | 6 |
| **Biohazard Vent** | Periodically releases toxic cloud that heals enemies in radius for 3s | 120 gold to shut | 7 |
| **Cryo Leak** | Freezes adjacent buildable cells — towers placed there fire 30% slower | 80 gold to patch | 8 |
| **Radiation Source** | All towers within 2 cells deal +20% damage but lose 1 HP/s (tower degradation) | 200 gold to contain | 9 |

### Player Interaction
- Hazards are visible during prep phase
- Player can tap/click a hazard to see its effect and removal cost
- Removing a hazard costs gold (spent immediately)
- Some hazards are beneficial to keep (Chemical Spill damages enemies, Radiation Source boosts damage)
- **Strategic choice**: spend gold removing hazards or building towers?

## Dynamic Level Events (6+ Ideas)

Per your request — events that change the level mid-game, adding visual flair and gameplay impact:

### 1. **Emergency Path Reroute** (Permanent)
- **Trigger**: After wave 6 (configurable)
- **Effect**: A section of path collapses/gets blocked. A new path section opens. Enemies reroute permanently.
- **Impact**: Towers placed for the old path are now mispositioned. Player must adapt.
- **Visual**: Flashing warning lights, dust particles, path tiles animate changing.

### 2. **Power Outage** (Temporary, 30s)
- **Trigger**: At wave start (random chance, or specific wave)
- **Effect**: All overhead lights go dark. Game area dims significantly. Battery drain doubles.
- **Impact**: Battery-dependent towers may deactivate. Player visibility reduced.
- **Visual**: Lights flicker and die. Emergency red lights pulse. Towers with battery show warning icons.

### 3. **Lockdown Protocol** (Temporary, 20s)
- **Trigger**: When a boss enters the map
- **Effect**: Blast doors slam shut on parts of the map, temporarily blocking 2-3 buildable cells but also slowing all enemies by 25%.
- **Impact**: Some towers are blocked off, but enemies move slower — net benefit if player planned well.
- **Visual**: Steel doors animate closing, warning klaxons, flashing amber lights.

### 4. **Contamination Spread** (Progressive, Permanent)
- **Trigger**: Every 5 waves, a contamination zone expands from a fixed point
- **Effect**: Buildable cells become "contaminated" — towers placed there deal 20% less damage. Spreads to adjacent cells over time.
- **Impact**: Gradually reduces viable tower positions, forcing player to adapt strategy.
- **Visual**: Green/purple creeping effect on floor tiles, bubbling particles, glow.

### 5. **Equipment Malfunction** (Temporary, 15s)
- **Trigger**: Random, once per level (mid-game)
- **Effect**: One random tower type malfunctions — ALL towers of that type fire 50% slower for 15s.
- **Impact**: Forces diverse tower compositions. Single-type strategies get punished.
- **Visual**: Affected towers spark, shake, display "!" icon.

### 6. **Emergency Reinforcement** (One-time Bonus)
- **Trigger**: When player drops below 50% lives
- **Effect**: An emergency supply drop appears on a random buildable cell. Tapping it grants +50 gold and removes the supply crate.
- **Impact**: Comeback mechanic for struggling players. Only triggers once per level.
- **Visual**: Flashing beacon, supply crate parachuting in, pulsing glow.

### 7. **Path Flood / Decontamination** (Temporary, 10s)
- **Trigger**: Between specific waves
- **Effect**: All enemies on the path are slowed by 50% as decontamination foam floods the paths. All zone effects (player and enemy) are cleared.
- **Impact**: Resets the battlefield. Good for the player if enemies had toxin trails, bad if player had zone towers active.
- **Visual**: White foam floods paths, fizzing sound effect.

### 8. **Satellite Scan** (One-time Intel)
- **Trigger**: Start of wave containing a new enemy type the player hasn't seen
- **Effect**: Pauses briefly, highlights the new enemy, shows its weakness and ability in a tooltip.
- **Impact**: Educational moment — teaches the player about new threats without a formal tutorial.
- **Visual**: Scanner sweep effect across the map, enemy highlighted with targeting reticle.

## Level Generation Tool

### Architecture
```
Tool: tools/level_generator/

Files:
  generate_level.py        — Core procedural generation
  level_template.json      — Template for hand-editing
  validate_level.py        — Checks path connectivity, balance
  edit_level_gui.py        — Simple tkinter/pygame GUI for visual editing

Workflow:
  1. Run: python3 generate_level.py --chapter 5 --level 3
  2. Outputs: levels/ch5_level3.json
  3. Open in editor: python3 edit_level_gui.py levels/ch5_level3.json
  4. Hand-tune paths, blocked cells, waves, hazards
  5. Export to level_db.gd format
```

### Generation Algorithm
```
1. Place paths:
   - Start from left edge (1-3 entrance points)
   - Navigate to right edge (1-2 exit points)
   - Use waypoints with minimum path length requirement
   - Ensure paths don't overlap excessively
   - Later chapters: more complex paths (splits, converges, spirals)

2. Place blocked cells:
   - Randomly place 5-15 blocked cells (scales with chapter)
   - Not adjacent to path (leave buildable space around paths)
   - Cluster blocked cells for visual coherence (lab equipment groups)

3. Place hazards:
   - 0-3 hazards per level (scales with chapter)
   - Place adjacent to paths or in buildable areas
   - Type drawn from chapter-appropriate pool

4. Set resources:
   - Starting gold: scales with difficulty
   - Battery: scales with chapter
   - Lives: 20 standard

5. Generate waves:
   - Use wave_generator.py (see enemies doc)
   - Boss on final wave of chapter-final levels

6. Validate:
   - All paths reachable from entrance to exit
   - Sufficient buildable cells (minimum 30)
   - No isolated buildable areas (player can reach all build spots)
   - Wave difficulty progression is smooth
```

## Level Editor (Steam)

### Scope
- Players can create custom levels with paths, blocked cells, hazards
- Share via Steam Workshop
- Custom wave compositions
- Play other players' levels
- Rate and favorite levels

### Technical Requirements
- Level serialization format (JSON)
- Steam Workshop integration (Steamworks API)
- Level validation (paths must connect, minimum buildable cells)
- Preview image generation
- Difficulty rating (auto-calculated from waves)

## Suggestions & Feedback

### 1. 100 Levels Is a Huge Content Commitment
With procedural generation + hand-tuning, this is achievable. But each level also needs:
- Unique path layout
- Wave composition
- Balance testing
- Environmental hazards (later chapters)
- Dynamic events (specific triggers)

**Recommendation**: Generate all 100 procedurally, then hand-tune the first 30 (Chapters 1-3) for the initial release. Chapters 4-10 can be refined in updates.

### 2. Dual-Exit Levels Need Careful Design
With 2 exits, the player can't create a single "kill zone" choke point. This is much harder. I'd suggest:
- Only 2-3 dual-exit levels per chapter (levels 8-10 of chapters 7+)
- Dual exits should converge nearby (not on opposite sides of the map)
- Give extra starting gold on dual-exit levels to compensate for the challenge

### 3. Dynamic Events Need Per-Level Configuration
Not every level should have every event type. Suggest:
```json
{
  "events": [
    {"type": "path_reroute", "trigger_wave": 6, "affected_cells": [[5,3],[5,4],[5,5]]},
    {"type": "power_outage", "trigger_wave": 10, "duration": 30}
  ]
}
```
This keeps events hand-crafted per level rather than random — more control, better balance.

### 4. The Level Editor Is a Significant Project
A full level editor with Steam Workshop is essentially a second product. Consider:
- **MVP editor**: Grid-based editor, export/import JSON, local sharing only
- **Full editor**: Steam Workshop, rating system, browsing, auto-validation
- Ship the MVP with launch, add Workshop in a post-launch update

## New Questions

1. **Chapter 7-10 names**: I proposed names and themes above. Do these resonate? Would you prefer different real-world lab inspirations?
A: Yes these are good. We can rename later.

2. **Level events — random or scripted?**: Should dynamic events trigger at fixed waves (scripted per level) or randomly with a probability? Scripted = more balanced but less replay variety. Random = more surprising but potentially unfair.
A: Scripted.

3. **Hazard removal abilities**: Can player abilities interact with hazards? E.g., UV Flash destroys a Biohazard Vent, Emergency Freeze stops a Containment Breach?
A: Yes.

4. **Path reroute preview**: When a path is about to change, should the new path be shown as a dotted line for 10 seconds before it activates? Or is a surprise reroute more exciting?
A: Surprise.

5. **Level editor — mobile or Steam only?**: You mentioned the editor justifies the Steam price. Should mobile players also have access, or is it a Steam exclusive?
A: Steam exlusive. It will have a higher price on steam.

6. **Level validation strictness**: How strict should the procedural generator's validation be? Should every level be completable by a "perfect player"? Or can some levels be intentionally near-impossible to encourage specific research unlocks?
A: Every level should be completable, but it should be near-impossible and offer at least 20 possible combinations. There are a lot of possibilities with tower placement, upgrade paths, etc, so 20 combinations seems sufficient given the amount of variables.

7. **Hand-tuning tool**: For the editing tool, do you prefer a standalone Python GUI, a web-based editor, or an in-Godot editor (custom scene)?
A: We can do the godot editor, but I am open to the best idea for our use case.

8. **Chapter narrative**: Should each chapter have a brief intro/outro text? E.g., "Welcome to the CDC. We've detected unusual pathogen activity in the culture labs. Prepare your nanobots." This adds flavor and frames the lab theme.
A: Yes, a little intro to each new chapter will add great flair.

9. **Environmental hazard density**: Early chapters (1-3) should have 0-1 hazards per level. When should they ramp up? Chapter 5+? Or gradual from Chapter 2?
A: They should ramp up in Chapter 2 immediately, and have 0-2 hazards per level.

10. **Event frequency**: How many dynamic events per level? 0-1 for early chapters, 2-3 for late chapters? Or should some levels have none to give the player a "clean" experience?
A: 0-2 for late chapters. Some will have none.
