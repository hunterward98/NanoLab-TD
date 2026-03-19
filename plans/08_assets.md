# 08 — Assets & Art Pipeline — REVISION 2

## Status: Partially Implemented (Base Images Only)

### What Went Wrong

The first pass generated **only base/static images** from PixelLab for towers and enemies. The animation system (`SpriteLoader`) expects multiple frames per animation (idle=4, attack=5, placement=4, destruction=5, power_down=3 for towers; move=4, death=5, special=4 for enemies). Only frame 0 of each animation was replaced with a PixelLab image — frames 1+ remained old Pillow-generated procedural sprites, causing **visible flickering** between art styles during animation.

Additionally, tile PNG files were generated but **never integrated into the game renderer**. The game's `_draw_grid()` function still uses `draw_rect()` with flat chapter theme colors, making levels look basic and outdated.

### Root Causes

1. **Tower animations**: PixelLab's `create_character` generates a single static image per call. We saved it as `{tier}_idle_0.png` but never generated the remaining 20 frames per tier. The `derive_animations.py` script exists to fill these gaps but has a guard (`if os.path.exists(attack_0): return 0`) that skips towers that already have old Pillow attack frames. Towers in the `PILLOW_TOWERS` set were skipped entirely.
2. **Enemy animations**: Same pattern — `base.png` was generated but `derive_animations.py` skips enemies where `move_0.png` already exists from the old Pillow pipeline.
3. **Tile rendering**: 61 tile PNGs exist in `assets/sprites/tiles/` but `_draw_grid()` in `game.gd` only uses `Color` fills. No code loads or draws tile textures. Tiles were generated but the rendering pipeline was never updated.
4. **No PixelLab animation generation**: We never used PixelLab's `animate_character` tool to generate actual multi-frame animations. Instead we relied on `derive_animations.py` which applies simple Pillow effects (glow pulses, pixel scatter, desaturation) to a static base — these look procedural, not hand-drawn.

---

## Revised Pipeline

### Phase 1: Fix Tower/Enemy Animation Flickering (Immediate)

**Goal**: Eliminate art style mixing by ensuring ALL animation frames come from the same source.

#### Option A: Re-derive from PixelLab base images (Fast, lower quality)
1. Delete ALL old Pillow-generated animation frames for towers and enemies
2. Run `derive_animations.py --all` with the `PILLOW_TOWERS` skip-list emptied
3. This gives consistent style (PixelLab base + Pillow-derived effects) but animations are still procedural glow/scatter effects

#### Option B: Generate proper animations via PixelLab (Slower, higher quality)
1. Use `create_character` to generate base sprites with proper view/pose
2. Use `animate_character` to generate multi-frame animation sequences:
   - Towers: idle loop (4 frames), attack (5 frames)
   - Enemies: walk cycle (4 frames), death (5 frames)
