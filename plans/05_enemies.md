# 05 — Enemies — IMPLEMENTED

## Decided

| Item | Decision |
|------|----------|
| **Total enemies** | 41 (expand from 33: 8 new + Prion Sprinter) |
| **Physical/Bio gap** | New enemies must fill weakness gaps |
| **Boss enemies** | One per chapter finale, silly names, mid-wave warning, mixed into final wave |
| **Flavor text** | Yes, ≤30 words per enemy |
| **Visual variety** | More particles, glows, size differences, visual effects |
| **Wave generation** | Script-generated initially, then hand-tuned via file |
| **Enemy cap** | No cap on active enemies |
| **Boss sprites** | 48x48 (larger than 32x32 regulars) |
| **Cordyceps Sporeling** | 16x16, 20 HP, 70 speed, Bio weak, 3 spawn on death |
| **Prion Sprinter** | 60 HP, 95 speed, Physical+Light dual weakness, Ch8-10 |
| **Dual weakness additions** | Staphylococcus gains Physical, Candida gains Bio |
| **Enemy distribution** | Early enemies reappear in later chapters (higher quantity), not retired |

## Current 33 Enemies (Unchanged)

*(See previous version for full stat tables — all remain valid)*

## Weakness/Resistance Matrix — Current Problems

| Damage Type | Enemies Weak To It | Enemies Resist It |
|-------------|-------------------|-------------------|
| Heat | 6 | 1 (Rabies) |
| Chemical | 7 | 5 (MRSA, TB, H.pylori, C.diff, Aspergillus) |
| Cold | 3 | 2 (Candida, Plague) |
| Light | 3 | 1 (Influenza) |
| **Physical** | **0** | **0** |
| **Bio** | **0** | **1 (HIV)** |

Physical and Bio are useless as damage types for weakness exploitation. With 8 new towers including Physical and Bio options, enemies MUST have these weaknesses.

## 8 New Enemies (41 Total)

| # | Enemy | Tier | HP | Speed | Armor | Weak | Resist | Ability | Flavor Text |
|---|-------|------|---:|------:|------:|------|--------|---------|-------------|
| 34 | **Ringworm** | 2 | 85 | 50 | 3 | Physical | — | — | Fungal skin parasite that spreads through contact. Tough outer membrane. |
| 35 | **Amoeba** | 2 | 70 | 40 | 0 | Bio | — | Regeneration (3/s) | Shape-shifting single-celled predator. Engulfs and digests prey. |
| 36 | **Tapeworm** | 3 | 280 | 35 | 8 | Physical | Chemical | ChainLink | Segmented parasite up to 30 feet long. Each segment can survive alone. |
| 37 | **Toxoplasma** | 3 | 160 | 55 | 0 | Bio | Heat | PhaseShift (8s) | Mind-altering parasite found in cat litter. Infects 1/3 of humans. |
| 38 | **Botulinum** | 4 | 350 | 30 | 10 | Physical | Cold | ToxicDeath + SpeedBuff | Produces the deadliest toxin known. One gram could kill a million people. |
| 39 | **Cordyceps** | 4 | 240 | 50 | 0 | Bio | Physical | InfectTower + SpawnOnDeath | Zombie fungus that hijacks insect brains. Now it's targeting your nanobots. |
| 40 | **Naegleria** | 5 | 900 | 45 | 5 | Physical | Bio | DisableTower + Regeneration (15/s) | Brain-eating amoeba from warm freshwater. 97% fatality rate. |
| 41 | **Prion Sprinter** | 5 | 60 | 95 | 0 | Physical, Light | — | — | Misfolded protein fragment moving at terrifying speed. Blink and it's past your defenses. |

### Updated Weakness Matrix (With New Enemies)

| Damage Type | Enemies Weak To It | Change |
|-------------|-------------------|--------|
| Heat | 6 | — |
| Chemical | 7 | — |
| Cold | 3 | — |
| **Light** | **4** (existing 3 + Prion Sprinter) | **+1** |
| **Physical** | **5** (Ringworm, Tapeworm, Botulinum, Naegleria, Staphylococcus, Prion Sprinter) | **+5 (+dual)** |
| **Bio** | **4** (Amoeba, Toxoplasma, Cordyceps, Candida) | **+3 (+dual)** |

Now all damage types have at least 3 enemies weak to them.

## Boss Enemies (10 Total — One Per Chapter)

Each chapter's final level ends with a boss in the last wave, mixed with regular enemies. Boss announces with a mid-wave warning ("WARNING: [BOSS NAME] APPROACHING!").

