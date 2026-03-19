"""Palette verification tool for NanoLab TD sprites.

Scans all PNG files under assets/sprites/ and reports:
- Total unique colors across the project
- Per-file color counts
- Files exceeding the 96-color budget
- Colors not present in the master palette (palette.py)

Usage:
    python3 tools/asset_pipeline/palette_checker.py [--fix] [--verbose]

Requires: pip3 install Pillow
"""

import argparse
import glob
import os
import sys
from collections import Counter

try:
    from PIL import Image
except ImportError:
    print("ERROR: Pillow is required. Install with: pip3 install Pillow")
    sys.exit(1)

# Import palette definitions
sys.path.insert(0, os.path.dirname(__file__))
import palette as pal
import config


MAX_COLORS = 96


def _collect_palette_colors() -> set[tuple[int, int, int]]:
    """Extract all RGB colors defined in palette.py."""
    colors: set[tuple[int, int, int]] = set()

    def _add(rgba_tuple):
        if len(rgba_tuple) >= 3:
            colors.add((rgba_tuple[0], rgba_tuple[1], rgba_tuple[2]))

    # Tower palettes
    for tower_pal in pal.TOWER.values():
        for val in tower_pal.values():
            _add(val)

    # Enemy tier palettes
    for tier_pal in pal.ENEMY_TIER.values():
        for val in tier_pal.values():
            _add(val)

    # Enemy accents
    for val in pal.ENEMY_ACCENT.values():
        _add(val)

    # UI, Tile, Chapter tile, Status, Structural
    for group in [pal.UI, pal.TILE, pal.STATUS]:
        for val in group.values():
            _add(val)
    for ch_pal in pal.CHAPTER_TILE.values():
        for val in ch_pal.values():
            _add(val)

    for attr in ["OUTLINE", "OUTLINE_LIGHT", "METAL_HI", "METAL_MID",
                 "METAL_DK", "METAL_SH", "GLASS_HI", "GLASS_MID",
                 "TRANSPARENT"]:
        if hasattr(pal, attr):
            val = getattr(pal, attr)
            if isinstance(val, tuple) and len(val) >= 3:
                _add(val)

    return colors


def extract_colors(image_path: str) -> set[tuple[int, int, int]]:
    """Extract unique opaque RGB colors from an image."""
    img = Image.open(image_path).convert("RGBA")
    pixels = list(img.getdata())
    colors: set[tuple[int, int, int]] = set()
    for r, g, b, a in pixels:
        if a > 0:
            colors.add((r, g, b))
    return colors


def color_distance(c1: tuple, c2: tuple) -> float:
    """Euclidean distance in RGB space."""
    return ((c1[0] - c2[0]) ** 2 + (c1[1] - c2[1]) ** 2 +
            (c1[2] - c2[2]) ** 2) ** 0.5


def nearest_palette_color(color: tuple, palette_colors: list[tuple]) -> tuple:
    """Find the nearest palette color by Euclidean distance."""
    best = palette_colors[0]
    best_dist = color_distance(color, best)
    for pc in palette_colors[1:]:
        d = color_distance(color, pc)
        if d < best_dist:
            best_dist = d
            best = pc
    return best


def check_sprites(sprites_dir: str, verbose: bool = False) -> dict:
    """Check all PNGs in sprites_dir against palette constraints."""
    master_palette = _collect_palette_colors()
    all_colors: set[tuple[int, int, int]] = set()
    file_reports: list[dict] = []
    off_palette: Counter = Counter()

    pngs = sorted(glob.glob(os.path.join(sprites_dir, "**", "*.png"),
                            recursive=True))
    if not pngs:
        print(f"No PNG files found in {sprites_dir}")
        return {"total_colors": 0, "files": []}

    for png_path in pngs:
        colors = extract_colors(png_path)
        all_colors.update(colors)
        rel = os.path.relpath(png_path, sprites_dir)
        extras = colors - master_palette
        for c in extras:
            off_palette[c] += 1

        report = {
            "file": rel,
            "colors": len(colors),
            "off_palette": len(extras),
        }
        file_reports.append(report)

        if verbose and extras:
            print(f"  {rel}: {len(colors)} colors, "
                  f"{len(extras)} off-palette")

    return {
        "total_colors": len(all_colors),
        "palette_colors": len(master_palette),
        "total_files": len(pngs),
        "off_palette_colors": len(all_colors - master_palette),
        "files": file_reports,
    }


def fix_sprites(sprites_dir: str) -> int:
    """Remap off-palette pixels to nearest palette color."""
    master_palette = _collect_palette_colors()
    palette_list = list(master_palette)
    fixed = 0

    pngs = sorted(glob.glob(os.path.join(sprites_dir, "**", "*.png"),
                            recursive=True))
    for png_path in pngs:
        img = Image.open(png_path).convert("RGBA")
        pixels = list(img.getdata())
        changed = False
        new_pixels = []
        for r, g, b, a in pixels:
            if a == 0:
                new_pixels.append((r, g, b, a))
                continue
            if (r, g, b) not in master_palette:
                nr, ng, nb = nearest_palette_color((r, g, b), palette_list)
                new_pixels.append((nr, ng, nb, a))
                changed = True
            else:
                new_pixels.append((r, g, b, a))

        if changed:
            img.putdata(new_pixels)
            img.save(png_path)
            fixed += 1
            print(f"  Fixed: {os.path.relpath(png_path, sprites_dir)}")

    return fixed


def main():
    parser = argparse.ArgumentParser(
        description="Check sprite palette compliance for NanoLab TD")
    parser.add_argument("--fix", action="store_true",
                        help="Remap off-palette colors to nearest match")
    parser.add_argument("--verbose", "-v", action="store_true",
                        help="Show per-file details")
    parser.add_argument("--dir", default=None,
                        help="Sprites directory (default: assets/sprites/)")
    args = parser.parse_args()

    sprites_dir = args.dir or os.path.join(config.PROJECT_ROOT, "assets",
                                           "sprites")
    print(f"Scanning: {sprites_dir}")
    print(f"Max palette: {MAX_COLORS} colors\n")

    result = check_sprites(sprites_dir, verbose=args.verbose)
    total = result["total_colors"]
    pal_count = result["palette_colors"]

    print(f"\nResults:")
    print(f"  Files scanned:     {result['total_files']}")
    print(f"  Palette colors:    {pal_count}")
    print(f"  Total colors used: {total}")
    print(f"  Off-palette:       {result['off_palette_colors']}")

    status = "OK" if total <= MAX_COLORS else "OVER BUDGET"
    print(f"  Status:            {status} ({total}/{MAX_COLORS})")

    if args.fix and result["off_palette_colors"] > 0:
        print(f"\nFixing off-palette colors...")
        fixed = fix_sprites(sprites_dir)
        print(f"Fixed {fixed} files.")

    return 0 if total <= MAX_COLORS else 1


if __name__ == "__main__":
    sys.exit(main())
