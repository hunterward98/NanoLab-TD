# 07 — Player Active Abilities — CORE IMPLEMENTED

## Decided

| Item | Decision |
|------|----------|
| **Total abilities** | 6 |
| **Equipped at once** | Max 3, swap at research lab |
| **Iso alcohol DPS** | Half the weakest enemy's HP over 10s |
| **Unlock progression** | First ability via research after Level 1; second after Chapter 1 completion |
| **Upgradeable** | Yes, individual aspects (range, damage, cooldown, duration) via research |
| **Cooldown scaling** | Scales with game speed (2x speed = 2x cooldown tick rate) |
| **Multiple zones** | Yes, if duration/cooldown allows |
| **Ability-tower interactions** | Yes (e.g., iso alcohol + fire = explosion). Need assets. |
| **Input** | Key/click to select, then click to place (desktop). Tap to select, tap to place (mobile). |
| **Enemy immunity** | No — abilities affect all enemies equally |
| **Tutorial** | Unlock first ability via research after Level 1, tutorial in Level 2 |
| **Story-gated (3)** | Iso Alcohol (after L1, 1 RP freebie), Emergency Freeze (after Ch1), UV Flash (after Ch3) — lower RP cost |
| **RP-locked (3)** | Quarantine Barrier, Adrenaline Surge, Emergency Power — full RP cost |
| **Quarantine Barrier** | Enemies reroute if alternate path exists, otherwise pile up. Barrier has HP that enemies attack. |
| **Interaction hints** | Tooltips appear once player has both the tower and ability unlocked |
| **Story-gated RP cost** | Lower than RP-locked abilities (story gate is part of the cost) |

## Iso Alcohol DPS Calculation

You said: "damages the weakest enemy by half assuming it is within the alcohol zone the whole time."

**Weakest enemy context matters:**
- Global weakest: Tiny Spore (10 HP, spawned type) — not relevant for ability balancing
- Chapter 1 weakest: Dust Mite (15 HP)
- Using Dust Mite: 7.5 HP damage over 10s = **0.75 DPS (Chemical)**

**Problem**: 0.75 DPS is nearly useless against anything beyond Tier 1 enemies. A Rhinovirus (30 HP, Chemical-weak) at 1.5x weakness would take 30 / (0.75 × 1.5) = 26.7 seconds to kill — longer than the zone lasts.

**Suggestion**: Use the weakest *regular* enemy in the chapter where the ability is introduced (Chapter 1). Dust Mite has 15 HP. "Half damage over 10s" = 7.5 damage. But I'd recommend scaling this to be:
- **Base DPS**: 1.5 (kills Dust Mite in 5s if standing still, half-kills in 5s if passing through)
- **Upgraded DPS**: 3.0, 5.0, 8.0 (through research upgrades)
- This makes the ability useful early but not game-breaking late

## 6 Abilities — Full Design

| # | Ability | Type | Dmg Type | Effect | Duration | Cooldown | Unlock |
|---|---------|------|----------|--------|----------|----------|--------|
| 1 | **Iso Alcohol Wash** | AoE Zone | Chemical | 60px radius, 1.5 DPS, enemies slowed 10% | 10s | 30s | Research (after Level 1) |
| 2 | **Emergency Freeze** | AoE Slow | Cold | 80px radius, all enemies frozen (0 speed) for duration | 3s | 45s | After Chapter 1 |
| 3 | **UV Flash** | AoE Burst | Light | 100px radius, instant 40 dmg + "sterilized" for 5s | Instant | 60s | Research (Chapter 3) |
| 4 | **Quarantine Barrier** | Path Block | None | Blocks path at point for duration, enemies reroute or wait | 4s | 90s | Research (Chapter 5) |
| 5 | **Adrenaline Surge** | Global Buff | None | All towers +30% fire rate | 8s | 120s | Research (Chapter 7) |
| 6 | **Emergency Power** | Utility | None | Refill battery to max + all towers gain +10% damage for 5s | Instant | 90s | Research (Chapter 9) |

### Ability Upgrade Paths (Research Tree)

Each ability has 3-4 upgradeable aspects. Player chooses which to upgrade first.

**Iso Alcohol Wash:**
| Upgrade | Levels | Effect | RP Cost |
|---------|--------|--------|---------|
| Damage+ | 3 | 1.5 → 2.5 → 4.0 → 6.0 DPS | 3 RP each |
| Range+ | 2 | 60 → 80 → 100px radius | 3 RP each |
| Duration+ | 2 | 10 → 13 → 16s | 4 RP each |
| Cooldown- | 2 | 30 → 25 → 20s | 4 RP each |

**Emergency Freeze:**
| Upgrade | Levels | Effect | RP Cost |
|---------|--------|--------|---------|
| Duration+ | 3 | 3 → 4 → 5 → 6s | 3 RP each |
| Range+ | 2 | 80 → 100 → 120px | 4 RP each |
| Cooldown- | 2 | 45 → 38 → 30s | 4 RP each |

