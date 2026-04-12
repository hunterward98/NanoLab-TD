"""Integrate PixelLab character ZIPs into game sprite assets.

Downloads character ZIPs from PixelLab, extracts animation frames, and
converts them into the format expected by SpriteLoader:
  towers: assets/sprites/towers/{dir_name}/{tier_prefix}_{anim}_{frame}.png
  enemies: assets/sprites/enemies/{dir_name}/{anim}_{frame}.png

The PixelLab breathing-idle animation maps to the game's "idle" animation.
The PixelLab fireball animation maps to the game's "attack" animation.
Only the "south" direction is used (top-down view facing camera).

Usage:
    python3 tools/asset_pipeline/integrate_characters.py --tower disinfectant_sprayer CHARACTER_ID
    python3 tools/asset_pipeline/integrate_characters.py --enemy rhinovirus CHARACTER_ID
    python3 tools/asset_pipeline/integrate_characters.py --manifest manifest.json
"""

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile

from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from config import (
    ASSET_DIR, TOWER_TYPES, TOWER_TIERS, ENEMY_TYPES,
    TOWER_SPRITE_SIZE, ENEMY_SPRITE_SIZE, BOSS_SPRITE_SIZE,
    ENEMY_SPAWNED_SIZE, ROTATION_DIRECTIONS,
    TOWER_IDLE_FRAMES, TOWER_ATTACK_FRAMES,
    TOWER_PLACEMENT_FRAMES, TOWER_DESTRUCTION_FRAMES, TOWER_POWERDOWN_FRAMES,
    ENEMY_MOVE_FRAMES, ENEMY_DEATH_FRAMES, ENEMY_SPECIAL_FRAMES,
)

CHARACTERS_DIR = os.path.join(os.path.dirname(__file__), "characters")
API_BASE = "https://api.pixellab.ai/mcp/characters"

# PixelLab animation name -> game animation name + frame count
# Template animations (breathing-idle, fireball) are consistent because they
# transform the existing character — no cross-call inconsistency.
TOWER_ANIM_MAP = {
    "breathing-idle": ("idle", TOWER_IDLE_FRAMES),
    "fireball": ("attack", TOWER_ATTACK_FRAMES),
}

ENEMY_ANIM_MAP = {
    "walking": ("move", ENEMY_MOVE_FRAMES),
    "walk": ("move", ENEMY_MOVE_FRAMES),
    "falling-back-death": ("death", ENEMY_DEATH_FRAMES),
}

# Preferred direction for frame extraction (south = facing camera in top-down)
PREFERRED_DIRECTION = "south"


def download_character(character_id, out_dir):
    """Download and extract a character ZIP from PixelLab."""
    os.makedirs(out_dir, exist_ok=True)
    zip_path = os.path.join(out_dir, f"{character_id}.zip")
    extract_dir = os.path.join(out_dir, character_id)

    if os.path.isdir(extract_dir) and os.listdir(extract_dir):
        print(f"  Already downloaded: {extract_dir}")
        return extract_dir

    url = f"{API_BASE}/{character_id}/download"
    print(f"  Downloading {url}...")
    result = subprocess.run(
        ["curl", "-L", "--fail", "-o", zip_path, url],
        capture_output=True, text=True
    )
    if result.returncode != 0:
        print(f"  FAILED: {result.stderr}")
        return None

    size = os.path.getsize(zip_path)
    if size < 1024:
        print(f"  FAILED: ZIP too small ({size} bytes) — animations may still be processing")
        os.remove(zip_path)
        return None

    subprocess.run(["unzip", "-o", zip_path, "-d", extract_dir],
                   capture_output=True, text=True)
    os.remove(zip_path)
    print(f"  Extracted to {extract_dir}")
    return extract_dir


