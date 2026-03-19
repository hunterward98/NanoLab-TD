"""Generate nanobot sprites for all 12 tower types and their variants.

Each tower is drawn as a distinct nanobot with unique silhouette,
composed from shared modular parts (legs, sensors, bodies, appendages).
"""

import math
from pixel_utils import (
    create_sprite, put, rect_fill, circle_fill, circle_outline, line,
    shade_body, apply_outline, glow_circle, copy_frame, triangle_fill,
)
from generators.tower_base import (
    S, CX, CY,
    draw_spider_legs, draw_stubby_legs, draw_treads, draw_hover_disc,
    draw_single_eye, draw_dual_sensors, draw_visor,
    draw_dome_body, draw_box_body, draw_angular_body, draw_cylinder_body,
    draw_antenna, draw_weapon_barrel, draw_dish, draw_turbine,
    draw_tier_dots, draw_spinning_blades, draw_flame, draw_flame_horizontal,
    draw_droplet,
    make_idle_pulse, make_placement_frames, make_destruction_frames,
    make_powerdown_frames,
)
from palette import TOWER, OUTLINE, METAL_HI, METAL_MID, METAL_DK, METAL_SH
from config import (
    TOWER_IDLE_FRAMES, TOWER_ATTACK_FRAMES, TOWER_PLACEMENT_FRAMES,
    TOWER_DESTRUCTION_FRAMES, TOWER_POWERDOWN_FRAMES,
)


def _base_and_anims(draw_fn, colors, tier=0, attack_fn=None):
    """Helper: draw base sprite, then generate all animation sets."""
    base = draw_fn(colors, tier)
    apply_outline(base, OUTLINE)
    anims = {
        "idle": make_idle_pulse(base, TOWER_IDLE_FRAMES, colors["glow"]),
        "placement": make_placement_frames(base, TOWER_PLACEMENT_FRAMES),
        "destruction": make_destruction_frames(base, TOWER_DESTRUCTION_FRAMES),
        "power_down": make_powerdown_frames(base, TOWER_POWERDOWN_FRAMES),
    }
    if attack_fn:
        anims["attack"] = attack_fn(base, colors, tier)
    else:
        anims["attack"] = _default_attack(base, colors)
    return anims


def _default_attack(base, colors):
    """Default attack: flash glow brighter."""
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = copy_frame(base)
        intensity = 1.0 - (i / TOWER_ATTACK_FRAMES)
        alpha = int(colors["glow"][3] * intensity * 2)
        gc = (colors["glow"][0], colors["glow"][1], colors["glow"][2],
              min(255, alpha))
        glow_circle(f, CX, CY - 4, 12, gc)
        frames.append(f)
    return frames


# ===== T1: Halogen Lamp — "Lightbug" =====
def _draw_halogen(colors, tier):
    img = create_sprite(S, S)
    # Spider legs (drawn first, behind body)
    draw_spider_legs(img, CX, 22, 6, 2, colors["dk"])
    # Dome body
    draw_dome_body(img, CX, 16, 6, colors)
    # Glowing dome crown on top
    circle_fill(img, CX, 9, 3, colors["hi"])
    glow_circle(img, CX, 9, 5, colors["glow"])
    # Single large eye (the "lamp")
    draw_single_eye(img, CX, 15, 2, colors["hi"])
    # Antenna
    draw_antenna(img, CX, 7, 3, colors["hi"])
    draw_tier_dots(img, tier)
    return img


def _halogen_attack(base, colors, tier):
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = copy_frame(base)
        r = 6 + i * 3
        alpha = int(100 * (1.0 - i / TOWER_ATTACK_FRAMES))
        glow_circle(f, CX, 9, r, (colors["hi"][0], colors["hi"][1],
                                    colors["hi"][2], alpha))
        frames.append(f)
    return frames


