#!/usr/bin/env python3
"""Sprite reference sheet generator for NanoLab TD.

Generates a PNG showing target sprite sizes at actual scale with grid
overlay and damage-type color legend. Useful for artists to verify
proportions before creating final assets.

Usage: python3 tools/asset_pipeline/reference_sheet.py [--output reference_sheet.png]
"""

import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from pixel_utils import (
    create_sprite, put, rect_fill, rect_outline, circle_fill,
    line, apply_outline,
)
from palette import (
    OUTLINE, METAL_HI, METAL_MID, METAL_DK, METAL_SH,
    ENEMY_TIER, STATUS, UI,
)

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))

# Sizes
CELL = 40
TOWER_SZ = 32
ENEMY_REGULAR_SZ = 32
ENEMY_BOSS_SZ = 48
ENEMY_SPAWNED_SZ = 16
PROJECTILE_SZ = 8
TILE_SZ = 40

# Canvas layout
CANVAS_W = 480
CANVAS_H = 360
MARGIN = 16
LABEL_H = 12

# Colors
BG = (20, 22, 28, 255)
GRID_COLOR = (50, 55, 65, 255)
LABEL_COLOR = (180, 180, 200, 255)
WHITE = (255, 255, 255, 255)

# Damage type color coding
DAMAGE_COLORS = {
    "Heat": (255, 140, 50, 255),
    "Chemical": (80, 220, 80, 255),
    "Cold": (120, 200, 255, 255),
    "Light": (180, 100, 255, 255),
    "Physical": (180, 180, 190, 255),
    "Bio": (255, 120, 180, 255),
    "None": (220, 200, 80, 255),
}


def draw_text_placeholder(img, x, y, text, color=LABEL_COLOR):
    """Draw a simple text label as a colored bar (no font rendering).

    Since we avoid font dependencies, labels are represented as
    colored marker bars with width proportional to text length.
    """
    bar_w = min(len(text) * 4, CANVAS_W - x - 4)
    for px in range(x, x + bar_w):
        put(img, px, y, color)
        put(img, px, y + 1, color)


def draw_grid_cell(img, x, y, label_color=GRID_COLOR):
    """Draw a 40x40 grid cell outline."""
    rect_outline(img, x, y, CELL, CELL, label_color)


def draw_sample_tower(img, x, y):
    """Draw a placeholder 32x32 tower in a 40x40 cell."""
    # Cell outline
    draw_grid_cell(img, x, y)
    # Tower body centered in cell
    tx = x + (CELL - TOWER_SZ) // 2
    ty = y + (CELL - TOWER_SZ) // 2
    rect_fill(img, tx, ty, TOWER_SZ, TOWER_SZ, METAL_MID)
    rect_outline(img, tx, ty, TOWER_SZ, TOWER_SZ, OUTLINE)
    # Highlight
    for px in range(tx + 1, tx + TOWER_SZ - 1):
        put(img, px, ty + 1, METAL_HI)
    for py in range(ty + 1, ty + TOWER_SZ - 1):
        put(img, tx + 1, py, METAL_HI)
    # Shadow
    for px in range(tx + 1, tx + TOWER_SZ - 1):
        put(img, px, ty + TOWER_SZ - 2, METAL_DK)
    for py in range(ty + 1, ty + TOWER_SZ - 1):
        put(img, tx + TOWER_SZ - 2, py, METAL_DK)
    # Center detail
    circle_fill(img, tx + 16, ty + 16, 6, METAL_SH)
    circle_fill(img, tx + 16, ty + 16, 4, METAL_HI)


