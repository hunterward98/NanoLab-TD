# 11 — Camera System (NEW) — IMPLEMENTED

## Why This Is Needed
You requested camera movement in response to the positional audio question. Currently the entire 1040×680 game area is visible at 1:1 scale. There is no camera — what you see is all there is.

Adding a camera system enables:
- Positional audio (towers/enemies louder when nearby)
- Zooming in for visual detail (appreciate sprite art)
- Larger effective map sizes (maps can exceed screen size)
- Dramatic boss entrances (camera zooms to boss)
- Environmental event focus (camera pans to show path changes)
- Mobile accessibility (zoom in on touch targets)

## Proposed Camera Design

### Default View
- **Zoom level 1.0x**: Full map visible (current behavior, 1040×680)
- This is the "strategy view" — see everything, plan tower placement
- Default on both desktop and mobile

### Zoom Levels
| Level | Scale | Visible Area | Use Case |
|-------|------:|-------------|----------|
| 1.0x | 1:1 | Full map (1040×680) | Strategy overview |
| 1.5x | 1:1.5 | ~693×453 px | Moderate detail |
| 2.0x | 1:2 | 520×340 px | Detailed view, sprite appreciation |
| 3.0x | 1:3 | ~347×227 px | Close-up, debugging, drama |

### Controls

#### Desktop (Mouse + Keyboard)
| Action | Input |
|--------|-------|
| Zoom in | Scroll wheel up, or `+` key |
| Zoom out | Scroll wheel down, or `-` key |
| Pan | Middle-mouse drag, or WASD keys, or cursor at screen edges |
| Reset zoom | `Home` key or double-click empty area |
| Quick-zoom to tower | Double-click a tower |
| Quick-zoom to action | `Space` (centers on most active area) |

#### Mobile (Touch)
| Action | Input |
|--------|-------|
| Zoom in/out | Pinch gesture |
| Pan | One-finger drag (when not placing towers) |
| Reset zoom | Double-tap empty area |
| Quick-zoom to tower | Double-tap a tower |

