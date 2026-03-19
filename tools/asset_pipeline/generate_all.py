#!/usr/bin/env python3
"""Master sprite generation script.

Generates all game sprites and saves them as individual PNGs,
then builds animation metadata JSON files.

Usage: python3 generate_all.py [--towers] [--enemies] [--tiles] [--ui] [--effects] [--all]
"""

import os
import sys
import argparse
import subprocess

# Ensure the asset_pipeline package is importable
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from config import TOWER_RAW_DIR, ENEMY_RAW_DIR, TILE_RAW_DIR, UI_RAW_DIR, EFFECT_RAW_DIR, ASSET_DIR, PROJECT_ROOT, TOWER_TYPES
from atlas_utils import save_frames, build_animations_json
from pixel_utils import save_png


def generate_towers():
    """Generate all tower sprites."""
    from generators.tower_sprites import generate_all_towers
    print("Generating tower sprites...")
    registry = {}
    all_towers = generate_all_towers()
    for variant_key, anims in all_towers.items():
        # Find tower name from variant_key (e.g. "halogen_lamp_base" → "halogen_lamp")
        tower_name = next((t for t in TOWER_TYPES if variant_key.startswith(t + "_")), variant_key)
        anim_names = {}
        for anim_name, frames in anims.items():
            names = save_frames(
                frames, TOWER_RAW_DIR, variant_key, "", anim_name,
                entity_subdir=tower_name
            )
            anim_names[anim_name] = names
        registry[variant_key] = {
            "entity_type": "tower",
            "anims": anim_names,
        }
        print(f"  {variant_key}: {sum(len(v) for v in anims.values())} frames")
    print(f"  Total: {len(all_towers)} tower variants")
    return registry


def generate_enemies():
    """Generate all enemy sprites."""
    from generators.enemy_sprites import generate_all_enemies
    print("Generating enemy sprites...")
    registry = {}
    all_enemies = generate_all_enemies()
    for enemy_name, anims in all_enemies.items():
        anim_names = {}
        for anim_name, frames in anims.items():
            names = save_frames(
                frames, ENEMY_RAW_DIR, enemy_name, "", anim_name,
                entity_subdir=enemy_name
            )
            anim_names[anim_name] = names
        registry[enemy_name] = {
            "entity_type": "enemy",
            "anims": anim_names,
        }
        print(f"  {enemy_name}: {sum(len(v) for v in anims.values())} frames")
    print(f"  Total: {len(all_enemies)} enemy types")
    return registry


def generate_tiles():
    """Generate all tile sprites."""
    from generators.tiles import generate_all_tiles
    print("Generating tile sprites...")
    all_tiles = generate_all_tiles()
    os.makedirs(TILE_RAW_DIR, exist_ok=True)
    for name, img in all_tiles.items():
        save_png(img, os.path.join(TILE_RAW_DIR, f"{name}.png"))
    print(f"  Total: {len(all_tiles)} tiles")


def generate_ui():
    """Generate all UI sprites."""
    from generators.ui_elements import generate_all_ui
    print("Generating UI sprites...")
    all_ui = generate_all_ui()
    os.makedirs(UI_RAW_DIR, exist_ok=True)
    for name, img in all_ui.items():
        save_png(img, os.path.join(UI_RAW_DIR, f"{name}.png"))
    print(f"  Total: {len(all_ui)} UI elements")


def generate_effects():
    """Generate all effect sprites."""
    from generators.effects import generate_all_effects
    print("Generating effect sprites...")
    all_effects = generate_all_effects()
    os.makedirs(EFFECT_RAW_DIR, exist_ok=True)
    for name, img in all_effects.items():
        save_png(img, os.path.join(EFFECT_RAW_DIR, f"{name}.png"))
    print(f"  Total: {len(all_effects)} effects")


def generate_fonts():
    """Generate bitmap font atlases."""
    from generators.bitmap_font import generate_fonts
    font_dir = os.path.join(PROJECT_ROOT, "tower-defense", "assets", "fonts")
    print("Generating bitmap fonts...")
    generate_fonts(font_dir)


def run_palette_check():
    """Run the palette verification tool."""
    script = os.path.join(PROJECT_ROOT, "tools", "palette_check", "check_palette.py")
    if not os.path.isfile(script):
        print("ERROR: Palette check tool not found at " + script)
        return False
    result = subprocess.run(
        [sys.executable, script], capture_output=False
    )
    return result.returncode == 0


