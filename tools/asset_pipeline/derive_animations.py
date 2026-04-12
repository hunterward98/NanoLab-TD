"""Derive animation frames from PixelLab base sprites.

Processes static base PNGs into full animation frame sets for towers and
enemies, renames tiles, and downscales UI icons / spawned minions.

Usage:
    python3 tools/asset_pipeline/derive_animations.py --all
    python3 tools/asset_pipeline/derive_animations.py --towers --enemies
    python3 tools/asset_pipeline/derive_animations.py --dry-run --all
"""

import argparse
import math
import os
import shutil
import sys

from PIL import Image

# Add parent dir so we can import sibling modules
sys.path.insert(0, os.path.dirname(__file__))

from pixel_utils import (
    create_sprite, copy_frame, glow_circle, tint, desaturate,
    white_flash, scatter_pixels,
)
from config import (
    ASSET_DIR,
    TOWER_TYPES, TOWER_TIERS, TOWER_MECHANICS, ENEMY_TYPES,
    TOWER_SPRITE_SIZE, ENEMY_SPRITE_SIZE, BOSS_SPRITE_SIZE,
    ENEMY_SPAWNED_SIZE,
    TOWER_IDLE_FRAMES, TOWER_ATTACK_FRAMES, TOWER_PLACEMENT_FRAMES,
    TOWER_DESTRUCTION_FRAMES, TOWER_POWERDOWN_FRAMES,
    ENEMY_MOVE_FRAMES, ENEMY_DEATH_FRAMES, ENEMY_SPECIAL_FRAMES,
)
from derive_attack_animations import get_attack_frames

# Previously skipped towers that had old Pillow frames — now empty so ALL
# towers go through the same PixelLab-base derivation pipeline.
PILLOW_TOWERS: set = set()

BOSS_ENEMIES = [e for e in ENEMY_TYPES if e.startswith("boss_")]
SPAWNED_ENEMIES = ["mini_yeast", "tiny_spore", "pox_node", "cordyceps_sporeling"]

TIER_PREFIXES = ["base", "tier2", "path_a", "path_b", "path_c"]

# ---------------------------------------------------------------------------
# Color extraction
# ---------------------------------------------------------------------------

def extract_glow_color(img):
    """Extract brightest non-transparent color from image, return with alpha=100."""
    pixels = img.load()
    brightest = (0, 0, 0, 100)
    max_brightness = 0
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = pixels[x, y]
            if a > 128:
                brightness = r + g + b
                if brightness > max_brightness:
                    max_brightness = brightness
                    brightest = (r, g, b, 100)
    return brightest


# ---------------------------------------------------------------------------
# Tower animation derivation
# ---------------------------------------------------------------------------


def make_idle_pulse(base_img, frame_count, glow_color):
    """Generate idle frames by pulsing a glow effect."""
    cx = base_img.width // 2
    cy = base_img.height // 2
    frames = []
    for i in range(frame_count):
        frame = copy_frame(base_img)
        phase = (i / frame_count) * 2 * math.pi
        intensity = 0.5 + 0.5 * math.sin(phase)
        alpha = int(glow_color[3] * intensity)
        gc = (glow_color[0], glow_color[1], glow_color[2], alpha)
        glow_circle(frame, cx, cy - 2, 10, gc)
        frames.append(frame)
    return frames


def make_placement_frames(base_img, frame_count):
    """Generate placement animation: scale up with white flash at peak."""
    frames = []
    peak_frame = frame_count // 2
    for i in range(frame_count):
        frac = (i + 1) / frame_count
        new_w = max(1, int(base_img.width * frac))
        new_h = max(1, int(base_img.height * frac))
        scaled = base_img.resize((new_w, new_h), Image.NEAREST)
        frame = create_sprite(base_img.width, base_img.height)
        ox = (base_img.width - new_w) // 2
        oy = (base_img.height - new_h) // 2
        frame.paste(scaled, (ox, oy), scaled)
        # White flash peaks at middle frame then fades
        dist_from_peak = abs(i - peak_frame) / max(1, frame_count - 1)
        flash_intensity = max(0.0, 0.35 * (1.0 - dist_from_peak * 2))
        if flash_intensity > 0:
            frame = white_flash(frame, flash_intensity)
        frames.append(frame)
    return frames


