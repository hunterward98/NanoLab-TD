# 09 — Audio & Music — IMPLEMENTED

## Decided

| Item | Decision |
|------|----------|
| **Adaptive approach** | Simple loop-crossfade (upgradeable to stems later) |
| **DAW** | FL Studio |
| **SFX creation** | Self-created or sound library (not generated) |
| **SOUNDS.md** | Create it |
| **Menu music** | One shared track across all menus |
| **BPM** | 130-150 |
| **Beat sync** | Yes — wave start syncs to next downbeat |
| **Camera system** | NEEDED (new requirement) — enables positional audio |
| **Audio budget** | Can create all ~55+ assets |
| **Ambient sounds** | Yes, laboratory ambience under music |
| **Speed scaling** | No pitch/speed changes at 2x/3x. Events just happen sooner. |
| **Effects** | Reverb and environment-reflecting effects to help reuse tracks |

## Key Recommendations for Music

### BPM: 140 Recommended
At 130-150 BPM, I'd recommend **140 BPM** as the sweet spot:
- Divisible: 140/2 = 70 (half-time feels), 140/4 = 35 (quarter pulse)
- At 4/4 time, one bar = 1.714 seconds
- 8-bar loop = 13.7 seconds, 16-bar loop = 27.4 seconds
- Fast enough for combat intensity, not so fast it feels frantic during prep

### Key Recommendations
For your 10-chapter progression, I recommend **related minor keys** that allow smooth transitions:

| Chapter | Key | Scale | Vibe | Relationship |
|---------|-----|-------|------|-------------|
| Menu | A minor | Natural minor | Calm, mysterious | Home key |
| 1: Orientation | C minor | Natural minor | Clean, clinical | Relative to Eb major |
| 2: Escalation | D minor | Natural minor | Building tension | Step up from C |
| 3: Arms Race | E minor | Harmonic minor | Aggressive, sharp | Step up, harmonic adds edge |
| 4: Critical Mass | F# minor | Natural minor | Dark, tritone from C | Tritone = maximum tension |
| 5: Containment Breach | G minor | Dorian | Urgent but grooving | Dorian adds brightness to dark |
| 6: Pandemic Protocol | A minor | Harmonic minor | Return to home, darker | Harmonic minor raises tension |
| 7: Dark Research | Bb minor | Natural minor | Ominous, half-step from A | Half-step = dissonance |
| 8: Frozen Archive | C# minor | Natural minor | Cold, distant | Enharmonic Db, far from home |
| 9: Final Containment | E minor | Phrygian | Exotic, threatening | Phrygian b2 = tension |
| 10: Ground Zero | A minor | Harmonic minor | Full circle, epic finale | Return home with maximum drama |

**Why this works**: Starting and ending in A minor creates a "journey and return" arc. The keys generally move upward in tension, with the tritone at Chapter 4 as the midpoint crisis. Using different modes (natural, harmonic, Dorian, Phrygian) of minor adds variety without jarring key changes.

**For FL Studio**: Each chapter's 3 tracks (calm/medium/intense) should share the same key and BPM. Only the instrumentation and energy change between states.

### Beat-Sync Implementation

For wave start to sync to the music beat:

```gdscript
# In AudioManager:
var bpm: float = 140.0
var beat_length: float = 60.0 / bpm  # 0.4286 seconds at 140 BPM
var bar_length: float = beat_length * 4  # 1.714 seconds

func get_next_downbeat_delay() -> float:
    """Returns seconds until the next bar downbeat."""
    var playback_pos: float = bgm_player.get_playback_position()
    var current_bar_progress: float = fmod(playback_pos, bar_length)
    var delay: float = bar_length - current_bar_progress
    if delay < 0.05:  # If we're very close to a downbeat, wait for next one
        delay += bar_length
    return delay

func sync_wave_start(callback: Callable) -> void:
    """Delays wave start until the next downbeat, then calls callback."""
    var delay := get_next_downbeat_delay()
    get_tree().create_timer(delay).timeout.connect(callback)
```

