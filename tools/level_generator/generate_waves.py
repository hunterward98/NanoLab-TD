#!/usr/bin/env python3
"""Wave generator for NanoLab TD levels.

Generates deterministic wave compositions based on chapter, level, and seed.
Output matches the format used by level_db.gd.
"""

import argparse
import json
import math
import random
from typing import List, Dict, Any

# Enemy type names matching Enums.EnemyType order
ENEMY_TYPES = [
    "RHINOVIRUS", "E_COLI", "DUST_MITE", "CANDIDA_YEAST", "POLLEN_SPORE",
    "STAPHYLOCOCCUS", "INFLUENZA", "SALMONELLA", "STREP_CHAIN", "ASPERGILLUS",
    "ROTAVIRUS", "GIARDIA", "MRSA", "NOROVIRUS", "TUBERCULOSIS",
    "PLASMODIUM", "HOOKWORM", "H_PYLORI", "HIV", "RABIES_VIRUS",
    "ANTHRAX_SPORE", "C_DIFFICILE", "PRION", "NECROTIZING_FASCIITIS",
    "EBOLA_VIRUS", "BUBONIC_PLAGUE", "SMALLPOX", "BIOFILM_COLONY",
    "SUPERBUG", "PANDEMIC_OMEGA",
    "RINGWORM", "AMOEBA", "TAPEWORM", "TOXOPLASMA",
    "BOTULINUM", "CORDYCEPS", "NAEGLERIA", "PRION_SPRINTER",
]

BOSS_TYPES = [
    "BOSS_MEGA_RHINOVIRUS", "BOSS_ULTRA_SALMONELLA",
    "BOSS_OMEGA_TUBERCULOSIS", "BOSS_PRION_PRIME",
    "BOSS_SUPERBUG_SUPREME", "BOSS_PANDEMIC_OMEGA",
    "BOSS_CORDYCEPS_COLOSSUS", "BOSS_NAEGLERIA_DEVOURER",
    "BOSS_BIOFILM_LEVIATHAN", "BOSS_PATIENT_ZERO",
]

# Enemy pools by tier with chapter availability ranges
TIER_POOLS = {
    1: {
        "enemies": ["RHINOVIRUS", "E_COLI", "DUST_MITE", "CANDIDA_YEAST",
                     "POLLEN_SPORE", "STAPHYLOCOCCUS"],
        "chapters": (1, 10),  # available from ch1 onward
    },
    2: {
        "enemies": ["INFLUENZA", "SALMONELLA", "STREP_CHAIN", "ASPERGILLUS",
                     "ROTAVIRUS", "GIARDIA", "RINGWORM", "AMOEBA"],
        "chapters": (2, 10),
    },
    3: {
        "enemies": ["MRSA", "NOROVIRUS", "TUBERCULOSIS", "PLASMODIUM",
                     "HOOKWORM", "H_PYLORI", "TAPEWORM", "TOXOPLASMA"],
        "chapters": (3, 10),
    },
    4: {
        "enemies": ["HIV", "RABIES_VIRUS", "ANTHRAX_SPORE", "C_DIFFICILE",
                     "PRION", "NECROTIZING_FASCIITIS", "BOTULINUM", "CORDYCEPS"],
        "chapters": (5, 10),
    },
    5: {
        "enemies": ["EBOLA_VIRUS", "BUBONIC_PLAGUE", "SMALLPOX",
                     "BIOFILM_COLONY", "SUPERBUG", "PANDEMIC_OMEGA",
                     "NAEGLERIA", "PRION_SPRINTER"],
        "chapters": (7, 10),
    },
}


def get_enemy_pool(chapter: int) -> List[str]:
    """Return list of available enemy types for the given chapter."""
    pool = []
    for tier_data in TIER_POOLS.values():
        ch_min, ch_max = tier_data["chapters"]
        if ch_min <= chapter <= ch_max:
            pool.extend(tier_data["enemies"])
    return pool


def get_highest_tier(chapter: int) -> int:
    """Return the highest enemy tier available in this chapter."""
    highest = 1
    for tier, data in TIER_POOLS.items():
        if data["chapters"][0] <= chapter:
            highest = max(highest, tier)
    return highest


def get_tier_for_enemy(enemy: str) -> int:
    """Return the tier number for an enemy type."""
    for tier, data in TIER_POOLS.items():
        if enemy in data["enemies"]:
            return tier
    return 1


