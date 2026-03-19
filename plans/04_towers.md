# 04 — Towers — IMPLEMENTED

## Decided

| Item | Decision |
|------|----------|
| **Total towers** | 20 |
| **Upgrade system** | Keep 5-tier: Base → Tier2 → Path A/B/C |
| **Path unlock cost** | 1.5x (floor) of tower unlock RP cost, or 5 RP if tower was free |
| **Battery towers** | Only 5 towers drain battery |
| **Tower 13-20 unlock** | 8 RP each |
| **New tower design** | Fill Light/Cold/Bio gaps; mimic real disease-fighting methods |
| **Tower synergies** | Defined via tower upgrade paths |
| **Battery towers (5)** | Halogen Lamp, Microscope Laser, UV-C Sterilizer, Photocatalytic Oxidizer, Electroporation Array |
| **2x1 towers (4)** | Electroporation Array, Photocatalytic Oxidizer, Sonic Disruptor, Autoclave |
| **Containment Drone** | 1x1 but moves between adjacent tiles (drone behavior) |
| **New mechanics (3)** | CHAIN_LIGHTNING, DEPLOY_SWARM, TETHER_BEAM |
| **Nanobot naming** | Both names as column in tower table |
| **Science review** | Inline in this document |

## Current 12 Towers

| # | Tower | Mechanic | Dmg Type | Battery | Unlock | Path RP Cost |
|---|-------|----------|----------|---------|--------|-------------|
| 1 | Halogen Lamp | PASSIVE_AOE | Heat | 2.0 drain | Free | 5 RP each |
| 2 | Disinfectant Sprayer | TARGETED_CONE | Chemical | 0 | Free | 5 RP each |
| 3 | Centrifuge | KNOCKBACK_AURA | Physical | 0 | Free | 5 RP each |
| 4 | Microscope Laser | LOCK_ON_BEAM | Light | 3.0 drain | Free | 5 RP each |
| 5 | Autoclave | BURST_AOE | Heat | 0 | 3 RP | 5 RP each |
| 6 | Pipette Dropper | ZONE_DROP | Chemical | 0 | 3 RP | 5 RP each |
| 7 | Magnetic Stirrer | SLOW_AURA | Physical | 0 | 3 RP | 5 RP each |
| 8 | Bunsen Burner | DIRECTIONAL | Heat | 0 | 3 RP | 5 RP each |
| 9 | Cryogenic Cooler | SLOW_AURA | Cold | 2.0 drain | 5 RP | 8 RP each |
| 10 | Antibody Injector | DART_SHOOTER | Bio | 0 | 5 RP | 8 RP each |
| 11 | pH Modulator | ZONE_DROP | Chemical | 0 | 5 RP | 8 RP each |
| 12 | Solar Cell Array | BATTERY_GEN | None | -3.0 gen | 5 RP | 8 RP each |

### Path RP Cost Calculation
- Free towers (1-4): No unlock cost → 5 RP per path (your specified default)
- 3 RP towers (5-8): floor(3 × 1.5) = 4 → but minimum is 5 → **5 RP per path**
- 5 RP towers (9-12): floor(5 × 1.5) = 7 → **7 RP per path**
- 8 RP towers (13-20): floor(8 × 1.5) = 12 → **12 RP per path**

**Issue**: 12 RP per path for late-game towers is very expensive. With 2-3 paths per tower, that's 24-36 RP per tower for full path access. More on this in Questions.

## New Towers 13-20: Proposed Designs

Based on your requirement to fill damage type gaps and mimic real disease-fighting methods:

### Damage Type Distribution (Current → Target)
| Damage Type | Current Towers | Target | Gap |
|------------|---------------|--------|-----|
| Heat | 3 (Halogen, Autoclave, Bunsen) | 3 | Covered |
| Chemical | 3 (Disinfectant, Pipette, pH Mod) | 3 | Covered |
| Physical | 2 (Centrifuge, Magnetic Stirrer) | 3 | +1 |
| Light | 1 (Microscope Laser) | 3 | +2 |
| Cold | 1 (Cryogenic Cooler) | 2 | +1 |
| Bio | 1 (Antibody Injector) | 3 | +2 |
| None/Utility | 1 (Solar Cell Array) | 3 | +2 |

### Proposed New Towers (Research-Based)

