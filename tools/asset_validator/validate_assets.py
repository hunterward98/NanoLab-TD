#!/usr/bin/env python3
"""Asset validator for NanoLab TD.

Verifies all required game assets exist and match their expected
dimensions. Checks towers, enemies, tiles, effects, UI, and audio.

Usage: python3 tools/asset_validator/validate_assets.py
"""

import glob
import os
import subprocess
import sys

from PIL import Image


PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SPRITES_DIR = os.path.join(PROJECT_ROOT, "assets", "sprites")

# --- Expected dimensions ---
TOWER_SIZE = (32, 32)
ENEMY_REGULAR_SIZE = (32, 32)
ENEMY_BOSS_SIZE = (48, 48)
ENEMY_SPAWNED_SIZE = (16, 16)
TILE_SIZE = (40, 40)
PROJECTILE_SIZE = (8, 8)
EFFECT_SIZE = (32, 32)
UI_ICON_SIZE = (16, 16)

# --- Tower types (20) ---
TOWER_TYPES = [
    "halogen_lamp", "disinfectant_sprayer", "centrifuge", "microscope_laser",
    "autoclave", "pipette_dropper", "magnetic_stirrer", "bunsen_burner",
    "cryogenic_cooler", "antibody_injector", "ph_modulator", "solar_cell_array",
    "uv_c_sterilizer", "phage_deployer", "sonic_disruptor", "cryo_jet",
    "photocatalytic_oxidizer", "enzyme_sprayer", "electroporation_array",
    "containment_drone",
]

TOWER_TIERS = ["base", "tier2", "path_a", "path_b", "path_c"]
TOWER_ANIMS = ["idle", "attack"]

# --- Enemy types ---
ENEMY_REGULAR = [
    "rhinovirus", "e_coli", "dust_mite", "candida_yeast", "pollen_spore",
    "staphylococcus", "influenza", "salmonella", "strep_chain", "aspergillus",
    "rotavirus", "giardia", "mrsa", "norovirus", "tuberculosis", "plasmodium",
    "hookworm", "h_pylori", "hiv", "rabies_virus", "anthrax_spore",
    "c_difficile", "prion", "necrotizing_fasciitis", "ebola_virus",
    "bubonic_plague", "smallpox", "biofilm_colony", "superbug",
    "pandemic_omega", "ringworm", "amoeba", "tapeworm", "toxoplasma",
    "botulinum", "cordyceps", "naegleria", "prion_sprinter",
]

ENEMY_SPAWNED = [
    "mini_yeast", "tiny_spore", "pox_node", "cordyceps_sporeling",
]

ENEMY_BOSSES = [
    "boss_mega_rhinovirus", "boss_ultra_salmonella", "boss_omega_tuberculosis",
    "boss_prion_prime", "boss_superbug_supreme", "boss_pandemic_omega",
    "boss_cordyceps_colossus", "boss_naegleria_devourer",
    "boss_biofilm_leviathan", "boss_patient_zero",
]

ENEMY_ANIMS = ["walk", "death"]

# --- Chapter themes (10) ---
CHAPTER_COUNT = 10
TILE_TYPES_PER_CHAPTER = ["floor_0", "floor_1", "path", "blocked"]

# --- Audio files expected by AudioManager ---
AUDIO_BGM = [
    "menu", "gameplay", "boss", "results",
]
AUDIO_SFX = [
    "tower_place", "tower_sell", "tower_upgrade", "tower_fire",
    "enemy_death", "enemy_breach", "wave_start",
    "button_click", "button_hover", "star_earn",
]