def run_asset_validator():
    """Run the asset validator."""
    script = os.path.join(PROJECT_ROOT, "tools", "asset_validator", "validate_assets.py")
    if not os.path.isfile(script):
        print("ERROR: Asset validator not found at " + script)
        return False
    result = subprocess.run(
        [sys.executable, script], capture_output=False
    )
    return result.returncode == 0


def run_report():
    """Generate a full asset inventory report."""
    import glob as globmod
    sprites_dir = os.path.join(PROJECT_ROOT, "assets", "sprites")
    categories = ["towers", "enemies", "tiles", "effects", "ui"]
    print("=" * 60)
    print("  NanoLab TD — Asset Inventory Report")
    print("=" * 60)
    total_files = 0
    for cat in categories:
        cat_dir = os.path.join(sprites_dir, cat)
        if not os.path.isdir(cat_dir):
            print(f"\n  {cat}: directory not found")
            continue
        pngs = globmod.glob(os.path.join(cat_dir, "**", "*.png"),
                            recursive=True)
        # Filter out .import files counted as png
        pngs = [p for p in pngs if not p.endswith(".import")]
        total_files += len(pngs)
        print(f"\n  {cat}: {len(pngs)} PNG files")
        # Group by subdirectory
        subdirs = {}
        for p in pngs:
            rel = os.path.relpath(p, cat_dir)
            parts = rel.split(os.sep)
            key = parts[0] if len(parts) > 1 else "(root)"
            subdirs[key] = subdirs.get(key, 0) + 1
        for subdir, count in sorted(subdirs.items()):
            print(f"    {subdir}: {count}")
    print(f"\n  Total PNG files: {total_files}")
    print("=" * 60)


def main():
    parser = argparse.ArgumentParser(description="Generate game sprites")
    parser.add_argument("--towers", action="store_true")
    parser.add_argument("--enemies", action="store_true")
    parser.add_argument("--tiles", action="store_true")
    parser.add_argument("--ui", action="store_true")
    parser.add_argument("--effects", action="store_true")
    parser.add_argument("--fonts", action="store_true")
    parser.add_argument("--all", action="store_true")
    parser.add_argument("--validate", action="store_true",
                        help="Run asset validator after generation")
    parser.add_argument("--palette-check", action="store_true",
                        help="Run palette verification after generation")
    parser.add_argument("--report", action="store_true",
                        help="Generate full asset inventory report")
    args = parser.parse_args()

    # Handle standalone tool flags (can run without generating)
    if args.report:
        run_report()
        if not any([args.towers, args.enemies, args.tiles,
                     args.ui, args.effects, args.fonts,
                     args.all, args.validate, args.palette_check]):
            return
    if args.validate and not any([args.towers, args.enemies, args.tiles,
                                   args.ui, args.effects, args.fonts,
                                   args.all]):
        run_asset_validator()
        return
    if args.palette_check and not any([args.towers, args.enemies, args.tiles,
                                        args.ui, args.effects, args.fonts,
                                        args.all]):
        run_palette_check()
        return

    do_all = args.all or not any([args.towers, args.enemies, args.tiles,
                                   args.ui, args.effects, args.fonts])

    animation_registry = {}

    if do_all or args.towers:
        animation_registry.update(generate_towers())
    if do_all or args.enemies:
        animation_registry.update(generate_enemies())
    if do_all or args.tiles:
        generate_tiles()
    if do_all or args.ui:
        generate_ui()
    if do_all or args.effects:
        generate_effects()
    if do_all or args.fonts:
        generate_fonts()

    # Write animation metadata
    if animation_registry:
        anim_path = os.path.join(ASSET_DIR, "animations.json")
        build_animations_json(animation_registry, anim_path)

    print("\nDone! Raw sprites are in: " + os.path.relpath(ASSET_DIR))
    print("Next step: run atlas_packer on each category directory.")

    # Post-generation checks
    if args.validate:
        print("\n--- Running asset validator ---")
        run_asset_validator()
    if args.palette_check:
        print("\n--- Running palette check ---")
        run_palette_check()


if __name__ == "__main__":
    main()
