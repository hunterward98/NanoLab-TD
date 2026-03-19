# 02 — Revenue Model — IMPLEMENTED

## Decided

| Item | Decision |
|------|----------|
| **Steam** | Premium, $4.99-$6.99, all content included |
| **Mobile (Android first)** | Freemium: Chapter 1 free, premium unlock for rest |
| **iOS** | Same as Android, deferred until Mac Mini acquired |
| **RP purchases** | Abandoned |
| **Ad-to-unlock** | Abandoned |
| **Ads** | Mobile free tier only (removed on premium unlock) |
| **Free content** | Chapter 1 (considering 15 levels instead of 10) |
| **Regional pricing** | Yes, platform-recommended |
| **Analytics** | Yes, for user insights and future game optimization |
| **Launch order** | Android + Steam first → iOS later |

## Simplified Revenue Model

```
Steam:     $4.99-$6.99 → Full game, no ads, no IAP
Android:   Free → Chapter 1 (10-15 levels) + ads
           $3.99-$4.99 IAP → Full game, no ads
iOS:       Same as Android (deferred)
```

## Detailed Implementation

### Steam
- Premium purchase on Steam store
- Free demo via Steam's demo system (Chapter 1 only)
- Level editor / Steam Workshop to justify price (per your answer)
- Achievements, cloud saves
- No DRM beyond Steam itself

### Android (Free Tier)
- Chapter 1 fully playable
- Interstitial ads after level completion (not mid-game)
- No rewarded video ads (since RP purchases are abandoned, there's nothing to reward)
- Banner ad on level select screen
- Chapters 2-10 locked with "Unlock Full Game" button

### Android (Premium Tier)
- One-time $3.99-$4.99 IAP
- All chapters unlocked
- All ads removed permanently
- "Restore Purchases" button for reinstalls

### Analytics Integration
**Recommended: Firebase Analytics (free, works on both Android and desktop)**
- Player retention (day 1, 7, 30)
- Level completion rates (identify difficulty spikes)
- Chapter conversion funnel (how many free players buy)
- Average session length
- Tower usage statistics (which towers are popular)
- Research path choices (what do players unlock first)

### Technical Requirements
```
New files:
  scripts/autoloads/store_manager.gd    — IAP + unlock state
  scripts/autoloads/analytics.gd        — Event tracking wrapper
  scripts/autoloads/ad_manager.gd       — Ad SDK wrapper (mobile only)

Modified files:
  scripts/data/save_data.gd             — Add is_premium: bool
  scenes/level_select/level_select.gd   — Gate chapters behind premium
  scripts/ui/hud.gd                     — Ad banner placement
```

## Suggestions & Feedback

### 1. The "15 Free Levels" Problem
You said Chapter 1 is free and you're "considering expansion to 15 levels." But if chapters are 10 levels each, 15 levels means:
- **Option A**: Make Chapter 1 have 15 levels (breaks the uniform 10-per-chapter structure)
- **Option B**: Give Chapter 1 (10) + first 5 of Chapter 2 (breaks mid-chapter, awkward paywall placement)
- **Option C**: Keep 10 free, add 5 bonus "challenge" levels that don't belong to any chapter

**My recommendation**: Keep Chapter 1 at 10 levels. 10 well-designed levels is more than enough to hook a player. Bloons TD 6 gives you approximately 5 free maps. Kingdom Rush gives you 3-4 levels. 10 is already very generous. Going to 15 risks giving away too much content — players who enjoy 15 levels may feel they've "had enough" without paying.

### 2. No Secondary Monetization = Revenue Ceiling
With RP purchases and cosmetics both abandoned, revenue per player is capped at $3.99-$6.99. This is fine for a first game, but consider:
- The level editor + Steam Workshop could drive sustained sales (people buy the game to play community levels)
- A future "Chapter Pack" DLC ($1.99-$2.99 for Chapters 11-12) could extend revenue without P2W

### 3. Ad Placement Strategy
Since there are no rewarded ads and no ad-to-unlock:
- **Interstitials**: Show after every 2nd-3rd level completion (not after every level — that's annoying)
- **Banner**: Small banner on level select screen only
- **Never during gameplay** — this would destroy the experience
- **Frequency cap**: Max 1 interstitial per 5 minutes to avoid player frustration

### 4. Conversion Optimization
The paywall placement matters enormously:
- Chapter 1 ends → player sees Chapter 2 locked → "Unlock Full Game $3.99"
- At this point, the player has invested time and earned RP they can't spend
- The research tree should be visible but show locked towers beyond Chapter 1's set
- **Key insight**: Your 3-star requirement to progress chapters means players will replay Chapter 1 levels multiple times before hitting the paywall. This gives more ad impressions from free players.

## New Questions

1. **Mobile premium price**: $3.99 or $4.99? Bloons TD 6 is $6.99 and Kingdom Rush Vengeance is $4.99. For a new indie game, $3.99 has lower friction. What feels right?
A: Let's do $2.99 actually. If we do well, we can release a second game for more later on.

2. **Steam demo**: Should the Steam demo be a separate download (standard Steam demo system), or should the full game simply have Chapter 1 unlocked and gate the rest behind a "buy the full game" prompt within the app?
A: Whatever will prevent more steam fees.

3. **Analytics consent**: GDPR (Europe) and similar laws require consent for analytics. Do you want a consent popup on first launch, or will you handle this via the privacy policy + app store disclosures?
A: Whatever will reduce friction for the user.

4. **Free chapter progression**: Should free-tier players be able to access the Research Lab? If yes, they can spend RP on tower unlocks they can't use (since they only have Chapter 1). This could frustrate or motivate. If no, RP accumulates as a "preview" of what they'll get when they pay.
A: They should have access. We should lock tower unlocks behind chapter completion and RP, meaning a player must complete chapter 1 and buy the rest of the game, before they can unlock the tower.

5. **Sale strategy**: You mentioned "we can always include it in a sale at a later date." Do you want launch-week pricing (e.g., 20% off for the first week) to drive initial reviews and visibility?
A: No, I just want to include it in a steam seasonal sale at a later date.

6. **Refund policy**: Steam has a 2-hour refund window. If Chapter 1 is ~2-3 hours, players could technically play the whole free portion and refund. Does this concern you, or is the premium content (Chapters 2-10) enough to justify keeping it?
A: No, this is fine.

7. **Analytics events**: What specific player behaviors do you want to track? Beyond the defaults I listed, do you care about things like: which abilities players use most, average tower count per level, most-failed levels?
A: Stats that help us refine level design are great. Let's get as much information as possible to inform all decisions about everything for this game.