class ValidationReport:
    """Collects pass/fail/missing results for a validation run."""

    def __init__(self):
        self.checks = []
        self.missing = []
        self.wrong_size = []
        self.passed = 0
        self.failed = 0

    def ok(self, description):
        self.checks.append(("PASS", description))
        self.passed += 1

    def fail(self, description):
        self.checks.append(("FAIL", description))
        self.failed += 1

    def add_missing(self, path, description):
        self.missing.append((path, description))
        self.failed += 1

    def add_wrong_size(self, path, expected, actual):
        self.wrong_size.append((path, expected, actual))
        self.failed += 1

    @property
    def all_passed(self):
        return self.failed == 0

    def summary(self):
        lines = []
        lines.append("=" * 60)
        lines.append("  NanoLab TD — Asset Validation Report")
        lines.append("=" * 60)
        lines.append("")
        lines.append(f"Passed: {self.passed}")
        lines.append(f"Failed: {self.failed}")
        lines.append(
            f"Status: {'PASS' if self.all_passed else 'FAIL'}"
        )
        lines.append("")

        if self.missing:
            lines.append("--- Missing Assets ---")
            for path, desc in self.missing:
                rel = os.path.relpath(path, PROJECT_ROOT)
                lines.append(f"  MISSING  {rel}  ({desc})")
            lines.append("")

        if self.wrong_size:
            lines.append("--- Wrong Dimensions ---")
            for path, expected, actual in self.wrong_size:
                rel = os.path.relpath(path, PROJECT_ROOT)
                lines.append(
                    f"  WRONG SIZE  {rel}  "
                    f"expected {expected[0]}x{expected[1]}, "
                    f"got {actual[0]}x{actual[1]}"
                )
            lines.append("")

        if not self.missing and not self.wrong_size:
            lines.append("All assets present and correctly sized.")

        return "\n".join(lines)


def check_file_exists(report, path, description):
    """Check that a file exists."""
    if os.path.isfile(path):
        return True
    report.add_missing(path, description)
    return False


def check_sprite_size(report, path, expected_size, description):
    """Check that a sprite exists and has the correct dimensions."""
    if not os.path.isfile(path):
        report.add_missing(path, description)
        return False
    try:
        img = Image.open(path)
        if img.size != expected_size:
            report.add_wrong_size(path, expected_size, img.size)
            return False
    except Exception:
        report.fail(f"Cannot open {path}")
        return False
    return True


def check_sprite_sheet_width(report, path, frame_size, description):
    """Check a sprite sheet: height must match frame_size, width a multiple."""
    if not os.path.isfile(path):
        report.add_missing(path, description)
        return False
    try:
        img = Image.open(path)
        w, h = img.size
        fw, fh = frame_size
        if h != fh:
            report.add_wrong_size(path, (f"Nx{fh}", ""), (w, h))
            return False
        if w % fw != 0:
            report.fail(
                f"{path}: width {w} not a multiple of frame width {fw}"
            )
            return False
    except Exception:
        report.fail(f"Cannot open {path}")
        return False
    return True


def validate_towers(report):
    """Validate tower sprite assets."""
    tower_dir = os.path.join(SPRITES_DIR, "towers")
    found = 0
    total = 0

    for tower in TOWER_TYPES:
        subdir = os.path.join(tower_dir, tower)
        # Check for any sprite files in the tower's directory
        if os.path.isdir(subdir):
            pngs = glob.glob(os.path.join(subdir, "*.png"))
            if pngs:
                found += 1
                # Validate dimensions of each PNG
                for png_path in pngs:
                    check_sprite_size(
                        report, png_path, TOWER_SIZE,
                        f"Tower {tower} sprite"
                    )
            else:
                report.add_missing(
                    subdir, f"Tower {tower}: directory exists but no PNGs"
                )
        else:
            # Also check for sprite sheet format: tower_anim.png
            sheet_found = False
            for anim in TOWER_ANIMS:
                sheet_path = os.path.join(
                    tower_dir, f"{tower}_{anim}.png"
                )
                if os.path.isfile(sheet_path):
                    sheet_found = True
                    check_sprite_sheet_width(
                        report, sheet_path, TOWER_SIZE,
                        f"Tower {tower} {anim} sheet"
                    )
            if sheet_found:
                found += 1
            else:
                report.add_missing(
                    os.path.join(tower_dir, tower),
                    f"Tower {tower}: no sprites or sprite sheets found"
                )
        total += 1

    if found == total:
        report.ok(f"All {total} tower types have sprites")
    else:
        report.fail(f"Towers: {found}/{total} have sprites")


