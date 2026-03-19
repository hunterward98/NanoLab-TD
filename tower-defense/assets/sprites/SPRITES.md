# Sprite Asset Pipeline

## Overview

Sprites go through a two-stage pipeline before the game can use them:

```
Python generators  -->  Individual PNGs (raw/)  -->  Atlas sheets (*.png + *.json)
   (source)              (editable files)              (runtime format)
```

1. **Python scripts** (`tools/asset_pipeline/`) generate individual sprite PNGs procedurally using Pillow
2. **atlas_packer** (`tools/atlas_packer/`) packs those PNGs into texture atlas sheets with JSON metadata
3. **C++ sprite_loader** loads the atlas at startup; the game renders sprites by sampling regions from the atlas

## Why Atlases?

The game does NOT load individual PNGs at runtime. Instead, all sprites for a category (towers, enemies, etc.) are packed into a single atlas texture. This is standard practice for 2D games:

- **Performance**: One GPU texture bind per category instead of hundreds
- **Batching**: All sprites from the same atlas can be drawn in a single batch
- **Size**: Packing removes wasted transparent space; atlas PNGs are smaller than the sum of individual files

**Never edit atlas PNGs directly** — their layout is auto-generated and the coordinates in the JSON would break. Edit the source files in `raw/` instead.

## Directory Structure

```
sprites/
  towers.png + towers.json    <-- Atlas (runtime, auto-generated)
  enemies.png + enemies.json
  tiles.png + tiles.json
  ui.png + ui.json
  effects.png + effects.json
  animations.json              <-- Animation metadata (frame sequences, durations)

  raw/                         <-- Source sprites (edit these)
    towers/
      halogen_lamp/            <-- One subdirectory per tower
        base_idle_0.png
        base_attack_0.png
        tier2_idle_0.png
        path_a_idle_0.png
        ...
      disinfectant_sprayer/
        ...
    enemies/
      rhinovirus/              <-- One subdirectory per enemy
        move_0.png
        death_0.png
        special_0.png
        ...
      e_coli/
        ...
    tiles/                     <-- Flat (few files)
    ui/                        <-- Flat (few files)
    effects/                   <-- Flat (few files)
```

Towers and enemies use per-entity subdirectories so you can quickly find all sprites for a specific tower or enemy type.

## How Sprite Names Work

The atlas_packer derives sprite names from the directory structure:

```
raw/towers/halogen_lamp/base_idle_0.png  -->  "halogen_lamp_base_idle_0"
             (subdir)      (filename)          (subdir + "_" + stem)
```

These names must match what `animations.json` and the C++ sprite loader expect. As long as you don't rename files or directories, everything stays in sync.

## Editing Sprites

To modify a sprite:

1. Edit the PNG in `raw/{category}/{entity}/` (or edit the Python generator in `tools/asset_pipeline/generators/`)
2. Re-run atlas_packer:
   ```bash
   atlas_packer -i tower-defense/assets/sprites/raw/towers -o tower-defense/assets/sprites/towers
   ```
3. Rebuild and run the game

To regenerate all sprites from Python scripts:
```bash
python3 tools/asset_pipeline/generate_all.py --all
```

## Sprite Dimensions

| Category | Size | Notes |
|----------|------|-------|
| Tower | 32x32 | Fits in 40x40 cell with padding |
| Enemy | 16x16 | Matches ENEMY_VISUAL_SIZE |
| Tile | 40x40 | Matches CELL_SIZE |
| UI Icon | 16x16 | Resource icons, status effects |
| Projectile | 8x8 | Darts, droplets |
| Effect/Zone | 32x32 | AOE overlays, clouds |

## Naming Conventions

- **Towers**: `{tier}_{anim}_{frame}` inside `raw/towers/{tower_name}/`
- **Enemies**: `{anim}_{frame}` inside `raw/enemies/{enemy_name}/`
- **Tiers**: base, tier2, path_a, path_b, path_c
- **Tower anims**: idle (4f), attack (5f), placement (4f), destruction (5f), power_down (3f)
- **Enemy anims**: move (4f), death (5f), special (4f)