| # | Tower | Mechanic | Dmg Type | Battery | Real-World Basis |
|---|-------|----------|----------|---------|-----------------|
| 13 | **UV-C Sterilizer** | PASSIVE_AOE | Light | 3.0 drain | UV-C germicidal lamps used in hospitals to sterilize rooms |
| 14 | **Phage Deployer** | LOCK_ON_BEAM | Bio | 0 | Bacteriophage therapy — viruses that specifically target bacteria |
| 15 | **Sonic Disruptor** | BURST_AOE | Physical | 0 | Ultrasonic disruption used to lyse (burst) cell membranes |
| 16 | **Cryo Jet** | DART_SHOOTER | Cold | 0 | Cryotherapy / liquid nitrogen spray used in medical procedures |
| 17 | **Photocatalytic Oxidizer** | DIRECTIONAL | Light | 4.0 drain | Photocatalysis (TiO2 + UV) generates ROS that destroy pathogens |
| 18 | **Enzyme Sprayer** | TARGETED_CONE | Bio | 0 | Lysozyme and protease enzymes that break down pathogen cell walls |
| 19 | **Electroporation Array** | PASSIVE_AOE | Physical | 5.0 drain | Electrical pulses that create pores in cell membranes |
| 20 | **Containment Drone** | SLOW_AURA | None | 0 | Quarantine/containment protocols; utility/control nanobot |

### Battery Tower Distribution (5 Total — Final)

| Tower | Battery Drain |
|-------|---------------|
| Halogen Lamp | 2.0 |
| Microscope Laser | 3.0 |
| UV-C Sterilizer | 3.0 |
| Photocatalytic Oxidizer | 4.0 |
| Electroporation Array | 5.0 |

Cryo Cooler and Cryo Jet do NOT drain battery.

### Tower Distribution Across 10 Chapters
| Chapter | Auto-Unlock | Research-Unlock | Available |
|---------|------------|-----------------|-----------|
| 1 | Halogen, Disinfectant, Centrifuge, Microscope | — | 4 |
| 2 | — | Autoclave, Pipette | 6 |
| 3 | — | Magnetic Stirrer, Bunsen | 8 |
| 4 | — | Cryo Cooler, Antibody | 10 |
| 5 | — | pH Modulator, Solar Cell | 12 |
| 6 | — | UV-C Sterilizer, Phage Deployer | 14 |
| 7 | — | Sonic Disruptor, Cryo Jet | 16 |
| 8 | — | Photocatalytic Oxidizer, Enzyme Sprayer | 18 |
| 9 | — | Electroporation Array, Containment Drone | 20 |
| 10 | — | — (mastery chapter) | 20 |

### Upgrade Path Synergies (Per Your Request)

Each tower's upgrade paths should create synergy with other towers. Examples for new towers:

**Phage Deployer paths:**
- Path A: "Engineered Phage" — beam applies "infected" status, +20% Bio damage from all sources (synergy with Antibody Injector and Enzyme Sprayer)
- Path B: "Phage Swarm" — switches to DART_SHOOTER, fires multiple slow phages that stack damage

**Sonic Disruptor paths:**
- Path A: "Resonance Cascade" — larger burst radius, applies armor reduction (synergy with Physical towers)
- Path B: "Focused Pulse" — switches to LOCK_ON_BEAM, single-target massive Physical damage

**Containment Drone paths:**
- Path A: "Quarantine Protocol" — creates temporary walls on path (similar to proposed ability)
- Path B: "Scout Drone" — increases range of all nearby towers by 15% (synergy: place near Microscope Laser)

## Suggestions & Feedback