**Player experience**: Player presses "Start Wave" → brief pause (up to ~1.7s) → music hits downbeat → wave begins. This feels intentional and musical, not laggy.

## Music State Machine (Updated for 10 Chapters)

```
States:
  MENU         → shared calm ambient loop
  PREP         → chapter-specific calm loop
  COMBAT_LOW   → chapter-specific medium intensity loop
  COMBAT_HIGH  → chapter-specific high intensity loop
  BOSS         → chapter-specific boss variant (more intense than COMBAT_HIGH)
  VICTORY      → victory stinger + return to MENU
  DEFEAT       → defeat stinger + silence

Transitions:
  MENU → PREP:           Beat-synced crossfade (wait for downbeat, 2s fade)
  PREP → COMBAT_LOW:     Beat-synced quick crossfade (0.5s) on wave start
  COMBAT_LOW → COMBAT_HIGH:  Crossfade (1s) when enemies > 50% through any path
  COMBAT_HIGH → BOSS:    Stinger + crossfade when boss spawns
  COMBAT_HIGH → COMBAT_LOW:  Crossfade (1s) when threat reduces
  COMBAT_LOW → PREP:     Beat-synced crossfade (1s) when wave cleared
  PREP → VICTORY:        Victory stinger
  Any → DEFEAT:          Defeat stinger + fade out
```

### Track Inventory (Updated)

| Category | Count | Notes |
|----------|------:|-------|
| Menu track | 1 | Shared across all menus |
| Chapter calm | 10 | One per chapter |
| Chapter medium | 10 | One per chapter |
| Chapter intense | 10 | One per chapter |
| Chapter boss | 10 | One per chapter (can be a variant of intense) |
| Victory stinger | 1 | Short (~3s) |
| Defeat stinger | 1 | Short (~3s) |
| **Total music tracks** | **43** | |

**If boss tracks are just filtered/effected variants of intense tracks**, total drops to **33**.

## Ambient Sound Layer

Laboratory ambience runs under the music at low volume. Changes per chapter theme.

### Ambient Sound Inventory

| Chapter | Ambient Elements | Suggested Sources |
|---------|-----------------|-------------------|
| 1: Clean Lab | HVAC hum, gentle beeping, fridge compressor | Record or freesound.org |
| 2: Culture Lab | Bubbling liquids, incubator hum, timer beeps | Foley recording |
| 3: Biohazard Wing | Airlock hiss, warning beeps, ventilation | Synthesize in FL Studio |
| 4: Containment Zone | Pressure differentials, deep hum, decontamination spray | Synthesize |
| 5: Outbreak Ward | Heart monitors, PA announcements (muffled), distant alarms | Recording + processing |
| 6: Core Facility | Server fans, electrical hum, cooling systems | Synthesize |
| 7: Underground Lab | Dripping water, echoes, distant machinery | Reverb + foley |
| 8: Frozen Archive | Wind, ice cracking, cryogenic hiss, condensation drips | Foley + synth |
| 9: Red Zone | Klaxons (distant), thick blast doors, Geiger counter clicks | Synthesize |
| 10: Nanobot Core | Electronic pulses, data transmission sounds, harmonic resonance | Synthesize |

### Implementation
```gdscript
# Ambient layer — separate AudioStreamPlayer on "Ambient" bus
# Volume: -18 to -24 dB (subtle, under music)
# Looping: seamless loop, crossfade on chapter change

var ambient_player: AudioStreamPlayer
# Bus chain: Ambient → Master (separate from BGM and SFX)
```

## Reverb & Environmental Effects

You said: "The only effects we should add are things like reverb; effects that will help reflect the game's current environment to help reuse sound and soundtracks."

### Per-Chapter Audio Bus Effects