**UV Flash:**
| Upgrade | Levels | Effect | RP Cost |
|---------|--------|--------|---------|
| Damage+ | 3 | 40 → 70 → 110 → 160 | 4 RP each |
| Range+ | 2 | 100 → 130 → 160px | 4 RP each |
| Sterilize Duration+ | 2 | 5 → 7 → 10s | 5 RP each |
| Cooldown- | 2 | 60 → 50 → 40s | 5 RP each |

**Quarantine Barrier:**
| Upgrade | Levels | Effect | RP Cost |
|---------|--------|--------|---------|
| Duration+ | 3 | 4 → 6 → 8 → 10s | 4 RP each |
| Width+ | 2 | 1 cell → 2 cells → 3 cells wide | 5 RP each |
| Cooldown- | 2 | 90 → 70 → 50s | 5 RP each |

**Adrenaline Surge:**
| Upgrade | Levels | Effect | RP Cost |
|---------|--------|--------|---------|
| Fire Rate+ | 2 | +30% → +45% → +60% | 5 RP each |
| Duration+ | 2 | 8 → 11 → 14s | 5 RP each |
| Cooldown- | 2 | 120 → 100 → 80s | 6 RP each |
| Damage Bonus | 1 | Adds +15% damage to the fire rate buff | 8 RP |

