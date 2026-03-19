# 03 — Gameplay Loop

## Decided

| Item | Decision |
|------|----------|
| **Level select** | Tabbed grid (current implementation is fine) |
| **Speed controls** | Exist but need tutorial coverage |
| **Wave controls** | Need "start wave" and "pause wave" buttons |
| **Defeat flow** | Simple retry/exit prompt |
| **Tower placement timing** | Anytime (prep, during waves, between waves) |
| **Pause types** | Two distinct: wave pause (tactical) vs general pause (settings menu) |
| **Level progression** | Sequential, must complete in order |
| **Chapter progression** | ALL levels must be 3-starred to unlock next chapter |
| **Difficulty modes** | Single difficulty only |
| **Post-game** | Add more chapters/stages over time |
| **Daily challenges** | No |

## Updated Core Loop

```
1. Main Menu
2. Level Select (10 chapter tabs, 10 levels per chapter)
3. PREP PHASE:
   - View map, paths, blocked cells, environmental hazards
   - Scout upcoming waves (enemy types, counts, abilities)
   - Place towers with starting gold
   - Select/swap active abilities (max 3 equipped)
   - Hit "Start Wave" button
4. COMBAT PHASE:
   - Enemies spawn and follow paths
   - Towers auto-fire based on targeting mode
   - Player can: place/upgrade/sell towers, use abilities, change targeting
   - Speed toggle: 1x / 2x / 3x
   - "Pause Wave" freezes enemies but allows tower management
   - Environmental events may trigger (path changes, hazards)
   - Boss warning appears mid-wave on chapter finale levels
5. BETWEEN WAVES:
   - Brief pause, player adjusts defenses
   - Next wave preview updates
   - Auto-starts or manual "Start Wave" again
6. LEVEL END:
   - Victory: Stars awarded (≥80% lives = 3★, ≥50% = 2★, else 1★)
   - RP earned, results displayed
   - Defeat: Simple retry/exit
7. META PROGRESSION:
   - Research Lab: spend RP on towers, upgrades, paths, abilities, globals
   - Must 3★ all chapter levels to unlock next chapter
   - Return to level select
```

## Suggestions & Feedback

### 1. CRITICAL: 3-Star Requirement Is Extremely Punishing

This is the single biggest design risk in the game. Let me explain why:

**3 stars requires ≥80% lives remaining.** This means on a level where you start with 20 lives, you can lose at most 4. In a game with 30-wave levels, enemy abilities like Hemorrhage (damages towers), DisableTower, InfectTower, and ChainLink — losing fewer than 4 lives requires near-perfect play.

**Impact on your target audience (casual TD players):**
- Casual players will hit a wall. If they can't 3-star Level 7, they can never see Chapter 2.
- This converts a "casual-friendly" game into one of the hardest TD games on the market.
- Player frustration → negative reviews → lower conversion from free to paid.

**For comparison:**
- Bloons TD 6: Any completion unlocks the next map. Stars are bonus objectives.
- Kingdom Rush: 1 star (any completion) unlocks next level. 3 stars are for completionists.
- No major TD game gates progression behind perfect scores.

**My strong recommendation:** Require 1-star (any completion) to progress to the next level, and require a minimum star total per chapter to unlock the next chapter (e.g., "earn 20 stars in Chapter 1 to unlock Chapter 2" — which means 3-starring most but not all levels). This preserves the challenge without creating an absolute wall.

**If you insist on 3-star gating:** At minimum, add a "hint" system that tells struggling players which towers/abilities counter the enemies they're facing. Otherwise, you will lose casual players permanently.

### 2. Wave Pause vs General Pause — UI Clarity

Two pause types is good design, but needs clear UX:
- **Wave Pause** (⏸ button on HUD): Freezes enemy movement, towers stop firing, but player can place/upgrade/sell/use abilities. Timer still visible. Music stays at current intensity but softens.
- **General Pause** (☰ menu button or ESC): Opens settings overlay. Everything freezes. Volume sliders, quit to menu, restart level options.

**Risk**: If wave pause allows full tower management, it becomes "free time to think." Very long wave pauses could trivialize the game since the player has unlimited time to plan. Consider: wave pause has a timer (e.g., 10 seconds per pause, 3 pauses per wave) to add strategic cost.

### 3. 100 Levels Changes Everything

With 10 chapters × 10 levels = **100 levels**, the scope has doubled from the current 60. This means:
- 40 new levels to design (paths, blocked cells, waves, starting resources)
- 4 new chapter themes (visual palettes, blocked cell decorations, lab names)
- Wave scaling across 100 levels instead of 60
- New enemy tiers needed (current enemies only cover 5 tiers for 6 chapters)
- RP economy completely changes (100 levels × 3 stars = 300 RP available)

### 4. Post-Game Content Suggestion