| Chapter | Boss Name | HP | Speed | Abilities | Based On |
|---------|-----------|---:|------:|-----------|----------|
| 1 | **MEGA-RHINOVIRUS** | 500 | 30 | SpawnOnDeath (6 Rhinovirus) | Common cold turned monstrous |
| 2 | **ULTRA-SALMONELLA REX** | 1500 | 35 | ToxinTrail + Regeneration + EnrageAura | Food poisoning nightmare |
| 3 | **OMEGA TUBERCULOSIS** | 3000 | 15 | 30 Armor + PeriodicShield + ChemicalHeals | The unkillable lung disease |
| 4 | **PRION PRIME** | 2000 | 40 | Unkillable + PhaseShift + PowerScaling | Misfolded protein horror |
| 5 | **THE SUPERBUG SUPREME** | 5000 | 30 | RequireDebuff + ShieldAura + Regeneration | Antibiotic-resistant nightmare |
| 6 | **PANDEMIC OMEGA PRIME** | 8000 | 25 | PhaseShift + CreateNodes + SpawnOnDeath | The ultimate pandemic |
| 7 | **CORDYCEPS COLOSSUS** | 6000 | 35 | InfectTower + SpawnOnDeath + EnrageAura | Giant zombie fungus |
| 8 | **NAEGLERIA THE DEVOURER** | 10000 | 40 | DisableTower + Hemorrhage + Regeneration | Brain-eating behemoth |
| 9 | **BIOFILM LEVIATHAN** | 12000 | 20 | ShieldAura + CreateNodes + SpeedBuff | Living fortress of microbes |
| 10 | **PATIENT ZERO** | 20000 | 30 | ALL phase-cycling abilities | The source of everything |

**Note on boss names**: I toned down from "Super Wuhan Covid-19" since you're targeting E for Everyone. ESRB and App Store reviewers could flag COVID/Wuhan references as insensitive. The names above are silly and dramatic without referencing real pandemics by name.

### Boss Warning System
```
Wave 15 (final wave): Enemies start spawning normally
At 40% through the wave: Screen flashes, klaxon sounds
"⚠ WARNING: MEGA-RHINOVIRUS APPROACHING! ⚠"
Boss spawns on the path with a dramatic entrance
Regular enemies continue spawning alongside
```

## Enemy Visual Variety System

| Visual Feature | Which Enemies | Implementation |
|----------------|--------------|----------------|
| **Size scaling** | Bosses 2-3x normal size, tanks 1.5x | Scale factor in EnemyDef |
| **Glow effect** | Shielded enemies (PeriodicShield, ShieldAura) | Pulsing color overlay |
| **Particle trail** | ToxinTrail, Hemorrhage enemies | Particle emitter following path |
| **Color shift** | MutateAtHalf (changes color at 50% HP) | Lerp between two colors |
| **Pulsing** | Regeneration enemies | Subtle size oscillation |
| **Shadow variations** | Airborne enemies (no shadow), heavy enemies (larger shadow) | Shadow alpha/size per type |
| **Speed lines** | SpeedBuff aura enemies | Motion blur streaks |
| **Death effects** | ToxicDeath (explosion), SplitOnDeath (pop), SpawnOnDeath (burst) | Per-ability death animation |

## Spawned Enemy Update

With new enemies, potential new spawned types:
- Cordyceps → spawns "Cordyceps Sporelings" (tiny, fast, Bio-weak)
- Naegleria → no spawn (already has enough abilities)
- Bosses that SpawnOnDeath → spawn their base enemy type

**New spawned types needed**: At least 1-2 more (Cordyceps Sporeling brings total spawned to 4).

## Wave Generation Tool

Per your request, a script to programmatically generate wave compositions:

```
Tool: tools/wave_generator/generate_waves.py

Input:
  - Chapter number (1-10)
  - Level number within chapter (1-10)
  - Difficulty curve parameters

Output:
  - JSON file per level with wave definitions
  - Editable by hand after generation

Algorithm:
  1. Determine enemy pool (enemies available in this chapter)
  2. Scale wave count (5 for level 1, up to 30 for level 10)
  3. Ramp difficulty: early waves = few weak enemies, late waves = many strong
  4. Inject boss at final wave of chapter-final levels
  5. Ensure damage type variety (don't make 5 consecutive waves of Chemical-weak enemies)
  6. Add "rest waves" (easy waves after hard ones) for pacing
```

## Suggestions & Feedback

### 1. Enemy Tier Distribution Needs Update for 10 Chapters

Currently 5 tiers for 6 chapters. With 10 chapters and 40 enemies, you need a distribution:

| Tier | Enemies | Chapters Active |
|------|---------|-----------------|
| 1 | 8 (6 existing + Ringworm, Amoeba) | 1-3 |
| 2 | 8 (6 existing + some redistributed) | 2-5 |
| 3 | 8 | 3-7 |
| 4 | 8 | 5-9 |
| 5 | 8 | 7-10 |

This means earlier enemies reappear in later chapters (with more HP via scaling?), or you need more enemies per tier. **40 enemies across 10 chapters is actually thin** — only 4 new enemies per chapter if distributed evenly.

### 2. Flavor Text Content Rating
Some flavor text examples might push past E rating:
- "One gram could kill a million people" (Botulinum)
- "97% fatality rate" (Naegleria)
- "Brain-eating amoeba"

These are factual, but Apple/Google reviewers can be unpredictable. Consider softening: "One of nature's most potent toxins" instead of death counts.