# ===== T2: Disinfectant Sprayer — "Spraybot" =====
def _draw_disinfectant(colors, tier):
    img = create_sprite(S, S)
    # Stubby legs
    draw_stubby_legs(img, 15, 23, 10, colors["dk"])
    # Backpack canister (left side)
    shade_body(img, 8, 12, 4, 10, {
        "hi": colors["hi"], "mid": colors["dk"],
        "dk": colors["sh"], "sh": colors["sh"]})
    put(img, 9, 13, colors["hi"])  # highlight stripe
    put(img, 9, 14, colors["hi"])
    # Dome body (offset left)
    draw_dome_body(img, 15, 17, 5, colors)
    # Connection tube from backpack to arm
    line(img, 12, 15, 20, 15, colors["dk"])
    # Spray arm extending right
    rect_fill(img, 20, 14, 5, 3, METAL_MID)
    put(img, 20, 14, METAL_HI)
    # Flared nozzle tip
    put(img, 25, 13, colors["hi"])
    put(img, 25, 14, colors["mid"])
    put(img, 25, 15, colors["hi"])
    put(img, 25, 16, colors["mid"])
    # Dual sensors
    draw_dual_sensors(img, 15, 14, 4, colors["hi"])
    draw_tier_dots(img, tier)
    return img


def _spray_attack(base, colors, tier):
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = copy_frame(base)
        spread = i * 2
        for j in range(3 + i):
            px = 26 + i
            py = 14 - spread + j * 2
            if 0 <= px < S and 0 <= py < S:
                alpha = int(200 * (1.0 - i / TOWER_ATTACK_FRAMES))
                put(f, px, py, (colors["hi"][0], colors["hi"][1],
                                colors["hi"][2], alpha))
        frames.append(f)
    return frames


# ===== T3: Centrifuge — "Spinbot" =====
def _draw_centrifuge(colors, tier):
    img = create_sprite(S, S)
    # Tank treads
    draw_treads(img, CX, 23, 16, {
        "hi": METAL_HI, "mid": METAL_MID, "dk": METAL_DK, "sh": METAL_SH})
    # Wide box body
    draw_box_body(img, 9, 14, 14, 9, colors)
    # Front bumper highlight
    for x in range(10, 22):
        put(img, x, 14, colors["hi"])
    # Armor lines
    line(img, 10, 17, 21, 17, colors["dk"])
    line(img, 10, 20, 21, 20, colors["dk"])
    # Dual sensors
    draw_dual_sensors(img, CX, 16, 5, colors["hi"])
    # Turbine on top
    draw_turbine(img, CX, 10, 5, colors)
    draw_tier_dots(img, tier)
    return img


def _centrifuge_attack(base, colors, tier):
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = create_sprite(S, S)
        draw_treads(f, CX, 23, 16, {
            "hi": METAL_HI, "mid": METAL_MID, "dk": METAL_DK, "sh": METAL_SH})
        draw_box_body(f, 9, 14, 14, 9, colors)
        for x in range(10, 22):
            put(f, x, 14, colors["hi"])
        line(f, 10, 17, 21, 17, colors["dk"])
        line(f, 10, 20, 21, 20, colors["dk"])
        draw_dual_sensors(f, CX, 16, 5, colors["hi"])
        # Rotating turbine
        circle_outline(f, CX, 10, 5, colors["dk"])
        angle = (i / TOWER_ATTACK_FRAMES) * 2 * math.pi
        draw_spinning_blades(f, CX, 10, 5, colors["hi"], angle)
        circle_fill(f, CX, 10, 1, METAL_HI)
        apply_outline(f, OUTLINE)
        frames.append(f)
    return frames


# ===== T4: Microscope Laser — "Sniper Bot" =====
def _draw_laser(colors, tier):
    img = create_sprite(S, S)
    # Spider legs (thin, precise)
    draw_spider_legs(img, CX, 23, 5, 2, colors["dk"])
    # Angular body (trapezoid: wider at bottom)
    draw_angular_body(img, CX, 16, 6, 10, 14, colors)
    # Red visor
    draw_visor(img, CX, 13, 6, colors["hi"])
    # Targeting dish on top
    draw_dish(img, CX, 6, 4, "up", colors)
    # Barrel extending right
    draw_weapon_barrel(img, 21, 16, "right", 5, colors)
    # Lens dot at barrel tip
    put(img, 25, 15, colors["hi"])
    put(img, 25, 16, colors["hi"])
    draw_tier_dots(img, tier)
    return img