You said "add more chapters/stages over time." More concrete options:
- **Endless Mode**: After completing all chapters, unlock an endless mode per chapter where waves keep coming with increasing difficulty. High score leaderboard.
- **Challenge Mode**: Specific constraints (e.g., "beat Level 15 using only Heat towers," "no abilities allowed"). Awards cosmetic badges.
- **New Game+**: Replay all chapters with enemies at 2x HP/speed. Different star thresholds.
- **DLC Chapters**: New chapters with new enemies, new lab themes. $1.99-$2.99 each.

### 5. Auto-Start vs Manual Waves

Between waves, does the next wave auto-start after a delay, or does the player always hit "Start Wave"? Most TD games let the player choose:
- **Manual**: Player hits "Start Wave" when ready. Safer for casual players.
- **Auto**: Waves start automatically after a countdown (with option to start early for bonus gold). Faster pacing for experienced players.
- **Hybrid**: Manual by default, "Auto-Start" toggle in settings.

## Session Pacing (Updated for 10 Chapters)

| Chapter | Levels | Expected Difficulty | New Mechanics |
|---------|--------|-------------------|---------------|
| 1: Orientation | 1-10 | Easy/Tutorial | Basic towers (1-4), abilities intro, targeting |
| 2: Escalation | 11-20 | Easy-Medium | Battery system, 2 new towers, enemy abilities |
| 3: Arms Race | 21-30 | Medium | Multi-path levels, upgrade paths, zone towers |
| 4: Critical Mass | 31-40 | Medium-Hard | Complex enemy abilities, tower synergies |
| 5: Containment Breach | 41-50 | Hard | Stacking abilities, resource pressure |
| 6: Pandemic Protocol | 51-60 | Hard | Boss enemies, environmental hazards |
| 7: ??? | 61-70 | Very Hard | New towers (13-16), dual exits |
| 8: ??? | 71-80 | Very Hard | Advanced ability combos, 3-path levels |
| 9: ??? | 81-90 | Extreme | All mechanics combined, tight resources |
| 10: ??? | 91-100 | Extreme | Final boss, ultimate challenge |

**Note**: Chapters 7-10 need names, themes, and lab inspirations. See `06_levels.md`.

## New Questions

1. **3-star gating reconsideration**: After reading my analysis above, do you still want 3-star gating for chapter progression? Would you consider a star-total threshold instead (e.g., 25/30 stars needed)?
A: Let's adjust it do 90% of stars offered in a chapter to move on to the next chapter. This way, players can move on in case they get stuck.

2. **Wave start mode**: Manual, auto-start with countdown, or hybrid (player chooses)?
A: Let's do hybrid so we can offer both and offer as much flexibility as possible for a playstyle.

3. **Wave pause limits**: Should wave pause be unlimited (pause as long as you want, as many times as you want)? Or limited (e.g., 10-second timer, 3 pauses per wave)?
A: Unlimited.

4. **Early wave bonus**: Should starting the next wave early (before the between-wave timer expires) grant bonus gold? This rewards aggressive play and is common in TD games.
A: Yes, let's make it award a bonus. Players can only start the next waves if they are halfway through the current one. Let's make sure that waves can "stack" in case enemies get held up. "Half way" just means half of enemies from a wave are defeated or gone (passed the exit)

5. **Level retry from wave**: If a player is losing on wave 8 of 15, can they restart from wave 1 of that level? Or only restart the entire level? (Some TD games offer "restart from wave X" for a gold penalty.)
A: Restart from wave 1.

6. **Speed control during wave pause**: When the wave is paused, should the speed setting be preserved (resume at 2x if it was 2x) or reset to 1x?
A: Speed should be preserved.

7. **Chapter unlock notification**: When a player 3-stars the final level of a chapter, what's the celebration? Simple "Chapter 2 Unlocked!" text, or a cutscene/animation? A sense of accomplishment matters here.
A: Let's give them a sense of accomplishment.

8. **Tutorial pacing**: You said Level 1 = basic tutorial, Level 2 = advanced mechanics (battery, status effects, damage types), and abilities are introduced after Level 1 via research. That's a lot of learning in the first 2 levels. Should advanced tutorials be spread across Levels 2-5 instead?
A: No, this should be sufficient. A TD game is very simple to begin with.

9. **Skip ahead within chapter**: If a player has 3-starred levels 1-7 but is stuck on Level 8, can they see (but not play) levels 9-10? Or are those completely hidden?
A: They cannot play the following levels. They need at least 1 star to move on to the next level.

10. **Session length expectation**: How long should a single level take to complete? Early levels: 3-5 minutes? Late levels with 30 waves: 15-20 minutes? This affects wave timing, enemy speed, and spawn rates.
A: A level should take 20 minutes at most at 1x speed. However, early levels will take at least 5 minutes.