def get_animation_frames(extract_dir, pixellab_anim_name, direction=PREFERRED_DIRECTION):
    """Get sorted frame paths for an animation + direction from extracted ZIP."""
    anim_dir = os.path.join(extract_dir, "animations", pixellab_anim_name, direction)
    if not os.path.isdir(anim_dir):
        # Try other directions as fallback
        anim_base = os.path.join(extract_dir, "animations", pixellab_anim_name)
        if os.path.isdir(anim_base):
            available = sorted(os.listdir(anim_base))
            if available:
                anim_dir = os.path.join(anim_base, available[0])
                print(f"    Using fallback direction: {available[0]}")
            else:
                return []
        else:
            return []

    frames = sorted([
        os.path.join(anim_dir, f)
        for f in os.listdir(anim_dir)
        if f.endswith(".png")
    ])
    return frames


def integrate_tower(tower_name, character_id, tier="base"):
    """Integrate a PixelLab character as tower sprites."""
    if tower_name not in TOWER_TYPES:
        print(f"  ERROR: Unknown tower '{tower_name}'")
        return 0

    extract_dir = download_character(character_id, CHARACTERS_DIR)
    if not extract_dir:
        return 0

    tower_dir = os.path.join(ASSET_DIR, "towers", tower_name)
    os.makedirs(tower_dir, exist_ok=True)
    saved = 0

    for pixellab_anim, (game_anim, target_frames) in TOWER_ANIM_MAP.items():
        frames = get_animation_frames(extract_dir, pixellab_anim)
        if not frames:
            print(f"    No '{pixellab_anim}' animation found")
            continue

        saved += _copy_frames(frames, tower_dir, tier, game_anim,
                              target_frames, TOWER_SPRITE_SIZE)

    # Extract all 8 rotation direction images
    rotations_dir = os.path.join(extract_dir, "rotations")
    for direction in ROTATION_DIRECTIONS:
        rot_path = os.path.join(rotations_dir, f"{direction}.png")
        if os.path.exists(rot_path):
            dest_path = os.path.join(tower_dir, f"{tier}_rotate_{direction}.png")
            _resize_and_save(rot_path, dest_path, TOWER_SPRITE_SIZE)
            saved += 1

    # Copy south rotation as the base sprite (used by derive_animations.py)
    rotation_south = os.path.join(rotations_dir, "south.png")
    if os.path.exists(rotation_south):
        base_path = os.path.join(tower_dir, f"{tier}_base.png")
        _resize_and_save(rotation_south, base_path, TOWER_SPRITE_SIZE)
        saved += 1

    if saved > 0:
        rot_count = sum(1 for d in ROTATION_DIRECTIONS
                        if os.path.exists(os.path.join(rotations_dir, f"{d}.png")))
        print(f"    Saved {rot_count} rotation sprites for {tier}")

    return saved


def integrate_enemy(enemy_name, character_id):
    """Integrate a PixelLab character as enemy sprites."""
    if enemy_name not in ENEMY_TYPES:
        print(f"  ERROR: Unknown enemy '{enemy_name}'")
        return 0

    # Determine sprite size
    if enemy_name.startswith("boss_"):
        sprite_size = BOSS_SPRITE_SIZE
    elif enemy_name in ("mini_yeast", "tiny_spore", "pox_node", "cordyceps_sporeling"):
        sprite_size = ENEMY_SPAWNED_SIZE
    else:
        sprite_size = ENEMY_SPRITE_SIZE

    extract_dir = download_character(character_id, CHARACTERS_DIR)
    if not extract_dir:
        return 0

    enemy_dir = os.path.join(ASSET_DIR, "enemies", enemy_name)
    os.makedirs(enemy_dir, exist_ok=True)
    saved = 0

    for pixellab_anim, (game_anim, target_frames) in ENEMY_ANIM_MAP.items():
        frames = get_animation_frames(extract_dir, pixellab_anim)
        if not frames:
            continue
        saved += _copy_frames(frames, enemy_dir, "", game_anim,
                              target_frames, sprite_size)
        break  # Only use first matching animation name

    # Copy rotation south as base sprite
    rotation_south = os.path.join(extract_dir, "rotations", "south.png")
    if os.path.exists(rotation_south):
        base_path = os.path.join(enemy_dir, "base.png")
        _resize_and_save(rotation_south, base_path, sprite_size)
        saved += 1

    return saved