def make_destruction_frames(base_img, frame_count):
    """Generate destruction: white flash then velocity-based pixel scatter."""
    frames = []
    for i in range(frame_count):
        frac = i / max(1, frame_count - 1)
        if frac < 0.3:
            # White flash phase
            frame = white_flash(base_img, frac * 2)
        else:
            # Velocity-based pixel scatter outward from center
            scatter_frac = (frac - 0.3) / 0.7
            frame = scatter_pixels(base_img, scatter_frac,
                                   seed=42 + i, fade=True)
        frames.append(frame)
    return frames


def make_powerdown_frames(base_img, frame_count):
    """Generate power-down: desaturate to grey."""
    frames = []
    for i in range(frame_count):
        frac = (i + 1) / frame_count
        frame = desaturate(base_img, frac * 0.8)
        frames.append(frame)
    return frames


def _has_pixellab_anim(tower_dir, tier_prefix, anim_name):
    """Check if PixelLab-sourced frames exist for this animation.

    PixelLab frames are identified by the presence of a {tier}_base.png file
    (created by integrate_characters.py) and existing animation frames that
    were written before the most recent derive_animations run.
    """
    base_sprite = os.path.join(tower_dir, f"{tier_prefix}_base.png")
    if not os.path.exists(base_sprite):
        return False
    # Check if actual animation frames exist
    frame_0 = os.path.join(tower_dir, f"{tier_prefix}_{anim_name}_0.png")
    if not os.path.exists(frame_0):
        return False
    # If base sprite exists and is older than or same age as animation frames,
    # the animation frames came from PixelLab integration
    base_mtime = os.path.getmtime(base_sprite)
    frame_mtime = os.path.getmtime(frame_0)
    return frame_mtime <= base_mtime + 1.0  # 1s tolerance


def process_tower_tier(tower_dir, tier_prefix, dry_run, force=False,
                       tower_name=""):
    """Derive animation frames for a single tower tier.

    Preserves PixelLab-sourced idle/attack frames when they exist, only
    generating procedural frames for animations PixelLab didn't provide.
    Uses {tier}_base.png (original PixelLab base) as the source image when
    available, falling back to {tier}_idle_0.png.
    """
    # Prefer the original PixelLab base sprite as procedural source
    base_path = os.path.join(tower_dir, f"{tier_prefix}_base.png")
    if not os.path.exists(base_path):
        base_path = os.path.join(tower_dir, f"{tier_prefix}_idle_0.png")
    if not os.path.exists(base_path):
        return 0

    # Determine which animations need generation
    # PixelLab-sourced idle/attack frames are preserved unless --force is used
    has_pixellab_idle = _has_pixellab_anim(tower_dir, tier_prefix, "idle")
    has_pixellab_attack = _has_pixellab_anim(tower_dir, tier_prefix, "attack")

    # Skip entirely if all procedural animations already exist (unless --force)
    placement_0 = os.path.join(tower_dir, f"{tier_prefix}_placement_0.png")
    if os.path.exists(placement_0) and not force:
        return 0

    if dry_run:
        mechanic = TOWER_MECHANICS.get(tower_name, "PASSIVE_AOE")
        skip = []
        if has_pixellab_idle:
            skip.append("idle")
        if has_pixellab_attack:
            skip.append("attack")
        skip_str = f" (preserving PixelLab: {', '.join(skip)})" if skip else ""
        count = (TOWER_IDLE_FRAMES + TOWER_ATTACK_FRAMES +
                 TOWER_PLACEMENT_FRAMES + TOWER_DESTRUCTION_FRAMES +
                 TOWER_POWERDOWN_FRAMES)
        if has_pixellab_idle:
            count -= TOWER_IDLE_FRAMES
        if has_pixellab_attack:
            count -= TOWER_ATTACK_FRAMES
        print(f"  [dry-run] Would create {count} frames for "
              f"{tier_prefix} (mechanic: {mechanic}){skip_str}")
        return count

    base_img = Image.open(base_path).convert("RGBA")
    glow = extract_glow_color(base_img)
    created = 0

    # Build animation dict — skip PixelLab-sourced animations
    anims = {}

    if not has_pixellab_idle:
        anims["idle"] = make_idle_pulse(base_img, TOWER_IDLE_FRAMES, glow)

    if not has_pixellab_attack:
        mechanic = TOWER_MECHANICS.get(tower_name, "PASSIVE_AOE")
        anims["attack"] = get_attack_frames(
            base_img, mechanic, glow, TOWER_ATTACK_FRAMES)

    # These are always procedurally generated (PixelLab doesn't provide them)
    anims["placement"] = make_placement_frames(base_img, TOWER_PLACEMENT_FRAMES)
    anims["destruction"] = make_destruction_frames(base_img, TOWER_DESTRUCTION_FRAMES)
    anims["power_down"] = make_powerdown_frames(base_img, TOWER_POWERDOWN_FRAMES)

    for anim_name, frames in anims.items():
        for j, frame in enumerate(frames):
            out_path = os.path.join(tower_dir, f"{tier_prefix}_{anim_name}_{j}.png")
            frame.save(out_path, "PNG")
            created += 1

    return created