def _laser_attack(base, colors, tier):
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = copy_frame(base)
        # Beam from barrel tip
        beam_len = 4 + i * 2
        for x in range(26, min(S, 26 + beam_len)):
            alpha = int(255 * (1.0 - (x - 26) / max(1, beam_len)))
            put(f, x, 15, (colors["hi"][0], colors["hi"][1],
                            colors["hi"][2], min(255, alpha)))
            put(f, x, 16, (colors["hi"][0], colors["hi"][1],
                            colors["hi"][2], min(255, alpha // 2)))
        # Visor flash
        glow_circle(f, CX, 13, 3, (colors["hi"][0], colors["hi"][1],
                                     colors["hi"][2], 80))
        frames.append(f)
    return frames


# ===== T5: Autoclave — "Steamtank" =====
def _draw_autoclave(colors, tier):
    img = create_sprite(S, S)
    # Tank treads
    draw_treads(img, CX, 24, 14, {
        "hi": METAL_HI, "mid": METAL_MID, "dk": METAL_DK, "sh": METAL_SH})
    # Large dome body (armored shell)
    draw_dome_body(img, CX, 17, 7, colors)
    # Pressure seam lines
    for x in range(10, 22):
        put(img, x, 18, colors["dk"])
    for x in range(11, 21):
        put(img, x, 21, colors["dk"])
    # Single eye porthole
    draw_single_eye(img, CX, 15, 2, colors["hi"])
    # Twin steam vents on top
    rect_fill(img, 13, 8, 2, 3, METAL_DK)
    rect_fill(img, 17, 8, 2, 3, METAL_DK)
    put(img, 13, 8, METAL_HI)
    put(img, 17, 8, METAL_HI)
    # Steam wisps above vents
    put(img, 14, 6, (220, 230, 240, 120))
    put(img, 18, 6, (220, 230, 240, 100))
    put(img, 13, 5, (220, 230, 240, 60))
    put(img, 19, 5, (220, 230, 240, 60))
    draw_tier_dots(img, tier)
    return img


def _autoclave_attack(base, colors, tier):
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = copy_frame(base)
        r = 4 + i * 3
        alpha = int(120 * (1.0 - i / TOWER_ATTACK_FRAMES))
        steam = (220, 230, 240, alpha)
        glow_circle(f, CX, 8, r, steam)
        frames.append(f)
    return frames


# ===== T6: Pipette Dropper — "Dropbot" =====
def _draw_pipette(colors, tier):
    img = create_sprite(S, S)
    # Hover disc with glow
    draw_hover_disc(img, CX, 25, 10, colors["dk"], colors["glow"])
    # Dropper arm extending down from body
    rect_fill(img, 15, 20, 2, 6, colors["mid"])
    put(img, 15, 20, colors["hi"])
    put(img, CX, 26, colors["dk"])  # tapered tip
    # Small dome body
    draw_dome_body(img, CX, 15, 5, colors)
    # Reservoir bulge on top
    circle_fill(img, CX, 11, 2, colors["dk"])
    circle_fill(img, CX, 11, 1, colors["mid"])
    # Dual sensors
    draw_dual_sensors(img, CX, 13, 3, colors["hi"])
    # Forming droplet at tip
    draw_droplet(img, CX, 28, colors["hi"])
    draw_tier_dots(img, tier)
    return img


def _pipette_attack(base, colors, tier):
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = copy_frame(base)
        drop_y = 28 + i * 2
        if drop_y < S:
            draw_droplet(f, CX, drop_y, colors["hi"])
        if i >= 2:
            pw = 3 + (i - 2) * 2
            alpha = int(150 * (1.0 - (i - 2) / (TOWER_ATTACK_FRAMES - 2)))
            for x in range(CX - pw, CX + pw + 1):
                if 0 <= x < S:
                    put(f, x, S - 1, (colors["mid"][0], colors["mid"][1],
                                       colors["mid"][2], alpha))
        frames.append(f)
    return frames


# ===== T7: Magnetic Stirrer — "Pulsebot" =====
def _draw_magnetic(colors, tier):
    img = create_sprite(S, S)
    # Semi-transparent field rings (background)
    circle_outline(img, CX, 20, 11, (colors["hi"][0], colors["hi"][1],
                                       colors["hi"][2], 40))
    circle_outline(img, CX, 20, 8, (colors["hi"][0], colors["hi"][1],
                                      colors["hi"][2], 80))
    # Hover disc
    draw_hover_disc(img, CX, 24, 14, colors["dk"], colors["glow"])
    # Flat box body (low profile)
    draw_box_body(img, 8, 17, 16, 6, colors)
    # Wide visor
    draw_visor(img, CX, 19, 8, colors["hi"])
    # Core dot
    put(img, CX, 19, (min(255, colors["hi"][0] + 60),
                       min(255, colors["hi"][1] + 60),
                       min(255, colors["hi"][2] + 60), 255))
    # Two antennae (field emitters)
    draw_antenna(img, 12, 16, 4, colors["hi"])
    draw_antenna(img, 20, 16, 4, colors["hi"])
    draw_tier_dots(img, tier)
    return img


# ===== T8: Bunsen Burner — "Flamebot" =====
def _draw_bunsen(colors, tier):
    img = create_sprite(S, S)
    # Stubby legs
    draw_stubby_legs(img, CX, 23, 10, colors["dk"])
    # Box body
    draw_box_body(img, 11, 14, 10, 9, colors)
    # Heat sink fins on back (left side)
    line(img, 11, 17, 14, 17, METAL_DK)
    line(img, 11, 20, 14, 20, METAL_DK)
    # Visor (angry slit)
    draw_visor(img, CX, 17, 6, colors["hi"])
    # Flamethrower barrel extending right
    rect_fill(img, 21, 16, 6, 3, METAL_MID)
    put(img, 21, 16, METAL_HI)
    # Flared barrel tip
    put(img, 26, 15, METAL_DK)
    put(img, 26, 19, METAL_DK)
    # Pilot flame at barrel tip
    put(img, 27, 16, colors["hi"])
    put(img, 27, 17, colors["mid"])
    put(img, 27, 18, colors["hi"])
    draw_tier_dots(img, tier)
    return img


def _bunsen_attack(base, colors, tier):
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = copy_frame(base)
        # Flame extending horizontally from barrel tip
        length = 4 + i * 2
        width = 3 + i
        draw_flame_horizontal(f, 27, 17, length, colors, width)
        frames.append(f)
    return frames


# ===== T9: Cryogenic Cooler — "Frostbot" =====
def _draw_cryo(colors, tier):
    img = create_sprite(S, S)
    # Narrow treads
    draw_treads(img, CX, 24, 12, {
        "hi": METAL_HI, "mid": METAL_MID, "dk": METAL_DK, "sh": METAL_SH})
    # Tall cylinder body
    draw_cylinder_body(img, CX, 16, 8, 16, colors)
    # Dual sensors
    draw_dual_sensors(img, CX, 11, 3, colors["hi"])
    # Frost crystals on body surface
    frost = (200, 230, 255, 200)
    put(img, 13, 14, frost)
    put(img, 19, 11, frost)
    put(img, 14, 18, frost)
    put(img, 18, 16, frost)
    put(img, 13, 21, frost)
    # Top vent
    rect_fill(img, 15, 7, 2, 2, METAL_DK)
    put(img, 15, 7, METAL_HI)
    # Cold vapor above vent
    put(img, CX, 5, (180, 220, 255, 120))
    put(img, CX - 2, 4, (180, 220, 255, 60))
    put(img, CX + 2, 4, (180, 220, 255, 60))
    draw_tier_dots(img, tier)
    return img


def _cryo_attack(base, colors, tier):
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = copy_frame(base)
        # Expanding cold glow
        r = 6 + i * 2
        alpha = int(100 * (1.0 - i / TOWER_ATTACK_FRAMES))
        glow_circle(f, CX, 12, r, (colors["hi"][0], colors["hi"][1],
                                     colors["hi"][2], alpha))
        # Extra frost crystals
        if i >= 1:
            frost = (200, 230, 255, int(200 * (1.0 - i / TOWER_ATTACK_FRAMES)))
            put(f, 11, 13, frost)
            put(f, 20, 14, frost)
            put(f, 12, 20, frost)
        frames.append(f)
    return frames


# ===== T10: Antibody Injector — "Dartbot" =====
def _draw_antibody(colors, tier):
    img = create_sprite(S, S)
    # Spider legs (nimble)
    draw_spider_legs(img, CX, 23, 5, 2, colors["dk"])
    # Slim cylinder body
    draw_cylinder_body(img, CX, 18, 6, 12, colors)
    # Single targeting eye
    draw_single_eye(img, CX, 15, 2, colors["hi"])
    # Vertical dart barrel pointing up
    draw_weapon_barrel(img, CX, 11, "up", 6, colors)
    put(img, CX, 5, colors["hi"])  # bright barrel tip
    # Ammo dots on body side
    put(img, 19, 16, colors["hi"])
    put(img, 19, 18, colors["mid"])
    put(img, 19, 20, colors["hi"])
    # Small crosshair at barrel tip
    put(img, CX - 2, 5, (colors["hi"][0], colors["hi"][1],
                           colors["hi"][2], 120))
    put(img, CX + 2, 5, (colors["hi"][0], colors["hi"][1],
                           colors["hi"][2], 120))
    put(img, CX, 3, (colors["hi"][0], colors["hi"][1],
                      colors["hi"][2], 120))
    draw_tier_dots(img, tier)
    return img


def _antibody_attack(base, colors, tier):
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = copy_frame(base)
        # Dart shooting upward from barrel tip
        dart_y = 4 - i * 3
        if 0 <= dart_y < S:
            put(f, CX, dart_y, colors["hi"])
            if dart_y + 1 < S:
                put(f, CX, dart_y + 1, colors["mid"])
        frames.append(f)
    return frames


# ===== T11: pH Modulator — "Acidbot" =====
def _draw_ph(colors, tier):
    img = create_sprite(S, S)
    # Spider legs (wide stance)
    draw_spider_legs(img, CX, 23, 7, 2, colors["dk"])
    # Probe arm extending down from body center
    rect_fill(img, 15, 22, 2, 6, colors["mid"])
    put(img, 15, 22, colors["hi"])
    put(img, CX, 28, colors["hi"])  # bright probe tip
    # Angular body (inverted trapezoid — wider top)
    draw_angular_body(img, CX, 16, 12, 8, 12, colors)
    # Green visor
    draw_visor(img, CX, 13, 6, colors["hi"])
    # pH indicator lights
    put(img, 13, 15, (200, 80, 80, 220))   # acid red
    put(img, 19, 15, (80, 80, 200, 220))    # alkaline blue
    # Bubble pixels near probe tip
    put(img, 14, 27, (255, 255, 255, 100))
    put(img, 17, 26, (255, 255, 255, 80))
    draw_tier_dots(img, tier)
    return img


def _ph_attack(base, colors, tier):
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = copy_frame(base)
        # Puddle spreading from probe tip
        pw = 2 + i * 2
        alpha = int(180 * (1.0 - i / TOWER_ATTACK_FRAMES))
        for x in range(CX - pw, CX + pw + 1):
            if 0 <= x < S:
                put(f, x, S - 1, (colors["mid"][0], colors["mid"][1],
                                   colors["mid"][2], alpha))
                if S - 2 >= 0:
                    put(f, x, S - 2, (colors["mid"][0], colors["mid"][1],
                                       colors["mid"][2], alpha // 2))
        frames.append(f)
    return frames


# ===== T12: Solar Cell Array — "Sunbot" =====
def _draw_solar(colors, tier):
    img = create_sprite(S, S)
    # Hover disc
    draw_hover_disc(img, CX, 24, 10, colors["dk"], colors["glow"])
    # Left solar panel wing
    solar_dk = (40, 55, 110, 255)
    solar_grid = (50, 65, 120, 255)
    # Left panel: angled rectangle from upper-left to body
    for row in range(10):
        y = 8 + row
        x_start = 4 + row
        x_end = 12
        rect_fill(img, x_start, y, max(1, x_end - x_start), 1, solar_dk)
    # Grid lines on left panel
    for y in range(10, 17, 3):
        line(img, 6, y, 11, y, solar_grid)
    for x in range(6, 12, 3):
        line(img, x, 8, x + 2, 17, solar_grid)
    # Right panel: mirrored
    for row in range(10):
        y = 8 + row
        x_start = 20
        x_end = 28 - row
        rect_fill(img, x_start, y, max(1, x_end - x_start), 1, solar_dk)
    for y in range(10, 17, 3):
        line(img, 21, y, 26, y, solar_grid)
    for x in range(21, 27, 3):
        line(img, x + 2, 8, x, 17, solar_grid)
    # Small box body (center core)
    draw_box_body(img, 12, 18, 8, 5, colors)
    # Single friendly eye
    draw_single_eye(img, CX, 20, 2, colors["hi"])
    # Center antenna
    draw_antenna(img, CX, 17, 11, colors["hi"])
    # Sun reflection on left panel
    put(img, 6, 9, colors["hi"])
    put(img, 7, 9, colors["hi"])
    draw_tier_dots(img, tier)
    return img


def _solar_attack(base, colors, tier):
    """Solar doesn't attack — energy generation pulse."""
    frames = []
    for i in range(TOWER_ATTACK_FRAMES):
        f = copy_frame(base)
        # Energy sparkle traveling from panel to antenna
        spark_y = 17 - i * 3
        if 0 <= spark_y < S:
            alpha = int(200 * (1.0 - i / TOWER_ATTACK_FRAMES))
            put(f, CX, spark_y, (colors["hi"][0], colors["hi"][1],
                                  colors["hi"][2], alpha))
            if CX - 1 >= 0:
                put(f, CX - 1, spark_y, (colors["hi"][0], colors["hi"][1],
                                          colors["hi"][2], alpha // 2))
        frames.append(f)
    return frames


# ===== Master generation function =====
TOWER_GENERATORS = {
    "halogen_lamp": (_draw_halogen, _halogen_attack),
    "disinfectant_sprayer": (_draw_disinfectant, _spray_attack),
    "centrifuge": (_draw_centrifuge, _centrifuge_attack),
    "microscope_laser": (_draw_laser, _laser_attack),
    "autoclave": (_draw_autoclave, _autoclave_attack),
    "pipette_dropper": (_draw_pipette, _pipette_attack),
    "magnetic_stirrer": (_draw_magnetic, None),
    "bunsen_burner": (_draw_bunsen, _bunsen_attack),
    "cryogenic_cooler": (_draw_cryo, _cryo_attack),
    "antibody_injector": (_draw_antibody, _antibody_attack),
    "ph_modulator": (_draw_ph, _ph_attack),
    "solar_cell_array": (_draw_solar, _solar_attack),
}


def generate_tower(tower_name, tier=0):
    """Generate all animations for a tower at a given tier.
    Returns {anim_name: [frame_images]}."""
    colors = TOWER[tower_name]
    draw_fn, attack_fn = TOWER_GENERATORS[tower_name]
    return _base_and_anims(draw_fn, colors, tier, attack_fn)


def generate_all_towers():
    """Generate sprites for all towers, all tiers.
    Returns {tower_variant_key: {anim_name: [frames]}}."""
    results = {}
    for tower_name in TOWER_GENERATORS:
        # Base tier
        results[f"{tower_name}_base"] = generate_tower(tower_name, 0)
        # Tier 2
        results[f"{tower_name}_tier2"] = generate_tower(tower_name, 1)
        # Path A and B (visually same as tier2 for now, tier dots differ)
        results[f"{tower_name}_path_a"] = generate_tower(tower_name, 2)
        results[f"{tower_name}_path_b"] = generate_tower(tower_name, 2)
    return results
