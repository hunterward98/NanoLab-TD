"""Download and process PixelLab tilesets into game tile assets.

Reads tileset metadata JSON + PNG sprite sheets, extracts the base tiles
(floor and path), and saves them as 40x40 PNGs for each chapter.

Usage:
    python3 tools/asset_pipeline/download_tilesets.py ch1_metadata.json ch1_image.png [ch2_metadata.json ch2_image.png ...]

Or process all chapters from a directory:
    python3 tools/asset_pipeline/download_tilesets.py --dir tools/asset_pipeline/tilesets/
"""

import argparse
import json
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from config import ASSET_DIR, CELL_SIZE

TILES_DIR = os.path.join(ASSET_DIR, "tiles")


def extract_base_tiles(metadata_path, image_path, chapter_num):
    """Extract floor and path base tiles from a PixelLab tileset."""
    with open(metadata_path) as f:
        metadata = json.load(f)

    sprite_sheet = Image.open(image_path).convert("RGBA")

    tile_data = metadata["tileset_data"]
    tile_size = tile_data["tile_size"]["width"]
    tiles = tile_data["tiles"]

    floor_tile = None  # All corners = lower
    path_tile = None   # All corners = upper

    for tile in tiles:
        corners = tile["corners"]
        bbox = tile["bounding_box"]
        x, y, w, h = bbox["x"], bbox["y"], bbox["width"], bbox["height"]
        tile_img = sprite_sheet.crop((x, y, x + w, y + h))

        corner_values = [corners["NW"], corners["NE"], corners["SW"], corners["SE"]]

        if all(c == "lower" for c in corner_values):
            floor_tile = tile_img
        elif all(c == "upper" for c in corner_values):
            path_tile = tile_img

    if not floor_tile:
        print(f"  WARNING: No floor base tile found for ch{chapter_num}")
        return 0
    if not path_tile:
        print(f"  WARNING: No path base tile found for ch{chapter_num}")
        return 0

    os.makedirs(TILES_DIR, exist_ok=True)
    saved = 0

    # Scale to CELL_SIZE (40x40) from PixelLab size (32x32)
    floor_scaled = floor_tile.resize((CELL_SIZE, CELL_SIZE), Image.NEAREST)
    path_scaled = path_tile.resize((CELL_SIZE, CELL_SIZE), Image.NEAREST)

    # Save floor and floor_alt (floor_alt is same tile, slightly darkened)
    floor_path = os.path.join(TILES_DIR, f"ch{chapter_num}_floor.png")
    floor_scaled.save(floor_path, "PNG")
    saved += 1
    print(f"  Saved {floor_path}")

    # Create floor_alt by slightly adjusting brightness
    floor_alt = _adjust_brightness(floor_scaled, 0.92)
    floor_alt_path = os.path.join(TILES_DIR, f"ch{chapter_num}_floor_alt.png")
    floor_alt.save(floor_alt_path, "PNG")
    saved += 1
    print(f"  Saved {floor_alt_path}")

    path_out = os.path.join(TILES_DIR, f"ch{chapter_num}_path.png")
    path_scaled.save(path_out, "PNG")
    saved += 1
    print(f"  Saved {path_out}")

    # Also extract transition tiles for path edges (optional, for future use)
    _extract_transition_tiles(tiles, sprite_sheet, tile_size, chapter_num)

    return saved


def _adjust_brightness(img, factor):
    """Adjust pixel brightness by a factor (< 1.0 = darker)."""
    result = img.copy()
    pixels = result.load()
    for y in range(result.height):
        for x in range(result.width):
            r, g, b, a = pixels[x, y]
            if a > 0:
                pixels[x, y] = (
                    max(0, int(r * factor)),
                    max(0, int(g * factor)),
                    max(0, int(b * factor)),
                    a,
                )
    return result


def _extract_transition_tiles(tiles, sprite_sheet, tile_size, chapter_num):
    """Extract and save path edge transition tiles for future Wang auto-tiling."""
    trans_dir = os.path.join(TILES_DIR, f"ch{chapter_num}_transitions")
    os.makedirs(trans_dir, exist_ok=True)

    for tile in tiles:
        corners = tile["corners"]
        bbox = tile["bounding_box"]
        x, y, w, h = bbox["x"], bbox["y"], bbox["width"], bbox["height"]

        nw = 1 if corners["NW"] == "upper" else 0
        ne = 1 if corners["NE"] == "upper" else 0
        sw = 1 if corners["SW"] == "upper" else 0
        se = 1 if corners["SE"] == "upper" else 0
        wang_idx = nw * 8 + ne * 4 + sw * 2 + se

        tile_img = sprite_sheet.crop((x, y, x + w, y + h))
        scaled = tile_img.resize((CELL_SIZE, CELL_SIZE), Image.NEAREST)

        out_path = os.path.join(trans_dir, f"wang_{wang_idx:02d}.png")
        scaled.save(out_path, "PNG")


def main():
    parser = argparse.ArgumentParser(
        description="Download and process PixelLab tilesets")
    parser.add_argument("files", nargs="*",
                        help="Pairs of metadata.json and image.png files")
    parser.add_argument("--dir", type=str, default=None,
                        help="Directory containing ch{N}_metadata.json and ch{N}_image.png")
    args = parser.parse_args()

    pairs = []

    if args.dir:
        for ch in range(1, 11):
            meta = os.path.join(args.dir, f"ch{ch}_metadata.json")
            img = os.path.join(args.dir, f"ch{ch}_image.png")
            if os.path.exists(meta) and os.path.exists(img):
                pairs.append((meta, img, ch))
    else:
        # Parse file pairs from positional args
        i = 0
        ch = 1
        while i + 1 < len(args.files):
            pairs.append((args.files[i], args.files[i + 1], ch))
            i += 2
            ch += 1

    if not pairs:
        print("No tileset files found. Provide JSON/PNG pairs or use --dir.")
        parser.print_help()
        return

    total = 0
    for meta_path, img_path, chapter in pairs:
        print(f"\nProcessing Chapter {chapter}:")
        count = extract_base_tiles(meta_path, img_path, chapter)
        total += count

    print(f"\n{'=' * 40}")
    print(f"Total: {total} tiles saved to {TILES_DIR}")


if __name__ == "__main__":
    main()
