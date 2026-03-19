"""Shared enemy drawing primitives and base shapes.

All enemies are 16x16 pixels. Design language:
- Organic shapes (blobs, rods, spirals)
- Tier-based color intensity (muted T1 -> vibrant T5)
- Dark outline, slight top-left highlight
- Appendages (flagella, spikes, cilia) for visual interest
"""

import math
from PIL import Image
from pixel_utils import (
    create_sprite, put, rect_fill, circle_fill, circle_outline, line,
    apply_outline, copy_frame, glow_circle, tint,
)
from palette import ENEMY_TIER, ENEMY_ACCENT, OUTLINE
from config import ENEMY_SPRITE_SIZE as S, ENEMY_TIERS

CX = S // 2  # 8
CY = S // 2  # 8


def get_enemy_colors(enemy_name):
    """Get the 4-shade palette for an enemy based on tier + accent."""
    tier = ENEMY_TIERS.get(enemy_name, 1)
    base = ENEMY_TIER[tier]
    accent = ENEMY_ACCENT.get(enemy_name)
    if accent:
        # Blend accent into the tier base
        return {
            "hi": _blend(base["hi"], accent, 0.3),
            "mid": _blend(base["mid"], accent, 0.5),
            "dk": _blend(base["dk"], accent, 0.3),
            "sh": _blend(base["sh"], accent, 0.2),
        }
    return base


def _blend(c1, c2, factor):
    """Blend two RGBA colors."""
    return tuple(int(a + (b - a) * factor) for a, b in zip(c1, c2))


def draw_virus_blob(img, cx, cy, r, colors):
    """Draw a round virus body with surface bumps."""
    circle_fill(img, cx, cy, r, colors["mid"])
    # Highlight
    circle_fill(img, cx - 1, cy - 1, max(1, r - 2), colors["hi"])
    # Dark edge on bottom-right
    for angle_deg in range(135, 315):
        angle = math.radians(angle_deg)
        px = int(cx + r * math.cos(angle))
        py = int(cy + r * math.sin(angle))
        put(img, px, py, colors["dk"])


def draw_virus_spikes(img, cx, cy, r, count, colors, length=2):
    """Draw spikes radiating from a virus body."""
    for i in range(count):
        angle = (i / count) * 2 * math.pi
        x1 = int(cx + r * math.cos(angle))
        y1 = int(cy + r * math.sin(angle))
        x2 = int(cx + (r + length) * math.cos(angle))
        y2 = int(cy + (r + length) * math.sin(angle))
        line(img, x1, y1, x2, y2, colors["dk"])
        put(img, x2, y2, colors["hi"])


def draw_bacteria_rod(img, cx, cy, w, h, colors):
    """Draw an elongated rod-shaped bacterium."""
    # Main body
    rect_fill(img, cx - w // 2, cy - h // 2, w, h, colors["mid"])
    # Rounded caps (circles at top and bottom)
    cap_r = w // 2
    circle_fill(img, cx, cy - h // 2, cap_r, colors["mid"])
    circle_fill(img, cx, cy + h // 2, cap_r, colors["mid"])
    # Highlight stripe
    for y in range(cy - h // 2, cy + h // 2 + 1):
        put(img, cx - w // 3, y, colors["hi"])


def draw_bacteria_coccus(img, cx, cy, r, colors):
    """Draw a spherical bacterium (coccus)."""
    circle_fill(img, cx, cy, r, colors["mid"])
    circle_fill(img, cx - 1, cy - 1, max(1, r - 1), colors["hi"])


def draw_flagellum(img, start_x, start_y, length, direction, color):
    """Draw a wavy flagellum tail."""
    x, y = start_x, start_y
    for i in range(length):
        offset = int(math.sin(i * 1.5) * 1.5)
        if direction == "right":
            put(img, x + i, y + offset, color)
        elif direction == "left":
            put(img, x - i, y + offset, color)
        elif direction == "down":
            put(img, x + offset, y + i, color)
        elif direction == "up":
            put(img, x + offset, y - i, color)


def draw_cilia(img, cx, cy, r, count, colors):
    """Draw small cilia (hair-like) around the body."""
    for i in range(count):
        angle = (i / count) * 2 * math.pi
        x1 = int(cx + r * math.cos(angle))
        y1 = int(cy + r * math.sin(angle))
        x2 = int(cx + (r + 1) * math.cos(angle))
        y2 = int(cy + (r + 1) * math.sin(angle))
        put(img, x2, y2, colors["dk"])


def draw_eye(img, x, y, size=1):
    """Draw a small eye/nucleus dot."""
    put(img, x, y, (30, 30, 40, 255))
    if size > 1:
        put(img, x + 1, y, (30, 30, 40, 255))


def draw_shield_bubble(img, cx, cy, r, color=(100, 200, 255, 100)):
    """Draw a translucent shield bubble around the enemy."""
    circle_outline(img, cx, cy, r, color)
    # Highlight
    put(img, cx - r + 1, cy - 1, (200, 230, 255, 150))


def draw_armor_plates(img, cx, cy, r, colors):
    """Draw armor plates (darker segments) on the body."""
    # Cross-hatch pattern
    for i in range(-r, r + 1, 3):
        if abs(i) < r:
            put(img, cx + i, cy, colors["sh"])
            put(img, cx, cy + i, colors["sh"])


def make_move_frames(draw_fn, enemy_name, frame_count):
    """Generate movement animation frames with subtle wobble."""
    colors = get_enemy_colors(enemy_name)
    frames = []
    for i in range(frame_count):
        img = create_sprite(S, S)
        # Slight vertical bob
        phase = (i / frame_count) * 2 * math.pi
        bob = int(math.sin(phase) * 1)
        draw_fn(img, CX, CY + bob, colors)
        apply_outline(img, OUTLINE)
        frames.append(img)
    return frames


def make_death_frames(base_frame, frame_count):
    """Generate death animation: flash, then scatter pixels."""
    import random
    frames = []
    for i in range(frame_count):
        frac = i / max(1, frame_count - 1)
        if frac < 0.2:
            # Flash white
            frame = tint(base_frame, (255, 255, 255, 255), frac * 3)
        else:
            # Dissolve
            frame = base_frame.copy()
            pixels = frame.load()
            fade = 1.0 - (frac - 0.2) / 0.8
            random.seed(100 + i)
            for y in range(frame.height):
                for x in range(frame.width):
                    r, g, b, a = pixels[x, y]
                    if a > 0 and random.random() > fade:
                        pixels[x, y] = (0, 0, 0, 0)
                    elif a > 0:
                        pixels[x, y] = (r, g, b, int(a * fade))
        frames.append(frame)
    return frames


def make_special_frames(base_frame, flash_color, frame_count):
    """Generate special ability frames: color flash + pulse."""
    frames = []
    for i in range(frame_count):
        frac = i / max(1, frame_count - 1)
        intensity = math.sin(frac * math.pi)
        frame = tint(base_frame, flash_color, intensity * 0.5)
        frames.append(frame)
    return frames
