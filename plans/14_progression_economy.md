# 14 — Progression & RP Economy

## Decided

| Item | Decision |
|------|----------|
| **RP surplus** | ~10% (moderate) |
| **Refunds** | No refunds |
| **New Game+** | No — separate save slots instead |
| **Achievement visibility** | All visible from start |
| **Achievement sync** | Independent per platform |
| **Boss RP display** | Awarded at level completion (victory screen) |
| **Achievement RP** | Instant on earn |
| **Ch2-3 bonus** | Occasionally give extra RP to build foundation faster |
| **Ch10 motivation** | Challenge + finishing final unlocks (100% only achievable with near-perfect play through Ch10) |

## Why This Plan Exists
You decided that 100% of the research tree should be unlockable by a completionist player. This requires careful math — the RP sources must exactly match (or slightly exceed) the total RP costs.

## RP Sources (Income)

### Level Stars (Primary Source)
- 100 levels × 3 stars max = **300 RP**
- Requires 90% of chapter stars to progress (27/30 per chapter)

### Boss Kills (New Source)
- 10 chapter bosses
- Suggested: **5 RP per boss** = **50 RP**
- First kill only (no farming)

### Chapter Completion Bonuses (New Source)
- 10 chapters
- Suggested: **10 RP per chapter completion** = **100 RP**
- Awarded when player earns 90% stars and completes the final level

### Achievement RP (New Source)
Design achievements that grant RP:

| Achievement | RP | Condition |
|------------|---:|-----------|
| First Blood | 2 | Complete first level |
| Tower Scholar | 5 | Place every tower type at least once |
| Ability Master | 5 | Use every ability at least once |
| Perfect Chapter (×10) | 3 each | 3-star all levels in a chapter (30 total) |
| Speed Demon | 5 | Complete any level on 3x speed |
| No Abilities | 5 | Complete a Chapter 5+ level with no abilities |
| Tower Minimalist | 5 | Complete a level using ≤ 5 towers |
| All Bosses Slain | 10 | Defeat all 10 chapter bosses |
| Pathogen Expert | 5 | View all 40 enemies in the Bestiary |
| Full Research | 10 | Unlock every research node |
| **Subtotal** | **~82 RP** | |

### Total RP Available
| Source | RP |
|--------|---:|
| Level stars | 300 |
| Boss kills | 50 |
| Chapter completions | 100 |
| Achievements | ~82 |
| **TOTAL** | **~532 RP** |

## RP Costs (Expenses)

### Research Tree Costs

| Category | Nodes | RP Each | Total |
|----------|------:|--------:|------:|
| Tower Unlocks (5-8) | 4 | 3 | 12 |
| Tower Unlocks (9-12) | 4 | 5 | 20 |
| Tower Unlocks (13-20) | 8 | 8 | 64 |
| Tier 2 Upgrades (all 20) | 20 | 3 | 60 |
| Path Specs (towers 1-4) | ~10 | 5 | 50 |
| Path Specs (towers 5-8) | ~10 | 5 | 50 |
| Path Specs (towers 9-12) | ~8 | 7 | 56 |
| Path Specs (towers 13-20) | ~16 | 12 | 192 |
| Ability Unlocks | 6 | 1-8 | ~24 |
| Ability Upgrades | ~50 | 3-10 | ~210 |
| Global: Battery ×5 | 5 | 2 | 10 |
| Global: Gold ×5 | 5 | 2 | 10 |
| Global: Range ×3 | 3 | 3 | 9 |
| Global: Reward ×3 | 3 | 3 | 9 |
| **TOTAL** | **~142** | | **~776 RP** |

## The Problem: 532 Available vs 776 Needed

Even with all bonus sources, players can only unlock **68%** of the tree. To hit 100%, we need one of:

### Option A: Reduce Costs
- Path specs for towers 13-20: reduce from 12 to 8 RP each (saves 64 RP)
- Ability upgrades: reduce average from ~4.2 to ~3 RP each (saves ~60 RP)
- Tower unlocks 13-20: reduce from 8 to 6 RP each (saves 16 RP)
- **New total cost: ~636 RP** — still over by 104

### Option B: Add More RP Sources
- Increase boss RP: 5 → 10 per boss (extra 50 RP)
- Increase chapter bonus: 10 → 20 per chapter (extra 100 RP)
- Add more achievements (extra 50-100 RP)
- **New total available: ~682-732 RP** — getting closer

### Option C: Hybrid (RECOMMENDED)
Reduce some costs AND add RP sources:
- Path specs for towers 13-20: 12 → 8 RP
- Tower unlocks 13-20: 8 → 6 RP
- Ability upgrades: slight reduction
- Boss RP: 5 → 8 per boss
- Chapter bonus: 10 → 15 per chapter
- Result: ~530 RP cost, ~560 RP available = **100% unlockable with ~30 RP surplus**

The surplus ensures players don't need to 100% everything to unlock everything — they can miss a few stars or achievements and still complete the tree.

## Progression Flow

