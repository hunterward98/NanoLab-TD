#!/usr/bin/env python3
"""Level generator for NanoLab TD.

Generates complete level definitions including grid layout, paths,
blocked cells, and waves. Output matches the format used by level_db.gd.
"""

import argparse
import json
import math
import random
import sys
from typing import List, Tuple, Dict, Any

from generate_waves import generate_waves, waves_to_gdscript

# Grid dimensions
GRID_W = 26
GRID_H = 17

# Chapter metadata
CHAPTER_NAMES = {
    1: "Orientation",
    2: "Escalation",
    3: "Arms Race",
    4: "Critical Mass",
    5: "Containment Breach",
    6: "Pandemic Protocol",
    7: "Dark Research",
    8: "Frozen Archive",
    9: "Final Containment",
    10: "Ground Zero",
}

LEVEL_NAMES = {
    1: [
        "First Contact", "Petri Dish", "Dust Storm", "Culture Medium",
        "Allergen Alert", "Bacterial Basics", "Spore Cloud", "Mixed Culture",
        "Contamination", "Orientation Exam",
    ],
    2: [
        "Viral Load", "Salmonella Surge", "Chain Reaction", "Fungal Bloom",
        "Spinning Wheels", "Gut Flora", "Double Helix", "Pathogen Parade",
        "Resistance Rising", "Escalation Exam",
    ],
    3: [
        "Superbug Preview", "Deep Infection", "Tropical Storm",
        "Worm Warning", "Acid Reflux", "Multi-Front", "Resistant Strain",
        "Parasite Wave", "Antibiotic Crisis", "Arms Race Exam",
    ],
    4: [
        "Critical Entry", "Mass Infection", "Compound Threat",
        "Pressure Point", "Overload", "Cascade Failure", "Chain Break",
        "Tipping Point", "System Shock", "Critical Mass Exam",
    ],
    5: [
        "Breach Alpha", "Viral Escape", "Containment Fail",
        "Outbreak Zone", "Emergency Protocol", "Quarantine Line",
        "Last Defense", "Overrun", "Breach Omega", "Containment Exam",
    ],
    6: [
        "Patient Zero", "Spread Vector", "Pandemic Dawn",
        "Global Alert", "Mutation Rate", "Vaccine Race",
        "Herd Immunity", "Variant Surge", "Final Wave", "Pandemic Exam",
    ],
    7: [
        "Dark Lab", "Forbidden Research", "Gene Splice",
        "Bio Weapon", "Chimera", "Neural Parasite",
        "Spore Bomb", "Toxic Legacy", "Dark Harvest", "Dark Research Exam",
    ],
    8: [
        "Frozen Vault", "Thaw Protocol", "Ice Core Sample",
        "Permafrost Break", "Ancient Strain", "Cryo Failure",
        "Deep Freeze", "Glacial Melt", "Archive Breach", "Frozen Archive Exam",
    ],
    9: [
        "Final Barrier", "Containment Ring", "Inner Sanctum",
        "Lockdown Alpha", "Core Meltdown", "Last Stand",
        "Omega Protocol", "Total War", "Extinction Event", "Final Exam",
    ],
    10: [
        "Ground Zero Alpha", "Epicenter", "Blast Radius",
        "Fallout Zone", "Dead Zone", "Scorched Earth",
        "Point of No Return", "Armageddon", "Omega Dawn", "Patient Zero",
    ],
}


def calc_starting_gold(chapter: int, level: int) -> int:
    """Calculate starting gold for a level."""
    # 200 at ch1-lv1, scaling to ~500 at ch10
    base = 200 + (chapter - 1) * 30
    level_bonus = (level - 1) * 5
    return base + level_bonus


def calc_battery_capacity(chapter: int, level: int) -> float:
    """Calculate battery capacity for a level."""
    # 200 at ch1, scaling to 500 at ch10
    base = 200.0 + (chapter - 1) * 30.0
    level_bonus = (level - 1) * 3.0
    return round(base + level_bonus, 1)


def calc_starting_lives(chapter: int, level: int) -> int:
    """Calculate starting lives. Always 20."""
    return 20


def calc_blocked_count(chapter: int, level: int, rng: random.Random) -> int:
    """Calculate number of blocked cells (5-15, scales with chapter)."""
    base = 5 + chapter
    variation = rng.randint(-2, 3)
    return max(5, min(15, base + variation))