def process_all_towers(dry_run, force=False):
    """Process animation frames for towers missing them."""
    towers_dir = os.path.join(ASSET_DIR, "towers")
    total = 0

    for tower_name in TOWER_TYPES:
        tower_dir = os.path.join(towers_dir, tower_name)
        if not os.path.isdir(tower_dir):
            print(f"  WARNING: {tower_name} directory missing, skipping")
            continue

        # Check each tier individually — some towers may have most tiers
        # animated but be missing path_c
        tower_count = 0
        for tier in TIER_PREFIXES:
            count = process_tower_tier(tower_dir, tier, dry_run, force,
                                       tower_name=tower_name)
            tower_count += count

        if tower_count > 0:
            print(f"  Processing tower: {tower_name} ({tower_count} frames)")
        total += tower_count

    return total


# ---------------------------------------------------------------------------
# Enemy animation derivation
# ---------------------------------------------------------------------------

def make_move_from_base(base_img, frame_count):
    """Generate move frames from a static base: vertical bob."""
    frames = []
    for i in range(frame_count):
        phase = (i / frame_count) * 2 * math.pi
        bob = int(math.sin(phase) * 1)
        frame = create_sprite(base_img.width, base_img.height)
        # Paste with vertical offset
        frame.paste(base_img, (0, bob), base_img)
        frames.append(frame)
    return frames


def make_death_frames(base_frame, frame_count):
    """Generate death animation: flash, then scatter pixels."""
    import random
    frames = []
    for i in range(frame_count):
        frac = i / max(1, frame_count - 1)
        if frac < 0.2:
            frame = tint(base_frame, (255, 255, 255, 255), frac * 3)
        else:
            frame = base_frame.copy()
            pixels = frame.load()
            fade = 1.0 - (frac - 0.2) / 0.8
            random.seed(100 + i)
            for y in range(frame.height):
                for x in range(frame.width):
                    r, g, b, a = pixels[x, y]
                    if a > 0 and random.random() > fade:
                        pixels[x, y] = (0, 0, 0, 0)
                    elif a > 0:
                        pixels[x, y] = (r, g, b, int(a * fade))
        frames.append(frame)
    return frames


def make_special_frames(base_frame, flash_color, frame_count):
    """Generate special ability frames: color flash + pulse."""
    frames = []
    for i in range(frame_count):
        frac = i / max(1, frame_count - 1)
        intensity = math.sin(frac * math.pi)
        frame = tint(base_frame, flash_color, intensity * 0.5)
        frames.append(frame)
    return frames


