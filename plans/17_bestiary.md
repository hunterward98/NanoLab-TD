# 17 — Bestiary / Lab Journal — IMPLEMENTED

## Why This Plan Exists
The user approved a bestiary accessible from the menu or pause screen. Players can view all enemies they've encountered, with stats, flavor text, and weakness/resistance info. This adds educational value and gives completionists a clear target.

## Design

### Access Points
- Main Menu → "Lab Journal" button
- In-game pause menu → "Lab Journal" button
- Same screen, same data, accessible from both

### Layout

#### Enemy List (Left Panel)
- Grid of enemy portraits (32×32 icons)
- Undiscovered enemies shown as dark silhouettes with "???"
- Discovered enemies show colored portrait
- Filter tabs: All | Chapter 1 | Chapter 2 | ... | Bosses
- Sort options: By chapter, by tier, alphabetical

#### Enemy Detail (Right Panel)
When an enemy is selected:
```
┌──────────────────────────────────┐
│ [32×32 sprite]  RHINOVIRUS       │
│ Tier 1 | Chapter 1-4             │
│                                  │
│ HP: 30  Speed: 55  Armor: 0     │
│ Weakness: Heat  Resistance: —    │
│                                  │
│ Abilities: None                  │
│                                  │
│ "The common cold. Annoying but   │
│  harmless. Your nanobots' first  │
│  real test."                     │
│                                  │
│ Times Defeated: 247              │
│ First Encountered: Chapter 1-3   │
└──────────────────────────────────┘
```

#### Boss Detail
Same layout but with additional info:
- Boss subtitle (e.g., "Chapter 1 Boss")
- Special abilities listed with descriptions
- "Defeated: Yes/No" badge
- Defeat count

### Unlock Tracking
- Enemy is "discovered" when first encountered in gameplay (spawns on map)
- Stats become visible after discovery
- Flavor text visible after discovery
- Undiscovered enemies show silhouette only

### Save Integration
Bestiary progress stored in `bestiary.json`:
```json
{
  "discovered": ["RHINOVIRUS", "E_COLI", ...],
  "defeat_counts": {"RHINOVIRUS": 247, "E_COLI": 130, ...},
  "first_encountered": {"RHINOVIRUS": "1-3", "E_COLI": "1-5", ...},
  "bosses_defeated": ["MEGA_RHINOVIRUS", ...]
}
```

### Achievement Integration
- "Pathogen Expert" achievement: View all 40 enemies in the Bestiary (requires encountering all 40)
- Grants 5 RP per Plan 14

## Questions

1. **Flavor text tone**: Should all 40 enemies + 10 bosses have flavor text now, or should we write it incrementally as enemies are finalized?
A: Yes, let's add flavor text.

2. **Enemy animations in bestiary**: Should the bestiary show the enemy's walk animation (looping), or just a static sprite?
A: Just static sprite.

3. **Kill stats**: Beyond "Times Defeated," should the bestiary track other stats like "Most killed by" (which tower type kills this enemy most)?
A: No.

4. **Boss replay**: After defeating a boss, should the bestiary offer a "Replay Boss Fight" option that lets the player re-fight just the boss wave?
A: No, they can just replay that level.

5. **Lab Journal name**: "Bestiary" is a fantasy RPG term. "Lab Journal" or "Pathogen Database" fits the science theme better. Which name do you prefer?
A: Pathogen database fits best.
