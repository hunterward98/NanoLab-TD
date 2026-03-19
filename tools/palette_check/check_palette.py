#!/usr/bin/env python3
"""Palette verification tool for NanoLab TD.

Scans all PNGs in assets/sprites/ and verifies the project stays within
the 96-color palette cap. Reports per-file color counts and suggests
color merges for near-duplicate colors.

Usage: python3 tools/palette_check/check_palette.py [--max-colors 96] [--threshold 16]
"""

import argparse
import glob
import math
import os
import sys

from PIL import Image


PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SPRITES_DIR = os.path.join(PROJECT_ROOT, "assets", "sprites")


def extract_palette(image_path):
    """Extract unique RGB tuples from an image, ignoring transparent pixels.

    Returns a set of (R, G, B) tuples.
    """
    img = Image.open(image_path).convert("RGBA")
    pixels = img.load()
    colors = set()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = pixels[x, y]
            if a > 0:
                colors.add((r, g, b))
    return colors


def color_distance(c1, c2):
    """Euclidean distance between two RGB tuples."""
    return math.sqrt(sum((a - b) ** 2 for a, b in zip(c1, c2)))


def find_merge_candidates(colors, threshold=16):
    """Find pairs of colors within Euclidean distance < threshold.

    Returns a list of (color_a, color_b, distance) sorted by distance.
    """
    color_list = sorted(colors)
    candidates = []
    for i in range(len(color_list)):
        for j in range(i + 1, len(color_list)):
            dist = color_distance(color_list[i], color_list[j])
            if dist < threshold:
                candidates.append((color_list[i], color_list[j], dist))
    candidates.sort(key=lambda x: x[2])
    return candidates


def check_project_palette(sprites_dir, max_colors=96, threshold=16):
    """Scan all PNGs and report palette usage.

    Returns (passed: bool, report: str).
    """
    all_colors = set()
    file_reports = []
    png_files = sorted(glob.glob(os.path.join(sprites_dir, "**", "*.png"),
                                 recursive=True))

    if not png_files:
        return False, f"No PNG files found in {sprites_dir}"

    over_limit_files = []
    for png_path in png_files:
        rel_path = os.path.relpath(png_path, sprites_dir)
        try:
            colors = extract_palette(png_path)
        except Exception as e:
            file_reports.append(f"  ERROR  {rel_path}: {e}")
            continue

        count = len(colors)
        all_colors.update(colors)
        file_reports.append(f"  {count:3d} colors  {rel_path}")
        if count > max_colors:
            over_limit_files.append((rel_path, count))

    total = len(all_colors)
    passed = total <= max_colors

    lines = []
    lines.append("=" * 60)
    lines.append("  NanoLab TD — Palette Verification Report")
    lines.append("=" * 60)
    lines.append("")
    lines.append(f"Sprites directory: {sprites_dir}")
    lines.append(f"PNG files scanned: {len(png_files)}")
    lines.append(f"Total unique colors: {total}")
    lines.append(f"Palette cap: {max_colors}")
    lines.append(f"Status: {'PASS' if passed else 'FAIL'}")
    lines.append("")

    if over_limit_files:
        lines.append("--- Files exceeding palette cap individually ---")
        for rel, count in over_limit_files:
            lines.append(f"  {count} colors: {rel}")
        lines.append("")

    lines.append("--- Per-file color counts ---")
    lines.extend(file_reports)
    lines.append("")

    if not passed:
        lines.append(f"--- Merge suggestions (distance < {threshold}) ---")
        candidates = find_merge_candidates(all_colors, threshold)
        if candidates:
            shown = min(len(candidates), 30)
            for c1, c2, dist in candidates[:shown]:
                hex1 = "#{:02x}{:02x}{:02x}".format(*c1)
                hex2 = "#{:02x}{:02x}{:02x}".format(*c2)
                lines.append(f"  {hex1} <-> {hex2}  dist={dist:.1f}")
            if len(candidates) > shown:
                lines.append(f"  ... and {len(candidates) - shown} more pairs")
        else:
            lines.append("  No near-duplicate colors found.")
        lines.append("")
        lines.append(
            f"Merging {total - max_colors} colors needed to meet the cap."
        )
    else:
        lines.append(f"Palette is within limits ({total}/{max_colors}).")
        candidates = find_merge_candidates(all_colors, threshold)
        if candidates:
            lines.append("")
            lines.append(
                f"Note: {len(candidates)} color pair(s) within distance "
                f"{threshold} could be consolidated for a tighter palette."
            )

    report = "\n".join(lines)
    return passed, report


def main():
    parser = argparse.ArgumentParser(
        description="Verify project sprite palette stays within color cap"
    )
    parser.add_argument(
        "--max-colors", type=int, default=96,
        help="Maximum allowed unique colors (default: 96)"
    )
    parser.add_argument(
        "--threshold", type=float, default=16.0,
        help="Euclidean distance threshold for merge suggestions (default: 16)"
    )
    parser.add_argument(
        "--sprites-dir", type=str, default=SPRITES_DIR,
        help="Path to sprites directory"
    )
    args = parser.parse_args()

    passed, report = check_project_palette(
        args.sprites_dir, args.max_colors, args.threshold
    )
    print(report)
    sys.exit(0 if passed else 1)


if __name__ == "__main__":
    main()
