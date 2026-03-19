# 01 — Project Overview

## Decided

| Item | Decision |
|------|----------|
| **Name** | NanoLab TD |
| **Concept** | Player is a scientist in a laboratory, researching and deploying nanobots to fight pathogens |
| **Towers** | Nanobots (not realistic, but thematically framed as nanobot deployments) |
| **Target audience** | Casual TD players; late game favors hardcore TD fans. Progressive complexity. |
| **Age rating** | E for Everyone (if possible) |
| **Platforms** | Android + Steam first → iOS after securing Mac Mini |
| **Controls** | Touch (mobile) + Mouse/KB (desktop). No controller support. |
| **Localization** | English + Spanish |
| **Accessibility** | Text scaling + speed options mandatory |
| **Release** | Simultaneous Android + Steam |

## Narrative Framing

The player is a researcher at a nanobot laboratory. Each tower they "place" is a nanobot they've developed to combat specific types of pathogens. The research tree represents R&D breakthroughs. Chapters represent different laboratory facilities, each dealing with escalating biological threats.

This framing works well because:
- Lab equipment names (Autoclave, Centrifuge, Bunsen Burner) can be recontextualized as nanobot codenames or nanobot-deployed tools
- The research tree already fits the "R&D lab" narrative
- Chapter themes (Clean Lab → Core Facility) represent escalating lab security levels

## Suggestions & Feedback

### 1. E for Everyone May Conflict with Content
The ESRB E rating allows "mild fantasy violence" and educational content. Real disease names (HIV, Ebola, Anthrax) are factual/educational and should be fine. However:
- **"Super Wuhan Covid-19"** as a boss name (mentioned in your enemies answer) could be seen as politically charged or making light of a pandemic. ESRB might not flag it, but App Store reviewers (especially Apple) might. Consider a parody name like "MEGA-CORONA X" or "Ultra-SARS Prime" that's clearly fictional.
- **Necrotizing Fasciitis** is graphic terminology. Consider the display name "Flesh Eater" or similar.
- The E rating allows references to real diseases in educational contexts. Framing the game as "learn about pathogens while defending your lab" strengthens this.

### 2. Simultaneous Release Has Risks
Shipping Android + Steam at the same time means:
- Two monetization systems to build (Google Play Billing + no monetization for Steam premium)
- Two sets of platform-specific bugs
- Two store listing processes running in parallel
- **Suggestion**: Build the core game first, add monetization/ads as a final layer. The game itself should work identically on both platforms.

### 3. Spanish Localization Requires Early Architecture
All player-facing text needs to be externalized into translation files from day one. Currently, text is hardcoded in GDScript (tutorial messages, tower names, enemy names, UI labels). This means:
- Every string needs to go through Godot's `tr()` translation system
- A `.csv` or `.po` translation file needs to be created
- All 20 tower names, 40 enemy names, 61 research node names, tutorial text, UI labels, enemy flavor text, ability names/descriptions — all need translation keys
- **This should be done before adding more content**, not after

### 4. "NanoLab TD" Name Check
Before committing to this name:
- Search Steam, App Store, and Google Play for existing games named "NanoLab" or "Nano Lab"
- Check trademark databases (USPTO TESS)
- Secure the domain name if you plan a website
- Consider: "NanoLab: Tower Defense" or "NanoLab Defense" for better discoverability

### 5. Elevator Pitch Still Missing
Every game needs a one-sentence pitch for store listings, marketing, and focus. Proposed:

> *"Deploy nanobots to defend your laboratory against 40 types of real-world pathogens across 100 levels of strategic tower defense."*

## New Questions

1. **Nanobot framing depth**: Should the game explicitly call towers "nanobots" in the UI and tutorial? Or is it subtle — towers still show their equipment names (Halogen Lamp, Centrifuge) and the nanobot concept is just narrative flavor? This affects all naming, descriptions, and tutorial text.
A: I think subtle, and mostly used as a narrative. Real "nanobots" would be cool, but we can keep going.

2. **Codebase renaming**: The codebase currently references "Laboratory Defense TD" in file names (`labdefense.json`, `labdefense_settings.json`). Should we rename these to "nanolab" now, or keep internal names as-is?
A: Let's rename to keep our code clean and focus on our development philosophy.

3. **App Store listing**: For the E rating, do you want a brief "educational" framing? E.g., "Learn about real pathogens while defending your lab!" This could help with App Store approval and differentiate from competitors.
A: I think this could be helpful, but I don't want to overstate it.

4. **Steam page features**: Do you want to list features like Steam Achievements, Trading Cards, or Cloud Saves? These affect development scope.
A: Yes. We should do achievements for apple and google as well.

5. **Privacy policy**: Both App Stores require a privacy policy, especially with analytics. Do you have one, or should we plan for this?
A: Let's plan for this, help me come up with a draft.

6. **Mac Mini timeline**: How does the iOS release timeline look? If Android + Steam launch in month X, when do you expect to have the Mac Mini and ship iOS? This affects whether we need to build iOS-specific code (StoreKit, SKAdNetwork) now or defer it.
A: I would like to build it now, if possible. I am close to having a mac.

7. **Progressive complexity**: You said the game should "progressively get more complex and continue building on itself." Can you give an example of what this looks like to you? Is it purely mechanical (more tower types, more enemy abilities) or also strategic (more paths, bigger maps, resource pressure)?
A: It is both mechanical and strategic.

8. **Text scaling specifics**: What range of text scaling? 1x-2x? Should this also scale UI elements (buttons, panels) or just text?
A: Let's do 2x and allow ourselves to change it later.