def draw_sample_enemy(img, x, y, size, tier_color):
    """Draw a placeholder enemy of given size."""
    colors = tier_color
    rect_fill(img, x, y, size, size, colors["mid"])
    rect_outline(img, x, y, size, size, OUTLINE)
    # Eyes
    eye_y = y + size // 3
    eye_offset = size // 4
    cx = x + size // 2
    put(img, cx - eye_offset, eye_y, WHITE)
    put(img, cx + eye_offset, eye_y, WHITE)
    # Body detail
    if size >= 32:
        circle_fill(img, cx, y + size * 2 // 3, size // 6, colors["dk"])


def draw_sample_projectile(img, x, y):
    """Draw a placeholder 8x8 projectile."""
    rect_fill(img, x, y, PROJECTILE_SZ, PROJECTILE_SZ, (255, 200, 80, 255))
    rect_outline(img, x, y, PROJECTILE_SZ, PROJECTILE_SZ, OUTLINE)
    put(img, x + 3, y + 3, WHITE)
    put(img, x + 4, y + 3, WHITE)
    put(img, x + 3, y + 4, WHITE)
    put(img, x + 4, y + 4, WHITE)


def draw_sample_tile(img, x, y):
    """Draw a placeholder 40x40 tile."""
    rect_fill(img, x, y, TILE_SZ, TILE_SZ, (35, 38, 48, 255))
    rect_outline(img, x, y, TILE_SZ, TILE_SZ, GRID_COLOR)
    # Floor detail dots
    for dx in range(4, TILE_SZ - 4, 8):
        for dy in range(4, TILE_SZ - 4, 8):
            put(img, x + dx, y + dy, (42, 46, 56, 255))


def draw_color_swatch(img, x, y, color, size=10):
    """Draw a small color swatch."""
    rect_fill(img, x, y, size, size, color)
    rect_outline(img, x, y, size, size, OUTLINE)


def generate_reference_sheet():
    """Generate the reference sheet PNG."""
    img = create_sprite(CANVAS_W, CANVAS_H)
    rect_fill(img, 0, 0, CANVAS_W, CANVAS_H, BG)

    # --- Section 1: Size comparison (top area) ---
    section_y = MARGIN

    # Label bar for "Size Comparison"
    draw_text_placeholder(img, MARGIN, section_y, "SIZE COMPARISON", WHITE)
    section_y += LABEL_H + 4

    # Draw grid overlay (3 cells wide for context)
    grid_x = MARGIN
    grid_y = section_y
    for col in range(3):
        for row in range(2):
            draw_grid_cell(
                img,
                grid_x + col * CELL,
                grid_y + row * CELL,
            )

    # Spawned enemy (16x16) - in first cell
    sx = grid_x + (CELL - ENEMY_SPAWNED_SZ) // 2
    sy = grid_y + (CELL - ENEMY_SPAWNED_SZ) // 2
    draw_sample_enemy(img, sx, sy, ENEMY_SPAWNED_SZ, ENEMY_TIER[1])
    draw_text_placeholder(
        img, grid_x, grid_y + CELL + 2, "16x16 spawned", LABEL_COLOR
    )

    # Regular enemy (32x32) - in second cell
    rx = grid_x + CELL + (CELL - ENEMY_REGULAR_SZ) // 2
    ry = grid_y + (CELL - ENEMY_REGULAR_SZ) // 2
    draw_sample_enemy(img, rx, ry, ENEMY_REGULAR_SZ, ENEMY_TIER[3])
    draw_text_placeholder(
        img, grid_x + CELL, grid_y + CELL + 2, "32x32 regular", LABEL_COLOR
    )

    # Boss enemy (48x48) - spanning into third cell area
    bx = grid_x + 2 * CELL + (CELL - ENEMY_BOSS_SZ) // 2
    by = grid_y + (CELL - ENEMY_BOSS_SZ) // 2
    draw_sample_enemy(img, bx, by, ENEMY_BOSS_SZ, ENEMY_TIER[5])
    draw_text_placeholder(
        img, grid_x + 2 * CELL, grid_y + CELL + 2, "48x48 boss", LABEL_COLOR
    )

    # Tower (32x32 in 40x40 cell) - second row, first cell
    draw_sample_tower(img, grid_x, grid_y + CELL)
    draw_text_placeholder(
        img, grid_x, grid_y + 2 * CELL + 2, "32x32 tower", LABEL_COLOR
    )

    # Tile (40x40) - second row, second cell
    draw_sample_tile(img, grid_x + CELL, grid_y + CELL)
    draw_text_placeholder(
        img, grid_x + CELL, grid_y + 2 * CELL + 2, "40x40 tile", LABEL_COLOR
    )

    # Projectile (8x8) - second row, third cell area
    px_x = grid_x + 2 * CELL + (CELL - PROJECTILE_SZ) // 2
    px_y = grid_y + CELL + (CELL - PROJECTILE_SZ) // 2
    draw_sample_projectile(img, px_x, px_y)
    draw_text_placeholder(
        img, grid_x + 2 * CELL, grid_y + 2 * CELL + 2,
        "8x8 projectile", LABEL_COLOR
    )

    # --- Section 2: Damage type color legend (right side) ---
    legend_x = MARGIN + 3 * CELL + 24
    legend_y = MARGIN

    draw_text_placeholder(img, legend_x, legend_y, "DAMAGE TYPES", WHITE)
    legend_y += LABEL_H + 6

    for name, color in DAMAGE_COLORS.items():
        draw_color_swatch(img, legend_x, legend_y, color, 10)
        draw_text_placeholder(
            img, legend_x + 14, legend_y + 1, name, LABEL_COLOR
        )
        legend_y += 14

    # --- Section 3: Enemy tier colors (below damage types) ---
    legend_y += 8
    draw_text_placeholder(img, legend_x, legend_y, "ENEMY TIERS", WHITE)
    legend_y += LABEL_H + 6

    tier_names = ["Tier 1", "Tier 2", "Tier 3", "Tier 4", "Tier 5"]
    for i, name in enumerate(tier_names):
        tier_data = ENEMY_TIER[i + 1]
        draw_color_swatch(img, legend_x, legend_y, tier_data["mid"], 10)
        draw_text_placeholder(
            img, legend_x + 14, legend_y + 1, name, LABEL_COLOR
        )
        legend_y += 14

    # --- Section 4: Grid scale reference (bottom) ---
    scale_y = MARGIN + 2 * CELL + LABEL_H + 24
    draw_text_placeholder(
        img, MARGIN, scale_y, "GRID SCALE (40px cells)", WHITE
    )
    scale_y += LABEL_H + 4

    # Draw a 5-cell wide ruler
    for i in range(5):
        cx = MARGIN + i * CELL
        draw_grid_cell(img, cx, scale_y)
        # Cell number indicator
        dot_x = cx + CELL // 2
        dot_y = scale_y + CELL // 2
        circle_fill(img, dot_x, dot_y, 2, LABEL_COLOR)

    # Ruler markings
    ruler_y = scale_y + CELL + 4
    line(img, MARGIN, ruler_y, MARGIN + 5 * CELL, ruler_y, LABEL_COLOR)
    # Tick marks
    for i in range(6):
        tx = MARGIN + i * CELL
        line(img, tx, ruler_y - 3, tx, ruler_y + 3, LABEL_COLOR)

    # --- Section 5: Status effect colors (bottom right) ---
    status_x = legend_x
    status_y = scale_y
    draw_text_placeholder(img, status_x, status_y, "STATUS EFFECTS", WHITE)
    status_y += LABEL_H + 6

    for name, color in STATUS.items():
        draw_color_swatch(img, status_x, status_y, color, 10)
        draw_text_placeholder(
            img, status_x + 14, status_y + 1, name, LABEL_COLOR
        )
        status_y += 14

    return img


def main():
    parser = argparse.ArgumentParser(
        description="Generate sprite reference sheet"
    )
    parser.add_argument(
        "--output", type=str,
        default=os.path.join(PROJECT_ROOT, "tools", "asset_pipeline",
                             "reference_sheet.png"),
        help="Output PNG path"
    )
    args = parser.parse_args()

    img = generate_reference_sheet()
    os.makedirs(os.path.dirname(args.output), exist_ok=True)
    img.save(args.output, "PNG")
    print(f"Reference sheet saved to: {args.output}")
    print(f"  Canvas: {CANVAS_W}x{CANVAS_H}")
    print(f"  Shows: 16x16 spawned, 32x32 enemy/tower, 48x48 boss, "
          f"8x8 projectile, 40x40 tile")
    print(f"  Includes: damage type legend, enemy tier colors, "
          f"status effects, grid scale ruler")


if __name__ == "__main__":
    main()