| Chapter | Reverb Type | Effect | Rationale |
|---------|------------|--------|-----------|
| 1: Clean Lab | Small room, bright | Short reverb, slight high-shelf boost | Clinical, sterile sound |
| 2: Culture Lab | Medium room, warm | Medium reverb, gentle low-pass | Warmer, enclosed lab |
| 3: Biohazard Wing | Large room, metallic | Longer reverb, slight metallic resonance | Open industrial space |
| 4: Containment Zone | Tight room, dampened | Short reverb, heavy low-pass | Sealed, compressed space |
| 5: Outbreak Ward | Hospital corridor | Medium reverb, sterile echo | Long hallways |
| 6: Core Facility | Large hall, deep | Long reverb, sub bass resonance | Cavernous facility |
| 7: Underground Lab | Cave-like, wet | Long decay, dripping early reflections | Underground dampness |
| 8: Frozen Archive | Icy, bright reflections | Long reverb, high shimmer | Sound bouncing off ice |
| 9: Red Zone | Industrial, harsh | Short metallic reverb, distortion hints | Tension, industrial |
| 10: Nanobot Core | Digital/synthetic | Algorithmic reverb, chorus/phaser | Otherworldly, nano-scale |

### Godot Implementation
```gdscript
# Use AudioBusLayout with per-chapter effect presets
# Each chapter loads its effect chain:
#   BGM Bus → Reverb → EQ → Master
#   SFX Bus → Reverb (lighter) → Master
#   Ambient Bus → Master (no reverb — ambience IS the room sound)

func load_chapter_audio_effects(chapter: int) -> void:
    var bus_idx := AudioServer.get_bus_index("BGM")
    # Remove existing effects
    for i in range(AudioServer.get_bus_effect_count(bus_idx)):
        AudioServer.remove_bus_effect(bus_idx, 0)
    # Add chapter-specific reverb
    var reverb := AudioEffectReverb.new()
    reverb.room_size = chapter_reverb_settings[chapter].room_size
    reverb.damping = chapter_reverb_settings[chapter].damping
    reverb.wet = chapter_reverb_settings[chapter].wet
    AudioServer.add_bus_effect(bus_idx, reverb)
```

## Camera System (NEW REQUIREMENT)

You said: "Yes, we actually do need camera movement. Dive into this and create a separate camera plan."

### Why Camera Matters for Audio
- Positional audio requires knowing where the "listener" is
- Towers near the camera center should be louder than distant ones
- Boss entrance should have positional impact (rumble from direction of spawn)
- Environmental hazard sounds should be spatial

### Camera System Overview

**Current state**: No camera. The entire 1040×680 game area is visible at 1:1 scale in the 1040×680 viewport. No zooming or panning.

**Proposed camera system:**
```
- Default: zoomed out to show full map (current view)
- Player can zoom in (1.5x, 2x) for detail
- When zoomed in, pan by:
  - Mouse: move cursor to screen edges, or middle-mouse drag
  - Touch: pinch to zoom, drag to pan
- Double-tap/click to quick-zoom to a tower/area
- Camera snaps to boss on boss entrance (dramatic zoom)
- Camera auto-follows action when zoomed in (lerps toward enemy clusters)
- Minimap appears when zoomed in (top-right corner, shows full map small)
```

### Implementation Requirements
```
New files:
  scripts/game/game_camera.gd        — Camera2D controller

Modified files:
  scenes/game/game.tscn              — Add Camera2D node
  scripts/game/game.gd               — Camera input handling
  scripts/autoloads/audio_manager.gd  — Positional audio support
  scripts/entities/tower.gd          — AudioStreamPlayer2D for tower SFX
  scripts/entities/enemy.gd          — AudioStreamPlayer2D for enemy SFX

New audio bus:
  "Positional" bus for spatialized SFX (separate from UI SFX)
```

**I'll create a dedicated `plans/11_camera_system.md` for the full camera plan.**

## Sound Effects — Complete Specification

### Tower SFX (20 towers — existing 12 + 8 new)