3. Use `derive_animations.py` only for placement/destruction/power_down (mechanical effects that don't need hand-drawn quality)

**Recommendation**: Option A immediately to fix flickering, then Option B incrementally for key towers/enemies.

#### derive_animations.py Fixes Required
```python
# 1. Remove the PILLOW_TOWERS skip-list (line 35-39)
#    ALL towers should go through the same pipeline

# 2. Change skip guard to check for style consistency, not just existence:
#    Instead of: if os.path.exists(attack_0): return 0
#    Check: if attack frames are PixelLab-derived (not old Pillow), skip
#    Simplest fix: add --force flag to regenerate all frames
```

### Phase 2: Tile-Based Map Rendering

**Goal**: Replace flat `draw_rect()` grid with textured tile rendering.

#### PixelLab Tileset Generation

Use `create_topdown_tileset` for each of the 10 chapter themes. Each tileset needs:

| Tile Type | Count | Description |
|-----------|-------|-------------|
| Floor | 2 variants | Buildable cells (checkerboard pair) |
| Path | 1 + connectors | Enemy walkway, ideally with directional edges |
| Blocked | 2-3 variants | Lab equipment, obstacles |
| Spawn point | 1 | Enemy entry marker |
| Exit point | 1 | Breach/goal marker |

**PixelLab `create_topdown_tileset` parameters:**
- `description`: Chapter-specific theme description (see Chapter Themes below)
- `tile_size`: 40 (matches CELL_SIZE)
- `theme`: "dungeon" or "nature" depending on chapter
- `style`: "game_topdown"

#### Chapter Tileset Prompts

| Ch | Theme | Floor Description | Path Description |
|----|-------|-------------------|------------------|
| 1 | Clean Lab | Sterile white-blue lab floor tiles, fluorescent lighting | Polished corridor, slightly worn center |
| 2 | Culture Lab | Warm amber-brown tiles, petri dish residue stains | Dark culture medium trail, organic brown |
| 3 | Biohazard Wing | Olive-yellow warning tiles, subtle hazard stripe | Reinforced walkway, yellow-black edge marks |
| 4 | Containment Zone | Deep purple-gray reinforced plating | Heavy-duty corridor, purple lighting |
| 5 | Outbreak Ward | Damaged red-brown tiles, hairline cracks | Blood-stained corridor, broken edges |
| 6 | Core Facility | Dark tech-blue server room floor | Cable-channeled walkway, blue data lines |
| 7 | Fungal Cavern | Dark green-gray organic floor, moss patches | Cleared path through overgrowth |
| 8 | Neural Lab | Magenta-tinted clean room tiles | Neural pathway, synapse-like glow lines |
| 9 | Biofilm Depths | Cyan-gray slime-coated surfaces | Cleared channel through biofilm |
| 10 | Ground Zero | Dark red-black corrupted floor, pulsing veins | Necrotic tissue corridor, organic horror |

#### Rendering Integration

Modify `_draw_grid()` in `game.gd` to use tile textures:

```gdscript
# In _ready() or level init:
var tile_textures: Dictionary = {}  # {chapter_id: {type: Texture2D}}

func _load_chapter_tiles(chapter: int) -> void:
    var base_path := "res://assets/sprites/tiles/ch%d_" % chapter
    tile_textures = {
        "floor": load(base_path + "floor.png"),
        "floor_alt": load(base_path + "floor_alt.png"),
        "path": load(base_path + "path.png"),
        "blocked": load(base_path + "blocked.png"),
    }

# In _draw_grid(), replace draw_rect with draw_texture:
func _draw_grid() -> void:
    for gy in GRID_ROWS:
        for gx in GRID_COLS:
            var pos := Vector2(gx * CELL_SIZE, HUD_HEIGHT + gy * CELL_SIZE)
            var cell_type := gs.grid[gy * GRID_COLS + gx]
            var tex: Texture2D
            match cell_type:
                1: tex = tile_textures.path
                2: tex = tile_textures.floor  # tower placed
                3: tex = tile_textures.blocked
                _:
                    tex = tile_textures.floor if (gx + gy) % 2 == 0 \
                        else tile_textures.floor_alt
            grid_renderer.draw_texture(tex, pos)
    # ... rest of overlays (path dashes, hover, etc.) remain as draw calls
```

**Fallback**: If tile textures are missing for a chapter, fall back to the current `draw_rect()` color system. This makes the transition safe and incremental.

### Phase 3: Full PixelLab Animation Sets (Quality Pass)

**Status: Partially Complete (5/10 towers, 0/10 enemies)**

PixelLab character creation has a ~70% failure rate as of 2026-03-18. Animations work reliably once a character exists. The `integrate_characters.py` script handles downloading, extracting, and converting PixelLab character ZIPs into game sprite format.

#### Tower Animation Priority (by frequency in gameplay)
1. Disinfectant Sprayer — ✅ DONE (idle + attack from PixelLab)
2. Halogen Lamp — ✅ DONE (idle + attack from PixelLab)
3. Cryo Jet — ✅ DONE (idle + attack from PixelLab)
4. Bunsen Burner — ❌ FAILED (5 creation attempts, all failed)
5. Pipette Dropper — ❌ FAILED (5 creation attempts, all failed)
6. Centrifuge — ❌ FAILED (3 creation attempts, all failed)
7. Antibody Injector — ✅ DONE (idle + attack from PixelLab)
8. Microscope Laser — ❌ FAILED (3 creation attempts, all failed)
9. Magnetic Stirrer — ❌ FAILED (1 creation attempt failed)
10. Solar Cell Array — ✅ DONE (idle + attack from PixelLab, replaces Cryogenic Cooler in priority)

For each tower tier:
- `animate_character` with action "idle" → 4 frames
- `animate_character` with action "attack" → 5 frames
- Keep `derive_animations.py` for placement/destruction/power_down

#### Enemy Animation Priority (by frequency in levels)
1. Rhinovirus, E. Coli, Dust Mite (ch1 enemies, most seen)
2. Influenza, Salmonella (ch2)
3. All 10 bosses (48x48, high visual impact)

For each enemy:
- `animate_character` with action "walk" → 4 frames
- `animate_character` with action "death" → 5 frames
- Keep `derive_animations.py` for special ability flash

---

## PixelLab Tool Reference

### create_character
- Generates a **single static** character image
- Parameters: `description`, `view` (front/back/left/right), `size` (32 or 48)
- Use for: base tower sprites, base enemy sprites

### animate_character
- Generates **multi-frame animation** from a character reference
- Parameters: `character_id` (from create_character), `action`, `frame_count`
- Use for: idle loops, attack sequences, walk cycles, death animations
- **This is the key tool we missed in the first pass**

### create_topdown_tileset
- Generates a **Wang tileset** for seamless terrain
- Parameters: `description`, `tile_size`, `theme`, `style`
- Returns 16 or 23 tile variants for auto-tiling
- Use for: chapter floor/path/blocked tiles

### create_map_object
- Generates standalone objects for placement on maps
- Use for: blocked cell lab equipment, decorative elements, spawn/exit markers

---

## Asset Inventory (Revised)

### Towers: 20 types x 5 tiers = 100 tier variants
| Animation | Frames | Source | Total Frames |
|-----------|--------|--------|-------------|
| idle | 4 | PixelLab animate_character (priority) or derive_animations.py | 400 |
| attack | 5 | PixelLab animate_character (priority) or derive_animations.py | 500 |
| placement | 4 | derive_animations.py (scale-up effect) | 400 |
| destruction | 5 | derive_animations.py (scatter effect) | 500 |
| power_down | 3 | derive_animations.py (desaturate) | 300 |
| **Subtotal** | | | **2,100** |

### Enemies: 44 types (38 regular + 4 spawned + 10 bosses [note: CLAUDE.md says 33+1+10=44])
| Animation | Frames | Source | Total Frames |
|-----------|--------|--------|-------------|
| move | 4 | PixelLab animate_character (priority) or derive_animations.py | 176 |
| death | 5 | PixelLab animate_character (priority) or derive_animations.py | 220 |
| special | 4 | derive_animations.py (color flash) | 176 |
| **Subtotal** | | | **572** |

### Tiles: 10 chapters
| Type | Per Chapter | Source | Total |
|------|------------|--------|-------|
| Floor (2 variants) | 2 | PixelLab create_topdown_tileset | 20 |
| Path | 1 | PixelLab create_topdown_tileset | 10 |
| Blocked (2-3 variants) | 3 | PixelLab create_map_object | 30 |
| Spawn/Exit markers | 2 | PixelLab create_map_object | 20 |
| **Subtotal** | | | **80** |

### Grand Total: ~2,752 frames + 80 tiles

---

## Execution Order

1. **Fix flickering NOW**: Empty `PILLOW_TOWERS` set, add `--force` flag to `derive_animations.py`, regenerate all animation frames from PixelLab base images
2. **Generate chapter tilesets**: Use `create_topdown_tileset` for all 10 chapters
3. **Integrate tile rendering**: Modify `_draw_grid()` to use tile textures with color fallback
4. **Quality pass**: Use `animate_character` for top-10 towers and enemies
5. **Polish**: Generate map objects for blocked cells, spawn/exit markers

## Art Style Reference

Same as before: Terraria + Stardew Valley pixel art.
- 1px dark outline
- 2-3 color ramp shading
- High saturation for entities, muted for environments
- Dark lab backgrounds, bright sprites
- 96-color palette enforced (post-process reduction after PixelLab generation)