```
Level 1 → Tutorial (towers 1-4, basic mechanics)
  → Research Lab (unlock first ability: 1 RP)
Level 2 → Ability tutorial + advanced mechanics
  → Research Lab (unlock tower 5 or 6: 3 RP)
Levels 3-10 → Chapter 1 gameplay
  → Boss fight on Level 10
  → Chapter 1 complete: +15 RP bonus
  → Unlock second ability

Chapter 2 begins:
  → 2 new towers available for research
  → New enemies introduced
  → Hazards start appearing (0-2 per level)
  → Player chooses: upgrade existing towers or unlock new ones?

...continues through 10 chapters...

Chapter 10, Level 100:
  → Final boss: PATIENT ZERO
  → Player should have enough RP to unlock everything
  → "Full Research" achievement: +10 RP (victory lap)
```

## Chapter Gate Math

90% of stars required: 27 out of 30 possible stars per chapter.
- Player can have up to 3 levels at 2 stars (or 1 level at 1 star + 1 at 2 stars)
- This means they can struggle with 1-3 levels per chapter and still progress
- Much more forgiving than 100% 3-star requirement

## Suggestions & Feedback

### 1. RP Surplus is Important
Don't make it exactly 100%. A 5-10% surplus means players who miss an achievement or two don't feel locked out. Target: cost = 95% of available RP.

### 2. Research Tree Order Matters for Fun
If a player unlocks all towers first, they have a boring late game (nothing new to unlock). If they unlock abilities first, they have weak towers.

**Suggested "golden path"**: Guide players toward a balanced unlock order:
- Chapter 1-2: 2 new towers + first ability
- Chapter 3-4: 2 new towers + tier 2 upgrades + ability upgrade
- Chapter 5-6: 2 new towers + path specializations + second ability
- Chapter 7-8: 2 new towers + more paths + ability upgrades
- Chapter 9-10: Final towers + global upgrades + polish

### 3. "All Bosses Slain" Achievement Creates a Goal
Players love checklists. The boss achievement + bestiary completion give completionists clear targets beyond just star-chasing.

## Questions

1. **RP surplus target**: Should the surplus be tight (5% extra RP) forcing near-complete play, or generous (15-20% extra) allowing casual completionists to skip some content?
A: Tight, but like 10%.

2. **Achievement visibility**: Should achievements be visible from the start (showing locked achievements as motivation), or hidden until earned (surprise and delight)?
A: Visible

3. **Achievement platforms**: Steam has its own achievement system, Apple has Game Center, Google has Play Games. Should achievements sync across platforms, or are they independent?
A: They should sync, or at least have identical achievements.

4. **RP refund**: If a player regrets a research choice, can they "refund" a research node for partial RP back (e.g., 50% refund)?
A: No.

5. **New Game+ or research reset**: After completing the game with 100% research, is there value in a "reset research" option that lets players re-specialize differently? This adds replayability without new content.
A: No, I would rather have a "reset game data" or separate saves for players to replay with different strats.

6. **Chapter 10 "extra RP" for upgrades**: You said the appeal of late chapters is "extra RP to upgrade existing towers further." Does this mean Chapters 9-10 should give more RP per star (e.g., 2 RP per star instead of 1)?
A: I think Chapters 2-3 should occasionally give an extra RP to build their foundation faster.

7. **Boss RP display**: When a boss is killed, should the RP reward be shown dramatically ("+8 RP!" floating over the defeated boss)?
A: No, it will be in the victory message. The RP should be rewarded when level is completed.

## Round 3 Questions

1. **RP surplus target**: How tight should the surplus be?
   - Tight (5%): Players must complete nearly everything. Rewards dedicated play but risks frustrating completionists who miss a few stars.
   - Moderate (10-15%): Players can miss ~1 achievement category or skip 3-starring a handful of levels. Feels rewarding without being punishing.
   - Generous (20%+): Players can skip significant optional content. Less pressure but reduces motivation.
A: Moderate, let's do as close to 10% as we can. 

2. **Achievement visibility**: Should achievements be visible from the start (locked achievements shown as motivation, like Xbox/PlayStation) or hidden until earned (surprise and delight)?
A: Visible.

3. **Achievement platform sync**: Should achievements sync across platforms (Steam ↔ mobile)? Or are they independent per platform? Cross-platform sync requires a backend server.
A: They should be independent per platform.

4. **RP refund**: If a player regrets a research choice, can they refund a node for partial RP back (e.g., 50% refund)? This lets players respec without feeling permanently locked. Alternatively, should there be no refunds (commit to your choices)?
A: No refunds.

5. **New Game+ / research reset**: After 100% completion, is there value in a "reset research" option that lets players re-specialize differently? This adds replayability without new content.
A: No, they can just create a new game or separate game save.

6. **Boss RP display**: When a boss is killed, should the RP reward be shown dramatically ("+8 RP!" floating over the defeated boss with fanfare)?
A: No, save that for when the level is completed.

7. **Chapter 10 motivation**: If 100% of the tree is unlockable, what motivates players in Chapter 10? By then they may already have enough RP. Options:
   - Chapter 10 RP goes toward final achievements only
   - Chapter 10 introduces a "prestige" system (cosmetic upgrades?)
   - Chapter 10 is purely about the final boss challenge, not RP
A: It's about the challenge, and finishing the last part of the unlocks by playing through Chapter 10. Only 100% of the game is unlockable by Chapter 10 if a player is perfect up til that point.