| # | Tower | Sound | Duration | Type | Priority |
|---|-------|-------|----------|------|----------|
| 1 | Halogen Lamp | Warm electrical hum, slight buzz | Loop | Continuous | Medium |
| 2 | Disinfectant Sprayer | Pressurized spray, liquid hiss | 0.3s | Per-attack | High |
| 3 | Centrifuge | Spinning whoosh, mechanical thud | 0.5s | Per-pulse | High |
| 4 | Microscope Laser | High-pitched beam, electronic zap | 0.3s | Continuous | High |
| 5 | Autoclave | Steam burst, pressure valve release | 0.4s | Per-burst | High |
| 6 | Pipette Dropper | Liquid drop, glass plop | 0.2s | Per-drop | Medium |
| 7 | Magnetic Stirrer | Low magnetic hum, electromagnetic pulse | Loop | Continuous | Low |
| 8 | Bunsen Burner | Gas flame whoosh, sustained roar | Loop | Continuous | Medium |
| 9 | Cryogenic Cooler | Cryo hiss, ice crystallization crackle | Loop | Continuous | Medium |
| 10 | Antibody Injector | Dart thwip, pneumatic injection | 0.15s | Per-dart | High |
| 11 | pH Modulator | Chemical bubbling, acid fizz | 0.3s | Per-drop | Medium |
| 12 | Solar Cell Array | Soft electrical charge, capacitor whine | Loop | Continuous | Low |
| 13 | UV-C Sterilizer | UV lamp buzz, ozone crackle | Loop | Continuous | Medium |
| 14 | Phage Deployer | Biological squelch, wet beam sound | 0.3s | Continuous | Medium |
| 15 | Sonic Disruptor | Deep bass pulse, shockwave boom | 0.5s | Per-burst | High |
| 16 | Cryo Jet | Liquid nitrogen spray, pressurized gas | 0.2s | Per-dart | High |
| 17 | Photocatalytic Oxidizer | Bright electrical crackle, UV flash | Loop | Continuous | Medium |
| 18 | Enzyme Sprayer | Biological spray, wet hiss | 0.3s | Per-attack | Medium |
| 19 | Electroporation Array | Electric arc, Tesla coil zap | Loop | Continuous | High |
| 20 | Containment Drone | Mechanical hover, soft servo whir | Loop | Continuous | Low |

### Ability SFX (6 abilities)
| Ability | Activation Sound | Ongoing Sound | Duration |
|---------|-----------------|---------------|----------|
| Iso Alcohol Wash | Liquid splash, glass break | Bubbling/evaporating | 10s (ongoing) |
| Emergency Freeze | Ice crack, crystallization burst | Frozen shimmer | 3s (ongoing) |
| UV Flash | Camera flash pop, electric discharge | — | 0.3s |
| Quarantine Barrier | Force field activation, energy wall | Low hum | 4s (ongoing) |
| Adrenaline Surge | Power-up whoosh, heartbeat acceleration | Pulsing energy | 8s (ongoing) |
| Emergency Power | Electrical surge, generator spin-up | — | 0.5s |

### Ability-Tower Interaction SFX
| Interaction | Sound |
|-------------|-------|
| Iso Alcohol + Fire | Whooshing fireball explosion |
| Iso Alcohol + Heat | Steaming/boiling hiss |
| Freeze + Cryo | Deep ice shatter |
| UV Flash + Laser | Bright energy cascade |
| Barrier + enemies | Thudding impact against wall |
| Surge + Autoclave | Pressure overload release |