def validate_enemies(report):
    """Validate enemy sprite assets."""
    enemy_dir = os.path.join(SPRITES_DIR, "enemies")
    found = 0
    total = 0

    all_enemies = [
        (ENEMY_REGULAR, ENEMY_REGULAR_SIZE, "regular"),
        (ENEMY_SPAWNED, ENEMY_SPAWNED_SIZE, "spawned"),
        (ENEMY_BOSSES, ENEMY_BOSS_SIZE, "boss"),
    ]

    for enemy_list, expected_size, category in all_enemies:
        for enemy in enemy_list:
            total += 1
            subdir = os.path.join(enemy_dir, enemy)
            if os.path.isdir(subdir):
                pngs = glob.glob(os.path.join(subdir, "*.png"))
                if pngs:
                    found += 1
                    for png_path in pngs:
                        check_sprite_size(
                            report, png_path, expected_size,
                            f"Enemy {enemy} ({category}) sprite"
                        )
                else:
                    report.add_missing(
                        subdir,
                        f"Enemy {enemy} ({category}): dir exists, no PNGs"
                    )
            else:
                # Check sprite sheet format
                sheet_found = False
                for anim in ENEMY_ANIMS:
                    sheet_path = os.path.join(
                        enemy_dir, f"{enemy}_{anim}.png"
                    )
                    if os.path.isfile(sheet_path):
                        sheet_found = True
                        check_sprite_sheet_width(
                            report, sheet_path, expected_size,
                            f"Enemy {enemy} ({category}) {anim} sheet"
                        )
                if sheet_found:
                    found += 1
                else:
                    report.add_missing(
                        os.path.join(enemy_dir, enemy),
                        f"Enemy {enemy} ({category}): no sprites found"
                    )

    if found == total:
        report.ok(f"All {total} enemy types have sprites")
    else:
        report.fail(f"Enemies: {found}/{total} have sprites")


def validate_tiles(report):
    """Validate tile sprite assets."""
    tile_dir = os.path.join(SPRITES_DIR, "tiles")
    found = 0
    total = 0

    for ch in range(1, CHAPTER_COUNT + 1):
        for tile_type in TILE_TYPES_PER_CHAPTER:
            total += 1
            filename = f"ch{ch}_{tile_type}.png"
            path = os.path.join(tile_dir, filename)
            if check_sprite_size(
                report, path, TILE_SIZE, f"Chapter {ch} {tile_type} tile"
            ):
                found += 1

    # Also check base tiles (spawn, exit, generic floor/path)
    for base_tile in ["spawn.png", "exit.png", "floor_0.png",
                       "floor_1.png", "path.png"]:
        total += 1
        path = os.path.join(tile_dir, base_tile)
        if check_sprite_size(report, path, TILE_SIZE, f"Base tile {base_tile}"):
            found += 1

    if found == total:
        report.ok(f"All {total} tile sprites present and correct size")
    else:
        report.fail(f"Tiles: {found}/{total} present and correct")


def validate_effects(report):
    """Validate effect and projectile sprites."""
    effects_dir = os.path.join(SPRITES_DIR, "effects")
    found = 0
    total = 0

    # Check projectiles (8x8)
    projectiles = [
        "proj_dart.png", "proj_droplet_green.png", "proj_droplet_purple.png",
        "proj_beam_red.png", "proj_beam_uv.png",
    ]
    for proj in projectiles:
        total += 1
        path = os.path.join(effects_dir, proj)
        if os.path.isfile(path):
            found += 1
            # Projectiles can be 8x8 or sprite sheets
            try:
                img = Image.open(path)
                if img.height != PROJECTILE_SIZE[1]:
                    report.add_wrong_size(
                        path, PROJECTILE_SIZE, img.size
                    )
            except Exception:
                report.fail(f"Cannot open {path}")
        else:
            report.add_missing(path, f"Projectile {proj}")

    # Check zone effects (32x32)
    zones = ["zone_acid.png", "zone_cryo.png", "zone_fire.png",
             "zone_steam.png"]
    for zone in zones:
        total += 1
        path = os.path.join(effects_dir, zone)
        if check_sprite_size(report, path, EFFECT_SIZE, f"Zone {zone}"):
            found += 1

    # Check status effect icons
    statuses = [
        "status_burning.png", "status_catalyzed.png", "status_dot.png",
        "status_frozen.png", "status_marked.png", "status_shielded.png",
        "status_slow.png", "status_sterilized.png",
    ]
    for status in statuses:
        total += 1
        path = os.path.join(effects_dir, status)
        if os.path.isfile(path):
            found += 1
        else:
            report.add_missing(path, f"Status effect {status}")

    if found == total:
        report.ok(f"All {total} effect sprites present")
    else:
        report.fail(f"Effects: {found}/{total} present")