### 1. Existing Towers Need "Nanobot" Reframing
You said towers are nanobots. Current names like "Bunsen Burner" and "Centrifuge" are pure lab equipment. Options:
- **Keep equipment names** but add a subtitle: "Bunsen Burner" → "Bunsen Burner (Thermal Nanobot)"
- **Rename to nanobot names**: "Thermal Emitter," "Spin Separator," "Beam Cutter"
- **Hybrid**: Equipment names in the research lab (where you're "developing" them), nanobot codenames in gameplay

### 2. 10 Mechanics May Not Be Enough for 20 Towers
Currently 10 mechanics serve 12 towers (some shared: SLOW_AURA×2, ZONE_DROP×2). With 20 towers, more sharing is inevitable. But if too many towers share a mechanic, they feel samey. Consider:
- New mechanic: **CHAIN_LIGHTNING** — hits one target, then jumps to nearby enemies (for Electroporation Array)
- New mechanic: **DEPLOY_SWARM** — spawns multiple small projectiles that seek targets (for Phage Deployer)
- This brings mechanics to 12 for 20 towers — a better ratio

### 3. RP Economy Is Now Massive
With 20 towers, the research tree grows significantly:
- 16 tower unlocks (8 existing + 8 new at 8 RP each = 64 RP just for new unlocks)
- 20 tier 2 upgrades (3 RP each = 60 RP)
- ~50 path specializations (5-12 RP each = ~350 RP)
- 6 ability unlocks + upgrades (unknown RP)
- 16 global upgrades (existing = ~40 RP)
- **Total: ~514+ RP needed**
- **Available from 100 levels × 3 stars: 300 RP**

Players can unlock ~58% of the tree. Is that the right ratio?

## New Questions

1. **Battery tower count**: You said 5 towers should use battery. Currently 3 exist (Halogen, Laser, Cryo Cooler). If I add 2 more from the new towers, which 2 seem most appropriate? Or should I remove battery from one existing tower?
A: 

2. **New mechanics**: Should I add 1-2 new tower mechanics (CHAIN_LIGHTNING, DEPLOY_SWARM) for the new towers, or reuse existing mechanics?
A: Both. We should focus on adding new mechanics though, at least 3 more should be good.

3. **Path RP cost for late towers**: 12 RP per path (floor of 8×1.5) is expensive. A tower with 3 paths costs 8 + 12 + 12 + 12 = 44 RP total. That's almost 15% of all available RP on one tower. Should the multiplier be lower (1.25x?) or should there be a cap (e.g., max 8 RP per path)?
A: We want late towers to be good, so they should be costly. However, upon full completion, all should be unlockable.

4. **Tower names**: Should I keep lab equipment names or propose nanobot-themed names? This is a core branding decision.
A: Offer both options.

5. **Existing tower review**: You said "existing towers should be examined and researched to be appropriate." Should I research whether each existing tower's damage-fighting method is scientifically plausible? E.g., does a centrifuge actually make sense as a pathogen-fighting tool?
A: Yes. Examine each tower idea, the upgrades for the tower, and other aspects of the tower to make sure it is a realistic and viable option to be appropriate for the theme.

6. **Tower visual size**: New towers at 32×32 like existing? Or should some late-game towers be larger (occupy 2×1 cells) for visual distinction?
A: Some could occupy a 2x1 space. I am open to 5 of our towers doing that, if they are powerful and costly enough.

7. **Tower limit per level**: Is there a maximum number of towers a player can place on a single level? Grid space is the natural limit (buildable cells), but should there be an artificial cap for performance or balance?
A: No, the grid limit is fine.

8. **Tower sell value**: When you sell a tower, how much gold do you get back? Standard TD is 50-75% of total investment. What feels right?
A: 60% of total investment seems good.

9. **Two towers per chapter**: With the distribution I proposed, Chapter 10 has no new towers. Should it introduce a special "ultimate" tower instead? Or is 20 the hard cap?
A: 20 is the hard cap. The appeal to the late game chapters should be extra RP to upgrade existing towers further.

## Round 3 Questions

1. **Which 5 towers should be 2x1?** You approved up to 5 towers being 2x1 (larger, more powerful, more costly). Suggested: Electroporation Array, Photocatalytic Oxidizer, Sonic Disruptor, Autoclave, Containment Drone. Which 5 feel right?
A: Those feel correct. I think the containment drone can move between the two tiles, rather than being 2x1. It is a drone, after all. It should be able to move.

2. **Third new mechanic**: You want at least 3 new mechanics. CHAIN_LIGHTNING and DEPLOY_SWARM are proposed. For the third, options:
   - TETHER_BEAM — connects two towers, damages enemies crossing the beam line
   - ORBITAL — projectile orbits the tower, hitting anything in range radius
   - MINE_LAYER — places delayed detonation traps on the path
   Which appeals most, or suggest your own?
A: Tether beam sounds sweet.

3. **Scientific plausibility review**: You asked me to examine every tower for scientific plausibility. Should I do this as a separate document (e.g., `plans/04b_tower_science.md`) or add it inline to this plan?
A: Inline would be great, so we can keep this towers plan as focused and streamlined as possible.

4. **Nanobot naming**: You said "offer both options." For each tower, I'll provide:
   - Lab equipment name (current): e.g., "Bunsen Burner"
   - Nanobot codename: e.g., "Thermal Emitter"
   Should I add this as a column to the tower table in this plan, or create a separate naming document?
A: Add as a column.