### UI SFX
| Event | Sound | Duration |
|-------|-------|----------|
| Tower placed | Mechanical click, placement thud | 0.2s |
| Tower sold | Cash register, coin jingle | 0.3s |
| Tower upgraded | Power-up ascending chime | 0.4s |
| Wave start | Alert klaxon, horn blast | 0.5s |
| Wave pause | Pause snap, time-stop effect | 0.2s |
| Enemy death | Small pop, biological squelch | 0.15s |
| Enemy breach | Warning buzz, alarm ping | 0.3s |
| Boss warning | Deep horn, rumble, klaxon | 1.5s |
| Level complete | Victory fanfare, ascending notes | 1.5s |
| Level failed | Defeat horn, descending notes | 1.0s |
| Button click | Soft UI click | 0.1s |
| Button hover | Subtle chime | 0.05s |
| Research unlock | Discovery chime, breakthrough sound | 0.5s |
| Star earned | Ascending chime, sparkle | 0.3s |
| Ability activated | Distinctive per-ability (see above) | Varies |
| Ability ready (cooldown complete) | Soft notification ping | 0.2s |
| Gold earned | Coin collect sound | 0.1s |
| Lives lost | Heart drop, warning tone | 0.3s |

### Format Requirements
| Param | Value |
|-------|-------|
| Music format | OGG Vorbis |
| SFX format | WAV (short) or OGG (looping) |
| Sample rate | 44.1kHz |
| Music channels | Stereo |
| SFX channels | Mono (for positional audio) |
| Music loudness | -14 LUFS |
| SFX loudness | -20 LUFS |
| Ambient loudness | -24 LUFS |

### Total Audio Assets
| Category | Count |
|----------|------:|
| Music tracks | 33-43 |
| Tower SFX | 20 |
| Ability SFX (activation) | 6 |
| Ability SFX (ongoing) | 4 |
| Interaction SFX | 6 |
| UI SFX | 18 |
| Ambient loops | 10 |
| Enemy death variants | 3-5 |
| **Grand total** | **~100-112 audio assets** |

## New Questions

1. **Camera plan**: Should I create `plans/11_camera_system.md` as a separate detailed plan? The camera affects game feel, UI layout, mobile touch zones, and audio positioning.
A: It looks like the camera plan is there, I will take a look at it.

2. **Positional audio falloff**: How far should sounds reach? Should a tower on the far side of the map be completely silent when zoomed to the opposite side, or just very quiet?
A: Honestly, most tower defense games I have played do not have sounds like that. Actually, I don't recall any tower defense game where the game got more quiet because of distance or something.

3. **Boss entrance music**: Should the boss get its own 10-15 second "intro stinger" that plays over the boss warning? Think Dark Souls boss music cue.
A: Yes, boss music is a must.

4. **FL Studio export format**: FL Studio exports to WAV, MP3, OGG, FLAC. For Godot, OGG for music and WAV for SFX. Are you comfortable exporting in these formats?
A: Yes.

5. **Sound library budget**: If you use a sound library (freesound.org, Splice, etc.), do you have a budget? Some libraries require subscription ($10-20/month).
A: I do not have a strict budget.

6. **Ambient fade during events**: Should ambient sounds change during dynamic level events? E.g., during Power Outage, the HVAC hum stops and emergency klaxon ambient kicks in?
A: That would be ideal, but it does not have to always have sound during these events.

7. **Music memory**: 43 music tracks loaded simultaneously would use significant RAM. Should we stream from disk (slight latency on transitions) or preload the current chapter's tracks?
A: We should preload all tracks we will use for that level, and the rest will be stored on disk. We can add a loading screen to make sure the songs get loaded onto RAM, unless the latency is under 10ms.

8. **SFX pool size**: Currently 8 pooled SFX players. With 20 towers + abilities + UI + positional audio, we may need 16-24 concurrent players. Is this a concern for mobile performance?
A: Mobile performance is a concern. We should explore ways to make this faster. By eliminating positional audio, this should be better. Our players should be lightweight.

9. **Victory/defeat music**: Should these be full tracks (30-60s) or just stingers (3-5s) that fade to silence? The results screen might need its own background music.
A: They will be about 10 secondss, before looping and asking the player to continue. I want the music to play continuously if they sit there in the menu.

10. **Audio fallback**: If a player hasn't downloaded/created audio yet, should the game work silently, or should we include placeholder sounds?
A: They game should work silently, but we should log it to remind ourselves to add audio.
