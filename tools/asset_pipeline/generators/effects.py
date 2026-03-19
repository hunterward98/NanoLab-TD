"""Generate effect sprites: projectiles, zones, status icons.

Projectiles: 8x8
Status icons: 16x16
Zone overlays: 32x32
"""

import math
from pixel_utils import (
    create_sprite, put, rect_fill, circle_fill, circle_outline, line,
    glow_circle, apply_outline,
)
from palette import STATUS, OUTLINE, TOWER


def _draw_projectile_dart(color):
    """8x8 antibody dart projectile."""
    img = create_sprite(8, 8)
    # Arrow shape pointing right
    put(img, 2, 3, color)
    put(img, 2, 4, color)
    rect_fill(img, 3, 3, 3, 2, color)
    put(img, 6, 3, color)
    put(img, 6, 4, color)
    # Tip
    put(img, 7, 3, (255, 255, 255, 200))
    return img


def _draw_projectile_droplet(color):
    """8x8 chemical droplet projectile."""
    img = create_sprite(8, 8)
    put(img, 4, 1, color)
    put(img, 3, 2, color)
    put(img, 4, 2, color)
    put(img, 5, 2, color)
    put(img, 3, 3, color)
    put(img, 4, 3, color)
    put(img, 5, 3, color)
    put(img, 3, 4, color)
    put(img, 4, 4, color)
    put(img, 5, 4, color)
    put(img, 4, 5, color)
    return img


def _draw_projectile_beam_segment(color):
    """8x8 beam segment for laser."""
    img = create_sprite(8, 8)
    rect_fill(img, 0, 3, 8, 2, color)
    # Glow
    for x in range(8):
        put(img, x, 2, (color[0], color[1], color[2], 80))
        put(img, x, 5, (color[0], color[1], color[2], 80))
    return img


def _draw_zone_acid():
    """32x32 acid puddle zone overlay."""
    img = create_sprite(32, 32)
    cx, cy = 16, 16
    color = (120, 200, 50, 120)
    dk = (80, 150, 30, 100)
    # Irregular puddle shape
    for py in range(-10, 11):
        for px in range(-12, 13):
            dist = math.sqrt(px * px + py * py * 1.4)
            if dist < 11:
                noise = (px * 7 + py * 13) % 4
                if noise < 3:
                    c = color if dist < 8 else dk
                    put(img, cx + px, cy + py, c)
    # Bubbles
    put(img, cx - 3, cy - 2, (160, 240, 80, 150))
    put(img, cx + 4, cy + 1, (160, 240, 80, 130))
    return img


def _draw_zone_cryo():
    """32x32 frozen ground zone overlay."""
    img = create_sprite(32, 32)
    cx, cy = 16, 16
    color = (150, 220, 255, 100)
    # Frost pattern
    for py in range(-10, 11):
        for px in range(-10, 11):
            dist = math.sqrt(px * px + py * py)
            if dist < 10:
                noise = abs((px * 11 + py * 7) % 5)
                if noise < 3:
                    alpha = int(100 * (1.0 - dist / 10))
                    put(img, cx + px, cy + py,
                        (color[0], color[1], color[2], alpha))
    # Ice crystals
    for angle in range(0, 360, 60):
        rad = math.radians(angle)
        for r in range(3, 8):
            px = int(cx + r * math.cos(rad))
            py = int(cy + r * math.sin(rad))
            put(img, px, py, (200, 240, 255, 120))
    return img


def _draw_zone_steam():
    """32x32 steam/fumigation cloud zone."""
    img = create_sprite(32, 32)
    cx, cy = 16, 16
    # Wispy cloud
    for py in range(-10, 11):
        for px in range(-12, 13):
            dist = math.sqrt(px * px + py * py)
            if dist < 11:
                noise = (px * 3 + py * 5 + px * py) % 7
                if noise < 4:
                    alpha = int(60 * (1.0 - dist / 11))
                    put(img, cx + px, cy + py, (200, 210, 220, alpha))
    return img


def _draw_zone_fire():
    """32x32 fire/burn zone overlay."""
    img = create_sprite(32, 32)
    cx, cy = 16, 16
    for py in range(-8, 9):
        for px in range(-8, 9):
            dist = math.sqrt(px * px + py * py)
            if dist < 8:
                frac = dist / 8
                if frac < 0.3:
                    c = (255, 240, 100, 80)
                elif frac < 0.6:
                    c = (255, 160, 40, 60)
                else:
                    c = (200, 60, 20, 40)
                noise = (px * 7 + py * 3) % 3
                if noise < 2:
                    put(img, cx + px, cy + py, c)
    return img


def _draw_status_icon(name, color):
    """16x16 status effect icon."""
    img = create_sprite(16, 16)
    if name == "slow":
        # Downward arrow
        line(img, 8, 3, 8, 11, color)
        line(img, 5, 8, 8, 11, color)
        line(img, 11, 8, 8, 11, color)
    elif name == "dot":
        # Flame
        put(img, 8, 4, (255, 200, 50, 255))
        put(img, 7, 5, color)
        put(img, 8, 5, color)
        put(img, 9, 5, color)
        put(img, 7, 6, color)
        put(img, 8, 6, color)
        put(img, 9, 6, color)
        put(img, 8, 7, color)
    elif name == "frozen":
        # Snowflake
        line(img, 8, 3, 8, 13, color)
        line(img, 3, 8, 13, 8, color)
        line(img, 5, 5, 11, 11, color)
        line(img, 11, 5, 5, 11, color)
    elif name == "marked":
        # Target
        circle_outline(img, 8, 8, 4, color)
        put(img, 8, 8, color)
    elif name == "sterilized":
        # Sparkle
        line(img, 8, 3, 8, 13, color)
        line(img, 3, 8, 13, 8, color)
        put(img, 6, 6, color)
        put(img, 10, 6, color)
        put(img, 6, 10, color)
        put(img, 10, 10, color)
    elif name == "catalyzed":
        # Swirl
        circle_outline(img, 8, 8, 4, color)
        circle_outline(img, 8, 8, 2, color)
    elif name == "shielded":
        # Shield shape
        circle_fill(img, 8, 7, 4, (color[0], color[1], color[2], 100))
        circle_outline(img, 8, 7, 4, color)
    elif name == "burning":
        # Fire
        put(img, 8, 3, (255, 240, 100, 255))
        for y in range(4, 8):
            w = 4 - (y - 4)
            for x in range(8 - w, 8 + w + 1):
                put(img, x, y, color)
    apply_outline(img, OUTLINE)
    return img


def generate_all_effects():
    """Generate all effect sprites.
    Returns {name: image}."""
    effects = {}

    # Projectiles
    effects["proj_dart"] = _draw_projectile_dart(TOWER["antibody_injector"]["mid"])
    effects["proj_droplet_green"] = _draw_projectile_droplet(
        TOWER["disinfectant_sprayer"]["mid"])
    effects["proj_droplet_purple"] = _draw_projectile_droplet(
        TOWER["pipette_dropper"]["mid"])
    effects["proj_beam_red"] = _draw_projectile_beam_segment(
        TOWER["microscope_laser"]["mid"])
    effects["proj_beam_uv"] = _draw_projectile_beam_segment(
        TOWER["halogen_lamp"]["mid"])

    # Zone overlays
    effects["zone_acid"] = _draw_zone_acid()
    effects["zone_cryo"] = _draw_zone_cryo()
    effects["zone_steam"] = _draw_zone_steam()
    effects["zone_fire"] = _draw_zone_fire()

    # Status icons
    for name, color in STATUS.items():
        effects[f"status_{name}"] = _draw_status_icon(name, color)

    return effects
