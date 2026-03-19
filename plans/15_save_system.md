# 15 — Save System Architecture — IMPLEMENTED

## Why This Plan Exists
The save system is referenced across multiple plans but never designed holistically. It must support: tower unlocks, ability loadouts, ability upgrades, boss defeats, bestiary progress, achievement tracking, localization preference, analytics consent, premium unlock state, and chapter/level progress.

## Current Implementation
- Single JSON file: `user://labdefense.json` (will rename to `user://nanolab.json`)
- Settings: `user://labdefense_settings.json` (will rename to `user://nanolab_settings.json`)
- Managed by `SaveManager` autoload
- Stores: stars per level, RP balance, tower unlocks, upgrade tiers

## Proposed Architecture

### Option A: Multiple JSON Files (Recommended)
```
user://nanolab/
  progress.json     — Stars, chapter unlocks, RP balance
  research.json     — Tower unlocks, upgrades, path specs, global bonuses
  abilities.json    — Ability unlocks, upgrades, loadout
  bestiary.json     — Enemies seen, bosses defeated
  achievements.json — Achievement progress
  settings.json     — Volume, language, camera, text scale, analytics consent
  premium.json      — Purchase state, restore token
```
Benefits: Modular, each system owns its file. Partial corruption doesn't lose everything. Easy to add new systems.

### Option B: Single JSON File
One `nanolab_save.json` with nested sections. Simpler I/O, but any corruption loses everything.

### Option C: SQLite
Overkill for this scope. Better for leaderboards or complex queries.

## Migration Strategy
Old saves (`labdefense.json`) need migration:
1. On first launch, check for `labdefense.json`
2. If found, read and migrate data to new format
3. Delete old file after successful migration
4. Store a version number in each save file for future migrations

## Questions

1. **Save file structure**: Multiple JSON files (Option A), single JSON file (Option B), or SQLite (Option C)?
A: Option A

2. **Cloud saves**: Steam Cloud saves are straightforward (just sync the save directory). For mobile, should we use Google Play Games saved games? This requires the Play Games plugin.
A: Yes.

3. **Save corruption protection**: Should we keep a backup of the last successful save? E.g., write to `progress.json.bak` before overwriting `progress.json`.
A: Yes.

4. **Auto-save frequency**: Save after every level completion? After every research purchase? Or only on explicit "save and quit"?
A: Save after every level completion and research purchase.

5. **Save data encryption**: Should save data be encrypted to prevent cheating (editing JSON to give unlimited RP)? Or is plain JSON fine for a single-player game?
A: No. Plain JSON is fine.
