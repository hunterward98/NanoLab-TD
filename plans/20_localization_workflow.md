# 20 — Localization Workflow

## Decided

| Item | Decision |
|------|----------|
| **Format** | PO/Gettext |
| **Spanish dialect** | Latin American Spanish |
| **Translation method** | AI-assisted (Claude) |
| **RTL support** | No |
| **CLAUDE.md update** | Yes, add now |

## Why This Plan Exists
Plan 10 decided localization should be implemented NOW, before adding more content. This plan defines the workflow, file structure, key naming conventions, and development process to ensure every new string is translatable from day one.

## Architecture

### Godot's Built-In System
Godot uses `tr("KEY")` to look up translated strings. Translation files can be CSV or PO format.

### PO/Gettext Format (Decided)
```
# PO format example (translations.pot as template, es.po for Spanish)
msgid "TOWER_HALOGEN_LAMP"
msgstr "Lámpara Halógena"

msgid "ENEMY_RHINOVIRUS"
msgstr "Rinovirus"

msgid "UI_START_WAVE"
msgstr "Iniciar Oleada"
```

### File Structure
```
assets/locale/
  translations.pot           — Template file (English strings)
  es.po                      — Latin American Spanish translations
  translations.en.translation — Godot auto-generates from PO
  translations.es.translation — Godot auto-generates from PO
```

### Key Naming Convention
```
Category prefixes:
  TOWER_        — Tower names (TOWER_HALOGEN_LAMP)
  TOWER_DESC_   — Tower descriptions (TOWER_DESC_HALOGEN_LAMP)
  TOWER_PATH_   — Path specialization names
  ENEMY_        — Enemy names (ENEMY_RHINOVIRUS)
  ENEMY_FLAVOR_ — Enemy flavor text
  ABILITY_      — Ability names
  ABILITY_DESC_ — Ability descriptions
  RESEARCH_     — Research node names
  RESEARCH_DESC_— Research node descriptions
  UI_           — UI labels (UI_START_WAVE, UI_GOLD, UI_LIVES)
  TUTORIAL_     — Tutorial messages
  CHAPTER_      — Chapter names (CHAPTER_1_NAME)
  CHAPTER_INTRO_— Chapter intro text
  BOSS_         — Boss names
  BOSS_WARNING_ — Boss warning messages
  ACH_          — Achievement names
  ACH_DESC_     — Achievement descriptions
  SETTINGS_     — Settings labels
  EVENT_        — Level event messages
  HAZARD_       — Hazard names and descriptions
```

### String Count Estimate
| Category | Count |
|----------|------:|
| Tower names (20 × 5 tiers) | 100 |
| Tower descriptions | 20 |
| Enemy names (40 + 10 bosses) | 50 |
| Enemy flavor text | 50 |
| Research node names | ~150 |
| Research descriptions | ~150 |
| Ability names + descriptions | 12 |
| Tutorial messages | ~30 |
| UI labels | ~60 |
| Chapter names + intros | 20 |
| Boss warnings | 10 |
| Achievement names + descriptions | ~60 |
| Settings labels | ~20 |
| Event/hazard messages | ~25 |
| **Total** | **~757 strings** |

## Development Workflow

### Adding New Content
When adding any player-facing text:
1. Add a key to `assets/locale/en.po` and `assets/locale/es.po`
2. Use `tr("KEY")` in GDScript instead of hardcoded string
3. Run `python3 tools/locale/validate_locale.py` to check for missing keys

### CLAUDE.md Instruction — DONE
Added to CLAUDE.md. References PO files in `assets/locale/`.

### Validation Tool — DONE
`tools/locale/validate_locale.py` — Checks:
1. All `tr("KEY")` calls in GDScript have matching PO entries
2. All PO keys have both EN and ES translations
3. Reports orphaned keys (in PO but not directly referenced in code)

Run: `python3 tools/locale/validate_locale.py`

## Spanish Translation Process

### Options
1. **Self-translate**: Cheapest, but quality depends on Spanish proficiency
2. **AI-assisted**: Use Claude/ChatGPT to translate, then human review
3. **Contractor**: Hire a translator (~$0.05-0.10/word, ~4,000 words ≈ $200-400)
4. **Community**: Post-launch, invite Spanish-speaking players to help

### Recommendation
Start with AI-assisted translation for development. Before release, hire a contractor to review and polish. Budget ~$300 for professional review of ~757 strings.

## Questions

1. **Translation format**: CSV (simpler, good for 2 languages) or PO/gettext (standard for many languages, better tooling)? CSV is fine for EN+ES but if you ever add more languages, PO scales better.
A: Let's do PO.

2. **Spanish dialect**: Castilian Spanish (Spain) or Latin American Spanish? This affects vocabulary and formality. Most mobile games target Latin American for larger market.
A: Latin American spanish.

3. **Translation review**: Should we budget for professional translation review before launch, or is AI-assisted sufficient?
A: AI assisted is fine.

4. **Locale-specific content**: Should any game content change per locale? E.g., should the tutorial reference different lab names, or is only text translated?
A: Text should be translated.

5. **RTL language support**: Any plans for Arabic/Hebrew in the future? If so, the UI needs to support right-to-left text layout from the start. If not, we can ignore this.
A: No.

6. **CLAUDE.md update timing**: Should I add the localization instruction to CLAUDE.md now?
A: Yes.
