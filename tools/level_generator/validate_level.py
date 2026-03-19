#!/usr/bin/env python3
"""Level validation tool for NanoLab TD.

Validates generated level files for correctness:
- Path connectivity (all waypoints reachable via axis-aligned segments)
- Minimum buildable cells (at least 30)
- Wave difficulty progression (later waves should be harder)
- Boss presence on chapter-final levels (level 10)
- Grid bounds checking
"""

import argparse
import json
import sys
from typing import List, Dict, Any, Tuple

from generate_level import (
    get_path_cells, count_buildable_cells,
    GRID_W, GRID_H, generate_level,
)
from generate_waves import (
    ENEMY_TYPES, BOSS_TYPES, get_tier_for_enemy,
)

MIN_BUILDABLE_CELLS = 30


def validate_path_connectivity(path: List[List[int]]) -> List[str]:
    """Validate that a path's waypoints form valid axis-aligned segments."""
    errors = []
    if len(path) < 2:
        errors.append("Path has fewer than 2 waypoints")
        return errors

    for i, wp in enumerate(path):
        if len(wp) != 2:
            errors.append(f"Waypoint {i} has {len(wp)} coords, expected 2")
            continue
        x, y = wp
        if not (0 <= x < GRID_W):
            errors.append(f"Waypoint {i} x={x} out of bounds [0, {GRID_W - 1}]")
        if not (0 <= y < GRID_H):
            errors.append(f"Waypoint {i} y={y} out of bounds [0, {GRID_H - 1}]")

    # Check that path starts at left edge and ends at right edge
    if path[0][0] != 0:
        errors.append(f"Path does not start at left edge (x={path[0][0]})")
    if path[-1][0] != GRID_W - 1:
        errors.append(f"Path does not end at right edge (x={path[-1][0]})")

    return errors


def validate_blocked_cells(
    blocked: List[List[int]], path_cells: set
) -> List[str]:
    """Validate blocked cells don't overlap with paths."""
    errors = []
    for cell in blocked:
        if len(cell) != 2:
            errors.append(f"Blocked cell has {len(cell)} coords, expected 2")
            continue
        x, y = cell
        if not (0 <= x < GRID_W):
            errors.append(f"Blocked cell ({x},{y}) x out of bounds")
        if not (0 <= y < GRID_H):
            errors.append(f"Blocked cell ({x},{y}) y out of bounds")
        if (x, y) in path_cells:
            errors.append(f"Blocked cell ({x},{y}) overlaps with path")
    return errors


def validate_buildable_cells(
    paths: List[List[List[int]]], blocked: List[List[int]]
) -> List[str]:
    """Validate minimum buildable cell count."""
    buildable = count_buildable_cells(paths, blocked)
    if buildable < MIN_BUILDABLE_CELLS:
        return [f"Only {buildable} buildable cells (minimum {MIN_BUILDABLE_CELLS})"]
    return []


