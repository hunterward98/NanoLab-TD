# 12 — Performance & Optimization — IMPLEMENTED

## Why This Plan Exists
Mobile is a primary platform (Android first). Tower defense games can have 100+ entities on screen with particles, animations, and audio. Without performance planning, the game will lag on mid-range phones.

## Performance Budget

### Target Specs
| Platform | Target FPS | Min Device | RAM Budget | Draw Calls |
|----------|-----------|-----------|-----------|------------|
| Desktop (Steam) | 60 FPS | Any modern PC | 512 MB | No limit |
| Android | 60 FPS, 30 FPS min | Snapdragon 665 / Mali-G52 (2019 mid-range) | 200 MB | < 200 |
| iOS (future) | 60 FPS | iPhone 8+ | 200 MB | < 200 |

### Per-Frame Budget at 60 FPS
- **16.67ms per frame** total
- Game logic: < 4ms
- Rendering: < 8ms
- Audio: < 1ms
- Headroom: ~3.67ms

## Known Performance Risks

### 1. Entity Count
- Up to 100+ enemies on screen (no cap, waves stack)
- 20+ towers placed
- 6+ zone effects active
- Projectiles in flight
- Status effect particles

**Mitigation:**
- Object pooling for enemies, projectiles, particles (don't instantiate/free each frame)
- Pre-allocate enemy pool of 150 nodes at level start
- Reuse dead enemy nodes instead of `queue_free()` + `instantiate()`

### 2. Sprite Animation (Post-Refactor)
Switching from `_draw()` to `AnimatedSprite2D` changes the rendering model:
- Each entity becomes a scene with sprite nodes
- Godot batches 2D sprites efficiently with the GL Compatibility renderer
- **Risk**: Many `AnimatedSprite2D` nodes updating simultaneously
- **Mitigation**: Use `SpriteFrames` shared across same-type entities (not per-instance). Pause animations for off-screen entities.

### 3. Custom `_draw()` vs Sprite2D Performance
The current `_draw()` approach has advantages:
- No scene tree overhead
- Direct draw calls are very fast
- No animation state machines

**Hybrid approach**: Keep `_draw()` for simple elements (health bars, grid lines, path indicators) but use `Sprite2D`/`AnimatedSprite2D` for entity visuals. This preserves performance while enabling proper art.

### 4. Particle Effects
Hit effects capped at 20 simultaneous (per your answer).
- Use `GPUParticles2D` for persistent effects (zone damage, status auras)
- Use simple sprite-based effects for hit flashes (cheaper than GPU particles)
- Pool particle nodes — don't create/destroy each hit

### 5. Audio on Mobile
You said mobile performance is a concern and to eliminate positional audio.
- Use standard `AudioStreamPlayer` (not `AudioStreamPlayer2D`)
- SFX pool: increase from 8 to 16 players
- Limit simultaneous looping tower sounds: max 6 (prioritize by proximity to screen center or loudest towers)
- Preload chapter music (3-4 OGG tracks) on level load screen

### 6. Map Rendering with Variable Sizes
Variable map sizes mean potentially larger grids to render:
- Only render visible cells (frustum culling via camera viewport)
- Use `CanvasItem.visible` = false for off-screen entities
- Tile rendering: draw only tiles within camera viewport + 1 cell margin

### 7. Wave Stacking
Waves can stack (start next wave before current finishes). Worst case: multiple waves active simultaneously = 150+ enemies.
- Test with stress scenario: 3 stacked waves, all enemies on screen
- If FPS drops below 30, reduce particle effects first, then animation frame rates

## Optimization Techniques

### Object Pooling System
```gdscript
# scripts/game/entity_pool.gd
class_name EntityPool

var _pool: Array[Node2D] = []
var _scene: PackedScene
var _max_size: int

func _init(scene: PackedScene, initial_size: int, max_size: int) -> void:
    _scene = scene
    _max_size = max_size
    for i in initial_size:
        var node := scene.instantiate() as Node2D
        node.visible = false
        _pool.append(node)

func acquire() -> Node2D:
    for node in _pool:
        if not node.visible:
            node.visible = true
            return node
    if _pool.size() < _max_size:
        var node := _scene.instantiate() as Node2D
        _pool.append(node)
        return node
    return null  # Pool exhausted

func release(node: Node2D) -> void:
    node.visible = false
    # Reset state...
```

### Render Culling
```gdscript
func _process(_delta: float) -> void:
    var viewport_rect := get_viewport_rect()
    var camera_transform := get_canvas_transform()
    for enemy in enemies:
        var screen_pos := camera_transform * enemy.global_position
        enemy.visible = viewport_rect.grow(40).has_point(screen_pos)
```

### Animation LOD (Level of Detail)
- Entities near camera center: full animation (4 frames)
- Entities at edge of view: reduced animation (2 frames)
- Entities off-screen: no animation updates

### Profiling Tools
Godot has built-in profiling:
- **Monitor panel**: FPS, draw calls, physics time, idle time
- **Debugger > Profiler**: Per-function time breakdown
- **`OS.get_static_memory_usage()`**: Track RAM
- **`Performance.get_monitor(Performance.TIME_PROCESS)`**: Frame time

### Mobile-Specific Optimizations
1. **Reduce draw calls**: Atlas textures (pack all sprites into sprite sheets)
2. **Disable MSAA**: Not needed for pixel art (nearest-neighbor filtering)
3. **Limit shader complexity**: Avoid custom shaders for basic sprites
4. **Compress textures**: Use ETC2 for Android, ASTC for iOS
5. **Lower particle counts**: Half the desktop particle budget
6. **Frame skip**: If frame time > 20ms, skip particle rendering for 1 frame

## Benchmarks to Establish

Before shipping, run these tests on target Android device:

| Test | Expected FPS | Action if Below |
|------|-------------|-----------------|
| Empty level, 0 enemies | 60 | Renderer issue |
| 20 towers placed, 0 enemies | 60 | Tower rendering issue |
| 50 enemies, no towers | 60 | Enemy rendering issue |
| 20 towers + 50 enemies | 55+ | Acceptable |
| 20 towers + 100 enemies (wave stack) | 45+ | Reduce particles |
| 20 towers + 150 enemies (stress) | 30+ | Reduce animations |
| Boss wave (boss + 30 enemies + effects) | 45+ | Acceptable |

## Questions

1. **Target Android device**: Do you have a specific Android phone you'll test on? Knowing the GPU/SoC helps set realistic performance targets.
A: A google pixel 7.

2. **Quality settings**: Should the game have a "Performance" vs "Quality" toggle in settings? Performance mode could reduce particles, animation frames, and effect counts.
A: No. This is a pixel art game so performance should be the default.

3. **Loading screen duration**: How long is acceptable for a level loading screen (where we preload music + textures)? 1-2 seconds? 3-5 seconds?
A: Any loading time is fine as long as in-game performance is prioritized.

4. **Background processing**: When the game is minimized (mobile), should it pause completely or continue running? Pausing saves battery and prevents background resource use.
A: Pause completely.

5. **Memory warning**: On Android, the OS can kill apps that use too much RAM. Should we implement a memory monitor that reduces quality when RAM usage is high?
A: Yes.

6. **Draw call monitoring**: Should we add a debug overlay (togglable in settings or dev mode) that shows FPS, draw calls, and entity count?
A: Yes.