def _copy_frames(src_frames, dest_dir, prefix, anim_name, target_count, sprite_size):
    """Copy and adapt animation frames to game format."""
    saved = 0
    n_src = len(src_frames)

    for i in range(target_count):
        # Map target frame index to source frame (wrap or interpolate)
        src_idx = i % n_src if n_src > 0 else 0
        src_path = src_frames[src_idx]

        if prefix:
            dest_name = f"{prefix}_{anim_name}_{i}.png"
        else:
            dest_name = f"{anim_name}_{i}.png"
        dest_path = os.path.join(dest_dir, dest_name)

        _resize_and_save(src_path, dest_path, sprite_size)
        saved += 1

    anim_label = f"{prefix}_{anim_name}" if prefix else anim_name
    print(f"    Saved {saved} frames for {anim_label} ({n_src} src -> {target_count} target)")
    return saved


def _resize_and_save(src_path, dest_path, target_size):
    """Load a PNG, resize to target_size if needed, and save."""
    img = Image.open(src_path).convert("RGBA")
    if img.width != target_size or img.height != target_size:
        img = img.resize((target_size, target_size), Image.NEAREST)
    img.save(dest_path, "PNG")


def process_manifest(manifest_path):
    """Process a JSON manifest of character->asset mappings."""
    with open(manifest_path) as f:
        manifest = json.load(f)

    total = 0
    for entry in manifest.get("towers", []):
        name = entry["name"]
        char_id = entry["character_id"]
        tier = entry.get("tier", "base")
        print(f"\nTower: {name} (tier={tier})")
        total += integrate_tower(name, char_id, tier)

    for entry in manifest.get("enemies", []):
        name = entry["name"]
        char_id = entry["character_id"]
        print(f"\nEnemy: {name}")
        total += integrate_enemy(name, char_id)

    return total


def auto_derive_animations(tower_name=None, enemy_name=None):
    """Run derive_animations.py to fill in attack/placement/destruction frames."""
    script = os.path.join(os.path.dirname(__file__), "derive_animations.py")
    cmd = [sys.executable, script, "--force"]
    if tower_name:
        cmd.append("--towers")
    if enemy_name:
        cmd.append("--enemies")
    print(f"\n  Auto-deriving animation frames...")
    subprocess.run(cmd, cwd=os.path.dirname(__file__))


def main():
    parser = argparse.ArgumentParser(
        description="Integrate PixelLab characters into game sprites")
    parser.add_argument("--tower", type=str, help="Tower directory name")
    parser.add_argument("--enemy", type=str, help="Enemy directory name")
    parser.add_argument("--tier", type=str, default="base", help="Tower tier prefix")
    parser.add_argument("--manifest", type=str, help="JSON manifest file")
    parser.add_argument("--retry", type=int, default=1,
                        help="Number of download attempts (default: 1)")
    parser.add_argument("--derive", action="store_true",
                        help="Auto-run derive_animations.py after integration")
    parser.add_argument("character_id", nargs="?", help="PixelLab character UUID")
    args = parser.parse_args()

    total = 0
    if args.manifest:
        total = process_manifest(args.manifest)
    elif args.tower and args.character_id:
        print(f"Integrating tower: {args.tower}")
        for attempt in range(args.retry):
            total = integrate_tower(args.tower, args.character_id, args.tier)
            if total > 0:
                break
            if attempt < args.retry - 1:
                print(f"  Retry {attempt + 2}/{args.retry}...")
    elif args.enemy and args.character_id:
        print(f"Integrating enemy: {args.enemy}")
        for attempt in range(args.retry):
            total = integrate_enemy(args.enemy, args.character_id)
            if total > 0:
                break
            if attempt < args.retry - 1:
                print(f"  Retry {attempt + 2}/{args.retry}...")
    else:
        parser.print_help()
        return

    print(f"\nTotal: {total} files saved")

    if args.derive and total > 0:
        auto_derive_animations(
            tower_name=args.tower,
            enemy_name=args.enemy,
        )


if __name__ == "__main__":
    main()