def calc_path_count(chapter: int, level: int, rng: random.Random) -> int:
    """Calculate number of paths (1-3)."""
    if chapter <= 2:
        return 1
    if chapter <= 5:
        return rng.choice([1, 1, 2])
    if chapter <= 7:
        return rng.choice([1, 2, 2])
    return rng.choice([2, 2, 3])


def generate_path(
    path_idx: int, num_paths: int, rng: random.Random
) -> List[List[int]]:
    """Generate a single path from left edge to right edge with waypoints.

    Paths enter from the left (x=0) and exit from the right (x=25).
    Waypoints create zig-zag patterns that give players space to build.
    """
    # Divide vertical space among paths to avoid overlap
    y_min = 1
    y_max = GRID_H - 2  # 15
    if num_paths > 1:
        band_h = (y_max - y_min) // num_paths
        band_start = y_min + path_idx * band_h
        band_end = band_start + band_h
    else:
        band_start = y_min
        band_end = y_max

    # Entry and exit y-coordinates
    entry_y = rng.randint(band_start, band_end)
    exit_y = rng.randint(band_start, band_end)

    waypoints = [[0, entry_y]]

    # Generate 2-5 internal waypoints
    num_waypoints = rng.randint(2, 5)
    # Space waypoints evenly across x-axis
    x_positions = []
    step = (GRID_W - 4) / (num_waypoints + 1)
    for i in range(num_waypoints):
        x = int(round(2 + step * (i + 1)))
        x = max(2, min(GRID_W - 3, x))
        x_positions.append(x)

    # Alternate y between high and low within band for zig-zag
    for i, x in enumerate(x_positions):
        if i % 2 == 0:
            y = rng.randint(band_start, min(band_start + 3, band_end))
        else:
            y = rng.randint(max(band_end - 3, band_start), band_end)
        waypoints.append([x, y])

    waypoints.append([GRID_W - 1, exit_y])

    # Ensure no duplicate consecutive x values (would create zero-length segments)
    cleaned = [waypoints[0]]
    for wp in waypoints[1:]:
        if wp[0] != cleaned[-1][0] or wp[1] != cleaned[-1][1]:
            cleaned.append(wp)

    return cleaned


def get_path_cells(path: List[List[int]]) -> set:
    """Get all grid cells a path passes through (axis-aligned segments)."""
    cells = set()
    for i in range(len(path) - 1):
        x1, y1 = path[i]
        x2, y2 = path[i + 1]
        if x1 == x2:  # vertical segment
            for y in range(min(y1, y2), max(y1, y2) + 1):
                cells.add((x1, y))
        else:  # horizontal segment
            for x in range(min(x1, x2), max(x1, x2) + 1):
                cells.add((x, y1))
    return cells


def generate_blocked_cells(
    count: int, path_cells: set, rng: random.Random
) -> List[List[int]]:
    """Generate blocked cell positions that don't overlap with paths."""
    blocked = []
    attempts = 0
    max_attempts = count * 20

    while len(blocked) < count and attempts < max_attempts:
        x = rng.randint(1, GRID_W - 2)
        y = rng.randint(0, GRID_H - 1)
        pos = (x, y)

        if pos in path_cells:
            attempts += 1
            continue

        # Check not adjacent to path (1 cell buffer)
        adjacent_to_path = False
        for dx in [-1, 0, 1]:
            for dy in [-1, 0, 1]:
                if (x + dx, y + dy) in path_cells:
                    adjacent_to_path = True
                    break
            if adjacent_to_path:
                break

        if adjacent_to_path:
            attempts += 1
            continue

        if pos not in {tuple(b) for b in blocked}:
            blocked.append([x, y])

        attempts += 1

    return blocked


def count_buildable_cells(
    paths: List[List[List[int]]], blocked: List[List[int]]
) -> int:
    """Count cells that are buildable (not path, not blocked)."""
    occupied = set()
    for path in paths:
        occupied.update(get_path_cells(path))
    for b in blocked:
        occupied.add(tuple(b))
    total = GRID_W * GRID_H
    return total - len(occupied)


