# 18 — Achievement System — IMPLEMENTED

## Why This Plan Exists
User confirmed achievements on all platforms: Steam Achievements, Apple Game Center, Google Play Games. Plan 14 already defines ~10 achievements that grant RP. This plan covers the full achievement list, platform implementation, and visibility design.

## Achievement List

### Progression Achievements
| Achievement | Description | RP | Hidden? |
|-------------|-------------|---:|---------|
| First Blood | Complete your first level | 2 | No |
| Chapter Clear ×10 | Complete each chapter (10 achievements) | 0 | No |
| All Stars Ch1-10 | 3-star all levels in a chapter (10 achievements) | 3 each | No |
| The End | Complete Level 100 | 0 | No |

### Research Achievements
| Achievement | Description | RP | Hidden? |
|-------------|-------------|---:|---------|
| Tower Scholar | Place every tower type at least once | 5 | No |
| Ability Master | Use every ability at least once | 5 | No |
| Full Research | Unlock every research node | 10 | No |

### Gameplay Achievements
| Achievement | Description | RP | Hidden? |
|-------------|-------------|---:|---------|
| Speed Demon | Complete any level on 3x speed | 5 | No |
| No Abilities | Complete a Chapter 5+ level with no abilities | 5 | No |
| Tower Minimalist | Complete a level using ≤ 5 towers | 5 | No |
| Untouchable | Complete a level without losing any lives | 5 | No |
| Combo Master | Trigger every ability-tower interaction | 5 | No |

### Collection Achievements
| Achievement | Description | RP | Hidden? |
|-------------|-------------|---:|---------|
| Pathogen Expert | Discover all 40 enemies in the Bestiary | 5 | No |
| All Bosses Slain | Defeat all 10 chapter bosses | 10 | No |

### Bonus Achievements
| Achievement | Description | RP | Hidden? |
|-------------|-------------|---:|---------|
| Overkill | Deal 10,000+ damage to a single enemy | 0 | No |
| Pyromaniac | Have 10+ fire-based towers on one level | 0 | No |
| Blackout | Run out of battery during a boss fight | 0 | No |

### Total: ~30 achievements, ~82 RP from achievements

### Incremental Achievements (Additional)
| Achievement | Description | RP | Hidden? |
|-------------|-------------|---:|---------|
| Exterminator I | Defeat 500 enemies | 0 | No |
| Exterminator II | Defeat 2,500 enemies | 0 | No |
| Exterminator III | Defeat 10,000 enemies | 0 | No |
| Star Collector I | Earn 50 stars | 0 | No |
| Star Collector II | Earn 150 stars | 0 | No |
| Star Collector III | Earn 250 stars | 0 | No |
| Gold Hoarder | Earn 50,000 total gold across all levels | 0 | No |
| Research Pioneer | Unlock 25 research nodes | 0 | No |
| Research Veteran | Unlock 75 research nodes | 0 | No |

## Platform Implementation

### Steam (Steamworks)
- `SteamUserStats.SetAchievement("ACH_FIRST_BLOOD")`
- Achievements defined in Steamworks partner dashboard
- Icons required: locked (gray) and unlocked (color) per achievement
- Steam overlay shows achievement popup

### Google Play Games
- `GodotGooglePlayGamesServices` plugin or custom GDExtension
- Achievements defined in Google Play Console
- Supports hidden achievements natively
- Incremental achievements supported (e.g., "Kill 1000 enemies" with progress bar)

### Apple Game Center
- Requires Mac + Xcode for setup
- GameKit framework integration
- Achievements defined in App Store Connect
- Supports hidden and progress-based achievements

### Cross-Platform
- Achievements are tracked locally in `achievements.json` regardless of platform
- Platform achievement APIs are called as a mirror (local is source of truth)
- No cross-platform sync (Steam and mobile are independent)

## Achievement UI

### In-Game Achievement Screen
- Accessible from Main Menu → "Achievements"
- Grid of achievement badges
- Locked: Gray icon + "???" description (if hidden) or full description (if visible)
- Unlocked: Color icon + description + date earned
- Progress bar for incremental achievements

### Achievement Popup
- When earned: Small popup slides in from top-right
- Shows icon + name + RP earned (if any)
- Duration: 3 seconds, then slides out
- Queue multiple popups if earned simultaneously

## Questions

1. **Achievement visibility**: Should hidden achievements show "???" or a hint? E.g., "???" is frustrating, but "Complete a level with a special restriction" gives a nudge without spoiling.
A: There should be no hidden achievements.

2. **Achievement icons**: Do we need unique icons for all ~30 achievements? Or can we reuse category icons (progression = star, research = flask, gameplay = trophy)?
A: Let's reuse where we can, but have unique icons for unique achievements.

3. **Incremental achievements**: Should there be progress-based achievements like "Defeat 1,000 enemies" or "Earn 100 stars"? These add grind but also long-term goals.
A: Yes, add what you think is best.

4. **Achievement notification during gameplay**: Should the popup appear during active gameplay (potentially distracting) or wait until wave completion / level end?
A: It should pop up during gameplay and save that they got the achievement.

5. **RP from achievements timing**: When the achievement grants RP, is it instant (added to balance immediately) or collected at the results screen?
A: Instant.