def calc_wave_count(chapter: int, level: int) -> int:
    """Calculate number of waves for a level."""
    if chapter <= 3:
        scale = 1.5
    elif chapter <= 6:
        scale = 2.0
    else:
        scale = 2.5
    waves = 5 + (chapter - 1) * 1 + math.floor((level - 1) * scale)
    return max(5, min(30, int(waves)))


def generate_waves(chapter: int, level: int, seed: int = 0) -> List[Dict]:
    """Generate wave definitions for a level.

    Args:
        chapter: Chapter number (1-10).
        level: Level number within chapter (1-10).
        seed: Random seed for deterministic generation.

    Returns:
        List of wave dictionaries matching level_db.gd format.
    """
    if seed == 0:
        seed = chapter * 1000 + level * 100 + 42
    rng = random.Random(seed)

    wave_count = calc_wave_count(chapter, level)
    pool = get_enemy_pool(chapter)
    highest_tier = get_highest_tier(chapter)
    is_boss_level = (level == 10)

    # If boss level, reserve last wave for boss
    normal_waves = wave_count - 1 if is_boss_level else wave_count

    waves = []
    for wi in range(normal_waves):
        wave = _generate_single_wave(
            wi, normal_waves, chapter, level, pool, highest_tier, rng
        )
        waves.append(wave)

    # Insert rest waves for pacing (every 5-7 waves, insert a lighter wave)
    waves = _insert_rest_waves(waves, rng)

    # Add boss wave at the end for chapter-final levels
    if is_boss_level:
        boss_wave = _generate_boss_wave(chapter, pool, highest_tier, rng)
        waves.append(boss_wave)

    return waves


def _generate_single_wave(
    wave_idx: int, total_waves: int, chapter: int, level: int,
    pool: List[str], highest_tier: int, rng: random.Random
) -> Dict:
    """Generate a single wave with difficulty scaling."""
    progress = wave_idx / max(1, total_waves - 1)  # 0.0 to 1.0
    difficulty = (chapter - 1) * 10 + (level - 1) + progress * 5

    # Delay: shorter as game progresses
    base_delay = 5.0 - progress * 2.0
    delay = round(max(3.0, base_delay - (chapter - 1) * 0.2), 1)

    # Number of groups: 1 early, up to 4 late
    max_groups = min(4, 1 + int(progress * 2) + int(chapter / 3))
    num_groups = rng.randint(1, max(1, max_groups))

    groups = []
    used_enemies = set()

    for gi in range(num_groups):
        enemy = _pick_enemy(pool, highest_tier, progress, chapter, used_enemies, rng)
        used_enemies.add(enemy)

        tier = get_tier_for_enemy(enemy)
        count = _calc_enemy_count(tier, progress, chapter, level, rng)
        interval = _calc_spawn_interval(tier, progress, chapter, rng)

        groups.append({
            "type": enemy,
            "count": count,
            "interval": round(interval, 1),
        })

    return {"delay": delay, "groups": groups}


def _pick_enemy(
    pool: List[str], highest_tier: int, progress: float,
    chapter: int, used: set, rng: random.Random
) -> str:
    """Pick an enemy type weighted toward appropriate difficulty."""
    available = [e for e in pool if e not in used]
    if not available:
        available = pool[:]

    # Weight higher tier enemies more as progress increases
    weights = []
    for enemy in available:
        tier = get_tier_for_enemy(enemy)
        # Base weight favors tier-appropriate enemies
        tier_weight = 1.0
        if tier == highest_tier:
            tier_weight = 1.0 + progress * 2.0
        elif tier == highest_tier - 1:
            tier_weight = 1.5
        elif tier <= highest_tier - 2:
            tier_weight = 0.5 - progress * 0.3
        weights.append(max(0.1, tier_weight))

    total = sum(weights)
    weights = [w / total for w in weights]

    r = rng.random()
    cumulative = 0.0
    for i, w in enumerate(weights):
        cumulative += w
        if r <= cumulative:
            return available[i]
    return available[-1]