def generate_level(
    chapter: int, level: int, seed: int = 0
) -> Dict[str, Any]:
    """Generate a complete level definition.

    Args:
        chapter: Chapter number (1-10).
        level: Level number within chapter (1-10).
        seed: Random seed (0=auto).

    Returns:
        Dictionary with all level definition fields.
    """
    if seed == 0:
        seed = chapter * 10000 + level * 1000 + 7
    rng = random.Random(seed)

    level_id = (chapter - 1) * 10 + level
    level_name = LEVEL_NAMES.get(chapter, LEVEL_NAMES[1])[level - 1]

    # Generate paths
    num_paths = calc_path_count(chapter, level, rng)
    paths = []
    all_path_cells = set()

    for pi in range(num_paths):
        path = generate_path(pi, num_paths, rng)
        paths.append(path)
        all_path_cells.update(get_path_cells(path))

    # Generate blocked cells
    blocked_count = calc_blocked_count(chapter, level, rng)
    blocked = generate_blocked_cells(blocked_count, all_path_cells, rng)

    # Validate minimum buildable cells
    buildable = count_buildable_cells(paths, blocked)
    while buildable < 30 and len(blocked) > 0:
        blocked.pop()
        buildable = count_buildable_cells(paths, blocked)

    # Generate waves
    waves = generate_waves(chapter, level, seed + 99)

    return {
        "id": level_id,
        "level_name": level_name,
        "starting_gold": calc_starting_gold(chapter, level),
        "starting_lives": calc_starting_lives(chapter, level),
        "battery_capacity": calc_battery_capacity(chapter, level),
        "chapter": chapter - 1,  # 0-indexed in level_db.gd
        "blocked_cells": blocked,
        "paths": paths,
        "waves": waves,
    }


def level_to_gdscript(level_data: Dict, indent: str = "\t\t") -> str:
    """Convert a level dict to GDScript format matching level_db.gd."""
    lid = level_data["id"]
    lines = []
    lines.append(f"{indent}{lid}:")
    lines.append(
        f'{indent}\tlv.id = {lid}; '
        f'lv.level_name = "{level_data["level_name"]}"'
    )
    lines.append(
        f'{indent}\tlv.starting_gold = {level_data["starting_gold"]}; '
        f'lv.starting_lives = {level_data["starting_lives"]}'
    )
    lines.append(
        f'{indent}\tlv.battery_capacity = {level_data["battery_capacity"]}; '
        f'lv.chapter = {level_data["chapter"]}'
    )

    blocked_str = str(level_data["blocked_cells"])
    lines.append(f"{indent}\tlv.blocked_cells = {blocked_str}")

    paths_str = str(level_data["paths"])
    lines.append(f"{indent}\tlv.paths = {paths_str}")

    lines.append(f"{indent}\tlv.waves = [")
    for wave in level_data["waves"]:
        group_strs = []
        for g in wave["groups"]:
            group_strs.append(
                '{{"type": E.{type}, "count": {count}, '
                '"interval": {interval}}}'.format(**g)
            )
        groups_joined = ", ".join(group_strs)
        lines.append(
            f'{indent}\t\t{{"delay": {wave["delay"]}, '
            f'"groups": [{groups_joined}]}},'
        )
    lines.append(f"{indent}\t]")

    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(
        description="Generate level definitions for NanoLab TD."
    )
    parser.add_argument("--chapter", type=int, required=True, help="Chapter (1-10)")
    parser.add_argument("--level", type=int, required=True, help="Level within chapter (1-10)")
    parser.add_argument("--seed", type=int, default=0, help="Random seed (0=auto)")
    parser.add_argument(
        "--format", choices=["json", "gdscript"], default="json",
        help="Output format"
    )
    parser.add_argument(
        "--batch", action="store_true",
        help="Generate all levels in the chapter"
    )
    args = parser.parse_args()

    if not 1 <= args.chapter <= 10:
        parser.error("Chapter must be 1-10")
    if not args.batch and not 1 <= args.level <= 10:
        parser.error("Level must be 1-10")

    if args.batch:
        levels = []
        for lv in range(1, 11):
            level_data = generate_level(args.chapter, lv, args.seed)
            levels.append(level_data)
            if args.format == "gdscript":
                print(level_to_gdscript(level_data))
        if args.format == "json":
            print(json.dumps(levels, indent=2))
    else:
        level_data = generate_level(args.chapter, args.level, args.seed)
        if args.format == "json":
            print(json.dumps(level_data, indent=2))
        else:
            print(level_to_gdscript(level_data))


if __name__ == "__main__":
    main()