def process_enemy(enemy_dir, enemy_name, dry_run, force=False):
    """Derive all animation frames for a single enemy."""
    base_path = os.path.join(enemy_dir, "base.png")
    if not os.path.exists(base_path):
        return 0

    # Skip if animations already exist (unless --force)
    move_0 = os.path.join(enemy_dir, "move_0.png")
    if os.path.exists(move_0) and not force:
        return 0

    total_frames = ENEMY_MOVE_FRAMES + ENEMY_DEATH_FRAMES + ENEMY_SPECIAL_FRAMES
    if dry_run:
        print(f"  [dry-run] Would create {total_frames} frames for {enemy_name}")
        return total_frames

    base_img = Image.open(base_path).convert("RGBA")
    glow = extract_glow_color(base_img)
    flash_color = (glow[0], glow[1], glow[2], 255)
    created = 0

    # Move frames
    move_frames = make_move_from_base(base_img, ENEMY_MOVE_FRAMES)
    for j, frame in enumerate(move_frames):
        frame.save(os.path.join(enemy_dir, f"move_{j}.png"), "PNG")
        created += 1

    # Death frames
    death_frames = make_death_frames(base_img, ENEMY_DEATH_FRAMES)
    for j, frame in enumerate(death_frames):
        frame.save(os.path.join(enemy_dir, f"death_{j}.png"), "PNG")
        created += 1

    # Special frames
    special_frames = make_special_frames(base_img, flash_color, ENEMY_SPECIAL_FRAMES)
    for j, frame in enumerate(special_frames):
        frame.save(os.path.join(enemy_dir, f"special_{j}.png"), "PNG")
        created += 1

    return created


def process_all_enemies(dry_run, force=False):
    """Process animation frames for enemies missing them."""
    enemies_dir = os.path.join(ASSET_DIR, "enemies")
    total = 0

    for enemy_name in ENEMY_TYPES:
        enemy_dir = os.path.join(enemies_dir, enemy_name)
        if not os.path.isdir(enemy_dir):
            continue
        move_0 = os.path.join(enemy_dir, "move_0.png")
        if os.path.exists(move_0) and not force:
            continue

        print(f"  Processing enemy: {enemy_name}")
        count = process_enemy(enemy_dir, enemy_name, dry_run, force)
        total += count

    return total


# ---------------------------------------------------------------------------
# Tile renaming
# ---------------------------------------------------------------------------

TILE_RENAME_MAP = {
    "floor_0_new": "floor",
    "floor_1_new": "floor_alt",
    "path_new": "path",
    "blocked_new": "blocked",
}


def process_tiles(dry_run):
    """Rename _new tiles to final names."""
    tiles_dir = os.path.join(ASSET_DIR, "tiles")
    total = 0

    for ch in range(1, 11):
        for old_suffix, new_suffix in TILE_RENAME_MAP.items():
            src = os.path.join(tiles_dir, f"ch{ch}_{old_suffix}.png")
            dst = os.path.join(tiles_dir, f"ch{ch}_{new_suffix}.png")

            if not os.path.exists(src):
                continue

            if dry_run:
                print(f"  [dry-run] {os.path.basename(src)} -> {os.path.basename(dst)}")
                total += 1
                continue

            # Back up existing file if present
            if os.path.exists(dst):
                backup = dst + ".old"
                shutil.move(dst, backup)

            shutil.move(src, dst)
            total += 1

    return total


# ---------------------------------------------------------------------------
# UI icon downscaling
# ---------------------------------------------------------------------------

UI_ICON_MAP = {
    "icon_coin_new.png": "icon_coin.png",
    "icon_battery_new.png": "icon_battery.png",
    "icon_heart_new.png": "icon_heart.png",
    "icon_star_filled_new.png": "icon_star_filled.png",
    "icon_research_new.png": "icon_research.png",
}

UI_ICON_SIZE = 16