def _calc_enemy_count(
    tier: int, progress: float, chapter: int, level: int,
    rng: random.Random
) -> int:
    """Calculate enemy count scaled by tier and difficulty."""
    # Lower tier = more enemies, higher tier = fewer but tougher
    base_counts = {1: 10, 2: 7, 3: 5, 4: 4, 5: 3}
    base = base_counts.get(tier, 5)

    # Scale up with progress through the level
    scaled = base * (0.5 + progress * 1.0)
    # Scale up slightly with chapter
    scaled *= 1.0 + (chapter - 1) * 0.05
    # Add some randomness
    scaled *= rng.uniform(0.8, 1.2)

    return max(1, int(round(scaled)))


def _calc_spawn_interval(
    tier: int, progress: float, chapter: int, rng: random.Random
) -> float:
    """Calculate spawn interval (lower = faster spawning)."""
    # Higher tier enemies spawn slower
    base_intervals = {1: 0.8, 2: 1.2, 3: 1.4, 4: 1.6, 5: 2.0}
    base = base_intervals.get(tier, 1.0)

    # Tighten intervals as waves progress
    scaled = base * (1.2 - progress * 0.6)
    # Slightly faster in later chapters
    scaled *= 1.0 - (chapter - 1) * 0.03

    return max(0.2, min(3.0, scaled + rng.uniform(-0.1, 0.1)))


def _insert_rest_waves(
    waves: List[Dict], rng: random.Random
) -> List[Dict]:
    """Mark certain waves as rest waves (lighter, longer delay)."""
    if len(waves) <= 6:
        return waves

    # Every 5-7 waves, make a rest wave (reduce enemy counts, increase delay)
    rest_interval = rng.randint(5, 7)
    for i in range(rest_interval, len(waves), rest_interval):
        if i < len(waves):
            waves[i]["delay"] = min(8.0, waves[i]["delay"] + 2.0)
            for group in waves[i]["groups"]:
                group["count"] = max(1, group["count"] // 2)
                group["interval"] = round(min(3.0, group["interval"] * 1.5), 1)

    return waves


def _generate_boss_wave(
    chapter: int, pool: List[str], highest_tier: int, rng: random.Random
) -> Dict:
    """Generate the boss wave for a chapter-final level."""
    boss = BOSS_TYPES[chapter - 1]

    # Boss wave: boss + escort of high-tier enemies
    groups = [{"type": boss, "count": 1, "interval": 3.0}]

    # Add escort enemies
    escort_count = min(3, 1 + chapter // 3)
    high_tier_enemies = []
    for e in pool:
        if get_tier_for_enemy(e) >= max(1, highest_tier - 1):
            high_tier_enemies.append(e)

    if high_tier_enemies:
        for _ in range(escort_count):
            escort = rng.choice(high_tier_enemies)
            tier = get_tier_for_enemy(escort)
            count = max(2, 6 - tier)
            groups.append({
                "type": escort,
                "count": count,
                "interval": round(rng.uniform(0.4, 0.8), 1),
            })

    return {"delay": 6.0, "groups": groups}


def waves_to_gdscript(waves: List[Dict]) -> str:
    """Convert wave list to GDScript-formatted string."""
    lines = []
    for wave in waves:
        group_strs = []
        for g in wave["groups"]:
            group_strs.append(
                '{{"type": E.{type}, "count": {count}, '
                '"interval": {interval}}}'.format(**g)
            )
        groups_joined = ", ".join(group_strs)
        lines.append(
            '\t\t\t\t{{"delay": {delay}, "groups": [{groups}]}},'.format(
                delay=wave["delay"], groups=groups_joined
            )
        )
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(
        description="Generate wave compositions for NanoLab TD levels."
    )
    parser.add_argument("--chapter", type=int, required=True, help="Chapter (1-10)")
    parser.add_argument("--level", type=int, required=True, help="Level within chapter (1-10)")
    parser.add_argument("--seed", type=int, default=0, help="Random seed (0=auto)")
    parser.add_argument("--format", choices=["json", "gdscript"], default="json")
    args = parser.parse_args()

    if not 1 <= args.chapter <= 10:
        parser.error("Chapter must be 1-10")
    if not 1 <= args.level <= 10:
        parser.error("Level must be 1-10")

    waves = generate_waves(args.chapter, args.level, args.seed)

    if args.format == "json":
        print(json.dumps(waves, indent=2))
    else:
        print(waves_to_gdscript(waves))


if __name__ == "__main__":
    main()
