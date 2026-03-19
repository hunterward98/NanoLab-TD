"""Asset completeness validator for NanoLab TD.

Checks that all required sprite files exist for every tower, enemy,
and animation type defined in config.py.

Usage:
    python3 tools/asset_pipeline/asset_validator.py [--verbose]
"""

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import config


def check_tower_sprites(sprites_dir: str, verbose: bool) -> list[str]:
    """Verify tower sprite files exist for all types, tiers, animations."""
    missing: list[str] = []
    tower_dir = os.path.join(sprites_dir, "towers")
    anims = [
        ("idle", config.TOWER_IDLE_FRAMES),
        ("attack", config.TOWER_ATTACK_FRAMES),
        ("placement", config.TOWER_PLACEMENT_FRAMES),
        ("destruction", config.TOWER_DESTRUCTION_FRAMES),
        ("power_down", config.TOWER_POWERDOWN_FRAMES),
    ]
    for tower_name in config.TOWER_TYPES:
        for tier in config.TOWER_TIERS:
            for anim_name, frame_count in anims:
                for frame in range(frame_count):
                    fname = f"{tier}_{anim_name}_{frame}.png"
                    path = os.path.join(tower_dir, tower_name, fname)
                    if not os.path.exists(path):
                        missing.append(f"towers/{tower_name}/{fname}")
    if verbose:
        print(f"  Towers: {len(config.TOWER_TYPES)} types × "
              f"{len(config.TOWER_TIERS)} tiers × 5 anims")
    return missing


def check_enemy_sprites(sprites_dir: str, verbose: bool) -> list[str]:
    """Verify enemy sprite files exist for all types and animations."""
    missing: list[str] = []
    enemy_dir = os.path.join(sprites_dir, "enemies")
    anims = [
        ("move", config.ENEMY_MOVE_FRAMES),
        ("death", config.ENEMY_DEATH_FRAMES),
        ("special", config.ENEMY_SPECIAL_FRAMES),
    ]
    for enemy_name in config.ENEMY_TYPES:
        for anim_name, frame_count in anims:
            for frame in range(frame_count):
                fname = f"{anim_name}_{frame}.png"
                path = os.path.join(enemy_dir, enemy_name, fname)
                if not os.path.exists(path):
                    missing.append(f"enemies/{enemy_name}/{fname}")
    if verbose:
        print(f"  Enemies: {len(config.ENEMY_TYPES)} types × 3 anims")
    return missing


def check_tile_sprites(sprites_dir: str, verbose: bool) -> list[str]:
    """Verify tile sprite files exist."""
    missing: list[str] = []
    tile_dir = os.path.join(sprites_dir, "tiles")
    for ch in range(1, 11):
        for tile_type in ["floor", "floor_alt", "path", "blocked"]:
            fname = f"ch{ch}_{tile_type}.png"
            path = os.path.join(tile_dir, fname)
            if not os.path.exists(path):
                missing.append(f"tiles/{fname}")
    if verbose:
        print("  Tiles: 10 chapters × 4 types")
    return missing


def check_ui_sprites(sprites_dir: str, verbose: bool) -> list[str]:
    """Verify UI icon files exist."""
    missing: list[str] = []
    ui_dir = os.path.join(sprites_dir, "ui")
    expected = [
        "icon_coin.png", "icon_battery.png", "icon_heart.png",
        "icon_damage.png", "icon_power.png", "icon_range.png",
        "icon_speed.png", "icon_wave.png",
        "icon_star_empty.png", "icon_star_filled.png",
        "btn_tower_normal.png", "btn_tower_hover.png",
        "btn_tower_pressed.png", "btn_tower_disabled.png",
        "btn_upgrade_normal.png", "btn_upgrade_hover.png",
        "btn_upgrade_disabled.png",
        "btn_sell_normal.png", "btn_sell_hover.png",
        "btn_action_normal.png", "btn_action_hover.png",
        "btn_action_pressed.png",
        "btn_speed_normal.png", "btn_speed_active.png",
        "panel_sidebar.png", "panel_hud.png", "panel_info.png",
        "divider_h.png", "progress_bar_bg.png",
    ]

    for fname in expected:
        path = os.path.join(ui_dir, fname)
        if not os.path.exists(path):
            missing.append(f"ui/{fname}")
    if verbose:
        print(f"  UI: {len(expected)} expected icons")
    return missing


def check_effect_sprites(sprites_dir: str, verbose: bool) -> list[str]:
    """Verify effect/projectile sprite files exist."""
    missing: list[str] = []
    fx_dir = os.path.join(sprites_dir, "effects")
    expected_effects = [
        "explosion_fire.png", "explosion_ice.png", "explosion_acid.png",
        "explosion_electric.png", "explosion_uv.png",
        "zone_fire.png", "zone_cryo.png", "zone_acid.png", "zone_steam.png",
        "status_burning.png", "status_frozen.png", "status_slow.png",
        "status_sterilized.png", "status_catalyzed.png", "status_marked.png",
        "status_shielded.png", "status_dot.png",
        "proj_dart.png", "proj_beam_red.png", "proj_beam_uv.png",
        "proj_droplet_green.png", "proj_droplet_purple.png",
    ]
    for fname in expected_effects:
        path = os.path.join(fx_dir, fname)
        if not os.path.exists(path):
            missing.append(f"effects/{fname}")
    if verbose:
        print(f"  Effects: {len(expected_effects)} expected sprites")
    return missing


def main():
    import argparse
    parser = argparse.ArgumentParser(
        description="Validate asset completeness for NanoLab TD")
    parser.add_argument("--verbose", "-v", action="store_true")
    parser.add_argument("--dir", default=None,
                        help="Sprites directory (default: assets/sprites/)")
    args = parser.parse_args()

    sprites_dir = args.dir or os.path.join(config.PROJECT_ROOT, "assets",
                                           "sprites")
    print(f"Validating assets in: {sprites_dir}\n")

    all_missing: list[str] = []
    checks = [
        ("Towers", check_tower_sprites),
        ("Enemies", check_enemy_sprites),
        ("Tiles", check_tile_sprites),
        ("UI", check_ui_sprites),
        ("Effects", check_effect_sprites),
    ]

    for name, check_fn in checks:
        missing = check_fn(sprites_dir, args.verbose)
        if missing:
            print(f"  {name}: {len(missing)} missing")
            if args.verbose:
                for m in missing[:10]:
                    print(f"    - {m}")
                if len(missing) > 10:
                    print(f"    ... and {len(missing) - 10} more")
        else:
            print(f"  {name}: OK")
        all_missing.extend(missing)

    total_expected = (
        len(config.TOWER_TYPES) * len(config.TOWER_TIERS) * (
            config.TOWER_IDLE_FRAMES + config.TOWER_ATTACK_FRAMES +
            config.TOWER_PLACEMENT_FRAMES + config.TOWER_DESTRUCTION_FRAMES +
            config.TOWER_POWERDOWN_FRAMES) +
        len(config.ENEMY_TYPES) * (
            config.ENEMY_MOVE_FRAMES + config.ENEMY_DEATH_FRAMES +
            config.ENEMY_SPECIAL_FRAMES) +
        40 + 29 + 22  # tiles + UI + effects
    )
    present = total_expected - len(all_missing)

    print(f"\nSummary:")
    print(f"  Expected: ~{total_expected} files")
    print(f"  Present:  {present}")
    print(f"  Missing:  {len(all_missing)}")

    pct = (present / total_expected * 100) if total_expected > 0 else 0
    print(f"  Coverage: {pct:.1f}%")

    return 0 if not all_missing else 1


if __name__ == "__main__":
    sys.exit(main())