def validate_ui(report):
    """Validate UI sprite assets."""
    ui_dir = os.path.join(SPRITES_DIR, "ui")
    found = 0
    total = 0

    ui_files = [
        "icon_battery.png", "icon_coin.png", "icon_heart.png",
        "icon_damage.png", "icon_power.png", "icon_range.png",
        "icon_speed.png", "icon_wave.png",
        "icon_star_empty.png", "icon_star_filled.png",
        "panel_hud.png", "panel_sidebar.png", "panel_info.png",
        "btn_tower_normal.png", "btn_tower_hover.png",
        "btn_tower_pressed.png", "btn_tower_disabled.png",
        "btn_upgrade_normal.png", "btn_upgrade_hover.png",
        "btn_upgrade_disabled.png",
        "btn_action_normal.png", "btn_action_hover.png",
        "btn_action_pressed.png",
        "btn_sell_normal.png", "btn_sell_hover.png",
        "btn_speed_normal.png", "btn_speed_active.png",
        "divider_h.png", "progress_bar_bg.png",
    ]

    for ui_file in ui_files:
        total += 1
        path = os.path.join(ui_dir, ui_file)
        if os.path.isfile(path):
            found += 1
        else:
            report.add_missing(path, f"UI element {ui_file}")

    if found == total:
        report.ok(f"All {total} UI sprites present")
    else:
        report.fail(f"UI: {found}/{total} present")


def validate_audio(report):
    """Validate audio files referenced by AudioManager."""
    audio_dir = os.path.join(PROJECT_ROOT, "assets", "audio")
    if not os.path.isdir(audio_dir):
        report.fail(
            f"Audio directory not found: {audio_dir} "
            "(audio assets not yet created)"
        )
        return

    found = 0
    total = 0

    bgm_dir = os.path.join(audio_dir, "bgm")
    for bgm in AUDIO_BGM:
        total += 1
        # Check for common audio formats
        bgm_found = False
        for ext in [".ogg", ".wav", ".mp3"]:
            if os.path.isfile(os.path.join(bgm_dir, bgm + ext)):
                bgm_found = True
                break
        if bgm_found:
            found += 1
        else:
            report.add_missing(
                os.path.join(bgm_dir, bgm + ".*"), f"BGM track: {bgm}"
            )

    sfx_dir = os.path.join(audio_dir, "sfx")
    for sfx in AUDIO_SFX:
        total += 1
        sfx_found = False
        for ext in [".ogg", ".wav", ".mp3"]:
            if os.path.isfile(os.path.join(sfx_dir, sfx + ext)):
                sfx_found = True
                break
        if sfx_found:
            found += 1
        else:
            report.add_missing(
                os.path.join(sfx_dir, sfx + ".*"), f"SFX: {sfx}"
            )

    if found == total:
        report.ok(f"All {total} audio files present")
    else:
        report.fail(f"Audio: {found}/{total} present")


def validate_locale(report):
    """Run locale validator if available."""
    locale_script = os.path.join(
        PROJECT_ROOT, "tools", "locale", "validate_locale.py"
    )
    if not os.path.isfile(locale_script):
        report.fail("Locale validator not found")
        return

    try:
        result = subprocess.run(
            [sys.executable, locale_script],
            capture_output=True, text=True, timeout=30
        )
        if result.returncode == 0:
            report.ok("Locale validation passed")
        else:
            report.fail(
                f"Locale validation failed: {result.stdout.strip()}"
            )
    except subprocess.TimeoutExpired:
        report.fail("Locale validation timed out")
    except Exception as e:
        report.fail(f"Locale validation error: {e}")


def main():
    report = ValidationReport()

    print("Validating NanoLab TD assets...\n")

    validate_towers(report)
    validate_enemies(report)
    validate_tiles(report)
    validate_effects(report)
    validate_ui(report)
    validate_audio(report)
    validate_locale(report)

    print(report.summary())
    sys.exit(0 if report.all_passed else 1)


if __name__ == "__main__":
    main()