#### Input Conflict Resolution
Touch input is shared between camera control and game actions:
- **When no tower/ability is selected**: Touch controls camera (pan/zoom)
- **When a tower is selected for placement**: Touch places tower, camera is locked
- **When an ability is selected**: Touch uses ability, camera is locked
- **Pinch zoom**: Always works (two-finger gesture doesn't conflict with single-tap actions)

### Camera Behaviors

#### Auto-Follow (When Zoomed In)
When zoomed past 1.0x, the camera gently follows the action:
```gdscript
# Lerp camera toward the "center of action" (weighted average of:
#   - Enemy positions (weight by proximity to exit)
#   - Active ability zones
#   - Recently fired towers)
var action_center := calculate_action_center()
camera.position = camera.position.lerp(action_center, 0.02 * delta * 60)
```
Player can override auto-follow by manually panning. Auto-follow resumes after 3 seconds of no manual input.

#### Dramatic Moments
| Event | Camera Behavior |
|-------|----------------|
| Boss warning | Camera smoothly zooms to 1.5x and pans to boss entrance point (1.5s) |
| Boss spawn | Camera shakes briefly (0.3s), then returns to player control |
| Path reroute event | Camera pans to show the changing path section (2s), then returns |
| Level complete | Camera zooms out to 1.0x, brief pause |
| Lives lost (breach) | Quick camera shake at exit point (0.2s) |

#### Camera Shake
```gdscript
# Shake parameters:
#   intensity: 0.0-1.0 (pixels of offset = intensity * 8)
#   duration: seconds
#   decay: exponential falloff

func shake(intensity: float, duration: float) -> void:
    shake_intensity = intensity
    shake_timer = duration

func _process(delta: float) -> void:
    if shake_timer > 0:
        shake_timer -= delta
        var offset := Vector2(
            randf_range(-1, 1) * shake_intensity * 8,
            randf_range(-1, 1) * shake_intensity * 8
        )
        camera.offset = offset
        shake_intensity *= 0.95  # Decay
    else:
        camera.offset = Vector2.ZERO
```

### Minimap (When Zoomed In)

When zoom > 1.0x, a minimap appears:
- **Position**: Top-right corner of the screen
- **Size**: 160×100 px (proportional to game area)
- **Content**: Simplified view — paths, tower positions, enemy positions
- **Interaction**: Click/tap minimap to pan camera to that location
- **Visibility**: Fade in when zoomed, fade out at 1.0x

### Viewport & UI Considerations

When the camera zooms in:
- **HUD** (top 40px bar) stays fixed on screen (not affected by camera)
- **Side panel** (right 240px) stays fixed
- **Game area** is the only part that zooms/pans
- **Ability buttons** stay fixed (on HUD or side panel)

This means the camera only affects the game viewport (1040×680 area), not the UI overlay.

### Implementation

```gdscript
# scripts/game/game_camera.gd
class_name GameCamera
extends Camera2D

const MIN_ZOOM := 1.0
const MAX_ZOOM := 3.0
const ZOOM_STEP := 0.25
const PAN_SPEED := 400.0
const EDGE_PAN_MARGIN := 40  # pixels from screen edge

var target_zoom: float = 1.0
var is_auto_following: bool = false
var manual_override_timer: float = 0.0

func _ready() -> void:
    zoom = Vector2(MIN_ZOOM, MIN_ZOOM)
    # Set limits to prevent seeing outside the game area
    limit_left = 0
    limit_top = 40  # Below HUD
    limit_right = 1040
    limit_bottom = 720

func zoom_in() -> void:
    target_zoom = minf(target_zoom + ZOOM_STEP, MAX_ZOOM)

func zoom_out() -> void:
    target_zoom = maxf(target_zoom - ZOOM_STEP, MIN_ZOOM)

func _process(delta: float) -> void:
    # Smooth zoom
    var current := zoom.x
    var new_zoom := lerpf(current, target_zoom, 5.0 * delta)
    zoom = Vector2(new_zoom, new_zoom)

    # Edge panning (desktop)
    if target_zoom > MIN_ZOOM:
        _handle_edge_pan(delta)
        _handle_auto_follow(delta)
```

### Positional Audio Integration

With a camera, `AudioStreamPlayer2D` nodes on towers and enemies can use Godot's built-in spatial audio:
- Sounds attenuate based on distance from camera center
- Max distance: 600px (beyond this, sound is inaudible)
- Attenuation model: Inverse distance

```gdscript
# On each tower/enemy with sound:
var audio: AudioStreamPlayer2D
audio.max_distance = 600
audio.attenuation = 1.0  # Inverse distance
audio.bus = "Positional"
```

## Questions

1. **Map size expansion**: With a camera, maps could be larger than 1040×680 (more than 26×17 cells). Should we keep the current grid size or allow larger maps?
A: Yes, map size should be variable now.

2. **Zoom memory**: Should the camera remember the player's preferred zoom level between levels? Or always start at 1.0x?
A: Always start at 1.0x.

3. **Minimap toggle**: Should the minimap be always visible when zoomed, or should the player be able to hide it?
A: There shouldn't be a minimap. We should only zoom in up to 2.5x so that they can still see a good portion of the map without a need for the minimap.

4. **Camera during wave pause**: When the wave is paused, should the camera be freely controllable (zoom around to plan)? Or frozen?
A: Camera should be controllable when wave is paused to allow for tower placement, upgrades, etc.

5. **Camera sensitivity setting**: Should camera pan speed and zoom speed be configurable in settings?
A: Yes.

6. **Performance at high zoom**: At 3.0x zoom, fewer entities are visible but they're rendered larger. Any mobile performance concerns?
A: No.

7. **Tower placement while zoomed**: When placing a tower while zoomed in, should the valid cell highlighting still work correctly? This requires the tower panel to translate screen coordinates to world coordinates through the camera transform.
A: Yes.

8. **Camera for level editor**: Should the Steam level editor also use this camera system for creating/editing levels?
A: Yes.