def process_ui_icons(dry_run):
    """Downscale 32x32 PixelLab icons to 16x16 and rename."""
    ui_dir = os.path.join(ASSET_DIR, "ui")
    total = 0

    for src_name, dst_name in UI_ICON_MAP.items():
        src = os.path.join(ui_dir, src_name)
        dst = os.path.join(ui_dir, dst_name)

        if not os.path.exists(src):
            continue

        if dry_run:
            print(f"  [dry-run] {src_name} -> {dst_name} (downscale to {UI_ICON_SIZE}x{UI_ICON_SIZE})")
            total += 1
            continue

        img = Image.open(src).convert("RGBA")
        scaled = img.resize((UI_ICON_SIZE, UI_ICON_SIZE), Image.NEAREST)

        # Back up existing
        if os.path.exists(dst):
            shutil.move(dst, dst + ".old")

        scaled.save(dst, "PNG")
        os.remove(src)
        total += 1

    return total


# ---------------------------------------------------------------------------
# Spawned minion downscaling
# ---------------------------------------------------------------------------

def process_spawned_minions(dry_run):
    """Downscale cordyceps_sporeling from 32x32 to 16x16."""
    enemies_dir = os.path.join(ASSET_DIR, "enemies")
    total = 0

    # Only cordyceps_sporeling needs downscaling (others already have anims)
    name = "cordyceps_sporeling"
    base_path = os.path.join(enemies_dir, name, "base.png")
    if not os.path.exists(base_path):
        return 0

    img = Image.open(base_path).convert("RGBA")
    if img.width == ENEMY_SPAWNED_SIZE and img.height == ENEMY_SPAWNED_SIZE:
        return 0  # Already correct size

    if dry_run:
        print(f"  [dry-run] {name}/base.png: {img.width}x{img.height} -> "
              f"{ENEMY_SPAWNED_SIZE}x{ENEMY_SPAWNED_SIZE}")
        return 1

    scaled = img.resize((ENEMY_SPAWNED_SIZE, ENEMY_SPAWNED_SIZE), Image.NEAREST)
    scaled.save(base_path, "PNG")
    print(f"  Downscaled {name}/base.png to {ENEMY_SPAWNED_SIZE}x{ENEMY_SPAWNED_SIZE}")
    total += 1

    return total


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser(
        description="Derive animation frames from PixelLab base sprites")
    parser.add_argument("--towers", action="store_true",
                        help="Process tower animations")
    parser.add_argument("--enemies", action="store_true",
                        help="Process enemy animations")
    parser.add_argument("--tiles", action="store_true",
                        help="Process tile renaming")
    parser.add_argument("--ui", action="store_true",
                        help="Process UI icon scaling")
    parser.add_argument("--minions", action="store_true",
                        help="Process spawned minion scaling")
    parser.add_argument("--all", action="store_true",
                        help="Process everything")
    parser.add_argument("--dry-run", action="store_true",
                        help="Show what would be done without writing files")
    parser.add_argument("--force", action="store_true",
                        help="Regenerate all frames even if they already exist")
    args = parser.parse_args()

    if args.all:
        args.towers = args.enemies = args.tiles = args.ui = args.minions = True

    if not any([args.towers, args.enemies, args.tiles, args.ui, args.minions]):
        parser.print_help()
        return

    total = 0
    prefix = "[DRY RUN] " if args.dry_run else ""
    if args.force:
        prefix = "[FORCE] " + prefix

    if args.minions:
        print(f"\n{prefix}=== Spawned Minion Downscaling ===")
        count = process_spawned_minions(args.dry_run)
        print(f"  {count} file(s) processed")
        total += count

    if args.enemies:
        print(f"\n{prefix}=== Enemy Animation Derivation ===")
        count = process_all_enemies(args.dry_run, args.force)
        print(f"  {count} frame(s) created")
        total += count

    if args.towers:
        print(f"\n{prefix}=== Tower Animation Derivation ===")
        count = process_all_towers(args.dry_run, args.force)
        print(f"  {count} frame(s) created")
        total += count

    if args.tiles:
        print(f"\n{prefix}=== Tile Renaming ===")
        count = process_tiles(args.dry_run)
        print(f"  {count} file(s) renamed")
        total += count

    if args.ui:
        print(f"\n{prefix}=== UI Icon Processing ===")
        count = process_ui_icons(args.dry_run)
        print(f"  {count} file(s) processed")
        total += count

    print(f"\n{'=' * 40}")
    print(f"Total: {total} files processed")


if __name__ == "__main__":
    main()