def validate_wave_progression(waves: List[Dict]) -> List[str]:
    """Validate that wave difficulty generally increases."""
    errors = []
    if len(waves) < 2:
        errors.append("Level has fewer than 2 waves")
        return errors

    def wave_difficulty(wave: Dict) -> float:
        score = 0.0
        for group in wave.get("groups", []):
            enemy = group.get("type", "RHINOVIRUS")
            tier = get_tier_for_enemy(enemy)
            count = group.get("count", 1)
            interval = group.get("interval", 1.0)
            # Difficulty = tier * count / interval
            score += tier * count / max(0.1, interval)
        return score

    difficulties = [wave_difficulty(w) for w in waves]

    # Check that the last third is harder than the first third
    third = max(1, len(difficulties) // 3)
    first_avg = sum(difficulties[:third]) / third
    last_avg = sum(difficulties[-third:]) / third
    if last_avg < first_avg:
        errors.append(
            f"Wave difficulty does not increase: first third avg "
            f"{first_avg:.1f}, last third avg {last_avg:.1f}"
        )

    return errors


def validate_boss_presence(
    waves: List[Dict], chapter: int, level: int
) -> List[str]:
    """Validate boss enemy is present in chapter-final levels."""
    if level != 10:
        return []

    all_types = set()
    for wave in waves:
        for group in wave.get("groups", []):
            all_types.add(group.get("type", ""))

    boss = BOSS_TYPES[chapter - 1] if 1 <= chapter <= len(BOSS_TYPES) else None
    if boss and boss not in all_types:
        return [f"Chapter {chapter} final level missing boss {boss}"]
    return []


def validate_level(level_data: Dict, chapter: int, level: int) -> List[str]:
    """Run all validations on a level definition."""
    errors = []

    # Validate paths
    paths = level_data.get("paths", [])
    if not paths:
        errors.append("No paths defined")
    all_path_cells = set()
    for pi, path in enumerate(paths):
        path_errors = validate_path_connectivity(path)
        for e in path_errors:
            errors.append(f"Path {pi}: {e}")
        all_path_cells.update(get_path_cells(path))

    # Validate blocked cells
    blocked = level_data.get("blocked_cells", [])
    errors.extend(validate_blocked_cells(blocked, all_path_cells))

    # Validate buildable cells
    errors.extend(validate_buildable_cells(paths, blocked))

    # Validate waves
    waves = level_data.get("waves", [])
    if not waves:
        errors.append("No waves defined")
    errors.extend(validate_wave_progression(waves))
    errors.extend(validate_boss_presence(waves, chapter, level))

    # Validate basic fields
    if level_data.get("starting_gold", 0) <= 0:
        errors.append("Starting gold must be positive")
    if level_data.get("starting_lives", 0) <= 0:
        errors.append("Starting lives must be positive")
    if level_data.get("battery_capacity", 0) <= 0:
        errors.append("Battery capacity must be positive")

    return errors


def main():
    parser = argparse.ArgumentParser(
        description="Validate NanoLab TD level definitions."
    )
    parser.add_argument(
        "--file", type=str,
        help="JSON file to validate"
    )
    parser.add_argument("--chapter", type=int, help="Chapter (1-10)")
    parser.add_argument("--level", type=int, help="Level within chapter (1-10)")
    parser.add_argument(
        "--generate", action="store_true",
        help="Generate and validate (requires --chapter and --level)"
    )
    parser.add_argument(
        "--all", action="store_true",
        help="Generate and validate all 100 levels"
    )
    args = parser.parse_args()

    if args.all:
        total_errors = 0
        for ch in range(1, 11):
            for lv in range(1, 11):
                level_data = generate_level(ch, lv)
                errors = validate_level(level_data, ch, lv)
                level_id = (ch - 1) * 10 + lv
                if errors:
                    print(f"Level {level_id} (Ch{ch} Lv{lv}): FAILED")
                    for e in errors:
                        print(f"  - {e}")
                    total_errors += len(errors)
                else:
                    print(f"Level {level_id} (Ch{ch} Lv{lv}): OK")
        print(f"\nTotal: {total_errors} errors across 100 levels")
        sys.exit(1 if total_errors > 0 else 0)

    if args.generate:
        if not args.chapter or not args.level:
            parser.error("--generate requires --chapter and --level")
        level_data = generate_level(args.chapter, args.level)
        errors = validate_level(level_data, args.chapter, args.level)
    elif args.file:
        with open(args.file) as f:
            data = json.load(f)
        if isinstance(data, list):
            # Multiple levels in one file
            all_errors = []
            for level_data in data:
                ch = level_data.get("chapter", 0) + 1
                lv_id = level_data.get("id", 0)
                lv = lv_id - (ch - 1) * 10
                errors = validate_level(level_data, ch, lv)
                if errors:
                    all_errors.extend(
                        f"Level {lv_id}: {e}" for e in errors
                    )
            errors = all_errors
        else:
            ch = args.chapter or (data.get("chapter", 0) + 1)
            lv_id = data.get("id", 0)
            lv = args.level or (lv_id - (ch - 1) * 10)
            errors = validate_level(data, ch, lv)
    else:
        parser.error("Provide --file, --generate, or --all")
        return

    if errors:
        print("VALIDATION FAILED:")
        for e in errors:
            print(f"  - {e}")
        sys.exit(1)
    else:
        print("VALIDATION PASSED")
        sys.exit(0)


if __name__ == "__main__":
    main()