### 3. Boss HP Scaling Seems Extreme
Patient Zero at 20,000 HP. Your highest-damage tower (Tunneling Probe) does 80 DPS. Even with sterilized (+30%) and catalyzed (+50%) that's 80 × 1.3 × 1.5 = 156 effective DPS. It would take ~128 seconds of continuous fire from a single max-tier tower to kill Patient Zero. Is that the right ballpark? The player will have many towers, but 20,000 HP might still be too high or too low depending on a typical endgame layout.

## New Questions

1. **Enemy count for 10 chapters**: 40 enemies across 10 chapters is actually quite sparse (4 per chapter). Do you want to scale up further (50-60 enemies)? Or should earlier enemies reappear in later chapters with stat scaling?
A: Earlier enemies should reappear, but stats should not be scaled. If anything, the quantity should be. A tower at level 1, chapter 1, should do the same damage to the enemies in level 1 and chapter 1, when they appear later in the game. We can scale up the quantity in later waves as well.

2. **Enemy stat scaling**: Should enemies get stronger in later chapters even if they're the same type? E.g., "Rhinovirus" in Chapter 1 has 30 HP, but "Rhinovirus" in Chapter 5 has 90 HP? Or is each enemy a fixed stat block that only appears in its intended chapters?
A: Each should be fixed. We will just add more enemies.

3. **Boss balance**: Should bosses be "hard but fair" (beatable on first try with good strategy) or "near-impossible on first attempt" (requiring specific research unlocks and tower compositions)?
A: They should require the correct towers and a good strategy.

4. **Boss loot**: Should bosses drop extra RP or gold? Or is the star reward from completing the level sufficient?
A: Since bosses appear on the final level and final wave of a chapter, they should offer a few more RP.

5. **Mid-wave boss warning timing**: You said mid-wave. Should the warning appear when the boss spawns, or 5-10 seconds before (giving the player time to prepare abilities)?
A: Right before, like 2-3 seconds before so we can transition music.

6. **Flavor text language**: Should flavor text be scientific/educational or humorous/irreverent? "Mind-altering parasite found in cat litter" is fun but informal. "Obligate intracellular protozoan parasite" is educational but dry.
A: Both sound good. We can change the language later, I enjoy the dry and humorous variety to keep it interesting.

7. **Enemy unlock/bestiary**: Should there be a "Bestiary" or "Lab Journal" screen where players can view all enemies they've encountered, with their stats and flavor text? This adds educational value and gives completionists something to chase.
A: Yes, they can see it in the menu or when they pause the game.

8. **New spawned enemies**: Cordyceps spawns sporelings — should I design the Cordyceps Sporeling stats? And should any other new enemies have spawn mechanics?
A: Yes, please develop that and suggest new mechanics.

9. **Dual-weakness enemies**: Currently enemies have at most 1 weakness. Should any new enemies have 2 weaknesses but higher HP to compensate (rewarding diverse tower placement)?
A: Yes.

10. **Enemy speed variety**: Speeds range from 20 (TB) to 80 (Dust Mite). Are there enough "fast" enemies in later tiers? Tier 4-5 enemies are mostly 25-45 speed. Should a few late-game enemies be terrifyingly fast (90+ speed)?
A: Yes, late game should be very fast. But lower HP to help compensate, and they should appear in later waves.

## Round 3 Questions

1. **Cordyceps Sporeling stats**: Proposed: 16x16 sprite (since it's a spawned minion), 20 HP, 70 speed, Bio weakness, no abilities. Spawns 3 on Cordyceps death. Does this feel balanced?
A: Yes. Will need to playtest to confirm balance.

2. **Dual-weakness enemies**: Should existing enemies gain dual weaknesses, or only new ones? If existing, which ones? Suggestion: give Staphylococcus (currently only Chemical-weak) a secondary Physical weakness, and give Candida (currently only Heat-weak) a secondary Bio weakness.
A: Go with suggested.

3. **Fast late-game enemy**: Proposed "Prion Sprinter" — 60 HP, 95 speed, Physical+Light dual weakness, 0 armor, no abilities. Appears in Ch8-10 as a rush threat. Thoughts?
A: I like that idea.

4. **Chapter-by-chapter enemy availability**: With 40 enemies across 10 chapters and fixed stats (no scaling), how should enemies be distributed? Should early-chapter enemies keep appearing in later chapters (just in higher quantities), or should each chapter introduce AND retire enemies?
A: Early chapter enemies can appear in slightly higher quantities to supplement new enemies. We shouldn't retire them, but early chapter enemies should also not always appear in every chapter or in every level in a chapter.

5. **Boss sprite size confirmation**: You said 32x32 for bosses. Given that regular enemies are also 32x32 now, bosses won't look bigger. Should bosses be 48x48 or 64x64 instead to look imposing? Or should they use a scale factor (e.g., 1.5x-2x)?
A: Let's do 48x48, if our path is only 40px. This will make them seem imposing just based on the path and map size.