**Emergency Power:**
| Upgrade | Levels | Effect | RP Cost |
|---------|--------|--------|---------|
| Damage Bonus+ | 2 | +10% → +20% → +30% for 5s | 5 RP each |
| Bonus Duration+ | 2 | 5 → 8 → 12s | 5 RP each |
| Cooldown- | 2 | 90 → 70 → 50s | 6 RP each |
| Shield | 1 | Also restores 3 lives (can't exceed max) | 10 RP |

### Total Ability RP Cost
- Iso Alcohol: 3+3+3+3+3+4+4+4+4 = 31 RP (full upgrade)
- Emergency Freeze: 3+3+3+4+4+4+4 = 25 RP
- UV Flash: 4+4+4+4+4+5+5+5+5 = 40 RP
- Quarantine Barrier: 4+4+4+5+5+5+5 = 32 RP
- Adrenaline Surge: 5+5+5+5+6+6+8 = 40 RP
- Emergency Power: 5+5+5+5+6+6+10 = 42 RP
- **Total for all ability upgrades: ~210 RP**

Combined with towers (~300+ RP), globals (~40 RP), the total research tree could exceed 550 RP. With 300 RP available from 100 levels, players unlock ~55% of everything. This feels about right for meaningful specialization.

## Ability-Tower Interactions

This is your most creative design request. Here are the interaction pairs:

| Ability | Tower/Effect | Interaction | Visual | Asset Needed |
|---------|-------------|-------------|--------|-------------|
| **Iso Alcohol** + **Bunsen Burner** | Fire ignites alcohol zone | Explosion: 3x damage in zone for 2s, zone consumed | Fire burst, explosion particles | Explosion sprite, fire particle |
| **Iso Alcohol** + **Halogen Lamp** | Heat evaporates alcohol faster | Zone duration halved, but damage doubled while active | Steaming/boiling effect | Steam particle |
| **Emergency Freeze** + **Cryogenic Cooler** | Cold stacking | Enemies in overlap take 2x Cold damage for 3s | Deep blue ice crystals | Enhanced ice sprite |
| **UV Flash** + **Microscope Laser** | Light amplification | Laser damage +50% for 5s after UV Flash in its range | Bright white beam pulse | Amplified beam sprite |
| **Quarantine Barrier** + **Any tower** | Trapped enemies | Enemies stuck at barrier take +25% damage from all sources | Barrier glows when enemies press against it | Barrier stress sprite |
| **Adrenaline Surge** + **Autoclave** | Pressure overload | Autoclave burst radius doubles during surge | Larger explosion ring | Expanded burst sprite |

**Implementation note**: These interactions should be discoverable, not mandatory. Players who find them get a bonus, but abilities work fine standalone.

## Suggestions & Feedback

### 1. 3-Ability Loadout Is Good Design
Limiting to 3 equipped abilities with swapping at the research lab creates meaningful pre-level strategy. The player must ask "what do I need for this level?" before entering. This pairs well with the wave scout system — preview enemies, choose abilities, then fight.

### 2. Ability Upgrade RP Cost May Be Too High
210 RP for all ability upgrades is a LOT. A player who spends RP on abilities has less for towers. This is intentional (specialization), but consider:
- A "tower-focused" player ignores abilities and has more towers/paths
- An "ability-focused" player has fewer towers but stronger abilities
- Both should be viable strategies to beat any level

### 3. Tutorial Flow Detail
```
Level 1: Basic tutorial (place towers, start wave, upgrade, sell)
Level 1 Complete → Results screen → Research Lab
  → Tutorial: "You've earned RP! Let's unlock your first nanobot ability."
  → Player unlocks Iso Alcohol Wash (costs how much RP?)
  → Tutorial: "Great! Now let's put it to use."
  → Transition to Level 2
Level 2: Ability tutorial + advanced mechanics
  → "Tap this ability, then tap the path to deploy iso alcohol."
  → "Notice the weakness indicator? This enemy is weak to Chemical damage."
  → Also covers: battery, status effects
```

**Issue**: How much RP does the first ability cost? The player earns 1-3 RP from Level 1. If the ability costs 3+ RP, a 1-star player can't unlock it. **The first ability should cost 1 RP** (essentially free) since it's part of the tutorial progression.

### 4. Quarantine Barrier Path Blocking
When a barrier blocks a path, what happens to enemies?
- **Option A**: Enemies stop and pile up (like a wall). They resume when barrier expires.
- **Option B**: Enemies reroute to another path (if one exists). On single-path levels, they pile up.
- **Option C**: Enemies attack the barrier and can destroy it early.

Option A is simplest and most powerful. Option C adds counterplay. I recommend Option A with the caveat that bosses are immune to barrier stopping (they push through at half speed).

## New Questions

1. **First ability RP cost**: How much should Iso Alcohol cost to unlock? If it's part of the tutorial, 1 RP seems right. But you said it should cost RP to unlock — should it be a meaningful cost (3 RP) or a tutorial freebie (1 RP)?
A: Freebie.

2. **Ability loadout UI**: Where does the player swap abilities? A dedicated "Loadout" screen in the research lab? Or a quick-swap on the level select screen before entering a level?
A: Dedicated loadout screen.

3. **Ability UI placement**: Should ability buttons be on the side panel (right side, near tower panel) or at the bottom of the game area? Mobile screen space is tight.
A: Side panel on steam, main UI area on mobile (in line with speed adjustment, wave pauses, etc)

4. **Iso alcohol + fire interaction**: When the alcohol zone ignites, should it hurt the player's towers too? Fire explosion in a 60px radius could damage nearby towers. This adds risk/reward to the combo.
A: No. It should only damage enemies.

5. **Ability unlock gates**: You said abilities unlock at specific points (after Level 1, after Chapter 1, etc.). But what about abilities 3-6? Are they also story-gated, or purely RP-locked in the research tree (available whenever the player has enough RP)?
A: Some are RP locked and others are story gated. Split them in half.

6. **Ability cooldown visibility during loadout**: When swapping abilities at the research lab, should the player see a comparison of ability stats? E.g., "Iso Alcohol Lv3: 4.0 DPS, 80px range, 13s duration, 25s cooldown"?
A: Yes, they should see stat and effect comparisons. There should be unique mechanics listed as well.

7. **Can abilities be used during wave pause?**: When the wave is paused (tactical pause), can the player still use abilities? If yes, this gives free time to aim targeted abilities perfectly.
A: No, players cannot use abilities then.

8. **Ability audio**: Each ability needs a unique activation sound effect and ongoing effect sound. Should these be added to SOUNDS.md?
A: Yes. Add something to CLAUDE.md for similar requests about assets.

9. **Ability visual indicator on enemies**: When enemies are affected by an ability (frozen, sterilized by UV Flash, standing in alcohol), should they have a distinct visual indicator different from tower-applied status effects? Or is the same visual sufficient?
A: The visual effect should be independant of the ability. A frozen enemy should look different than a sterilized one, and some abilities do not need visual effects.

10. **Loadout persistence**: When a player replays a level, does it remember their last ability loadout? Or do they pick fresh each time?
A: loadouts are remembered.

## Round 3 Questions

1. **Which 3 abilities are story-gated?** You said half story-gated, half RP-locked. Suggested split:
   - Story-gated: Iso Alcohol Wash (after Level 1), Emergency Freeze (after Chapter 1), UV Flash (after Chapter 3)
   - RP-locked: Quarantine Barrier, Adrenaline Surge, Emergency Power
   Does this split work? Or would you prefer a different arrangement?
A: Yes that split is perfect.

2. **Quarantine Barrier behavior**: When the barrier blocks a path, what happens to enemies?
   - **Option A (Recommended)**: Enemies pile up at the barrier and wait. When it expires, they resume. Bosses push through at half speed. Creates a kill zone.
   - **Option B**: Enemies try to reroute to another path. If no alternate path, they pile up. More strategic on multi-path levels.
   - **Option C**: Enemies attack the barrier (it has HP). Strong enemies break through faster. Adds counterplay.
A: I like Option B, but we need to implement a way to make sure that enemies can still "pass through" and the barrier won't give a player a 3 star automatically since enemies now have no way to progress through the map. Let's also integrate the barrier to have HP that the enemies can attack.

3. **Ability unlock RP costs**: The first ability (Iso Alcohol) is a 1 RP freebie. What about the other 5? Current costs in the plan are implicit (research tree cost). Should story-gated abilities be free to unlock (just gated by progression) or still cost RP on top of the chapter requirement?
A: Story-gated are gated by progression but will have a lower RP cost than the other abilities.

4. **Ability interaction discovery**: You said interactions should be "discoverable, not mandatory." Should there be any in-game hints about ability-tower combos? E.g., a tooltip that says "Try using Iso Alcohol near a Bunsen Burner..." or should players find these entirely on their own?
A: There should be tooltips that appear once the interaction is possible. In your example, the tooltip would not appear until a player has that tower and ability unlocked.
