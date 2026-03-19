"""Shared nanobot part-drawing primitives for tower sprites.

All towers are 32x32 pixels. The design language:
- Modular nanobot parts: legs, sensors, bodies, appendages
- Top-left directional lighting
- 1px dark outline around the silhouette (applied after drawing)
- Tier indicators as small dots at the bottom
"""

import math
from pixel_utils import (
    create_sprite, put, rect_fill, rect_outline, circle_fill, circle_outline,
    line, shade_body, apply_outline, glow_circle, copy_frame, triangle_fill,
)
from palette import (
    OUTLINE, METAL_HI, METAL_MID, METAL_DK, METAL_SH,
    GLASS_HI, GLASS_MID, TRANSPARENT,
)
from config import TOWER_SPRITE_SIZE as S

# Common positions
CX = S // 2   # 16 - center X
CY = S // 2   # 16 - center Y

# ============================================================
# Locomotion
# ============================================================

def draw_spider_legs(img, cx, base_y, spread, count, color):
    """Draw pairs of angled spider legs extending down and outward.
    count = number of pairs (2 or 3). spread = horizontal reach."""
    dk = (max(0, color[0] - 30), max(0, color[1] - 30),
          max(0, color[2] - 30), color[3] if len(color) > 3 else 255)
    for i in range(count):
        # Evenly space attachment points along body edge
        frac = (i + 0.5) / count
        offset_y = int(frac * 4)  # slight vertical stagger
        attach_y = base_y - 2 + offset_y
        foot_y = base_y + 3
        # Left leg
        lx = cx - spread + i * 2
        foot_lx = cx - spread - 2 + i
        line(img, lx, attach_y, foot_lx, foot_y, color)
        put(img, foot_lx, foot_y, dk)
        # Right leg
        rx = cx + spread - i * 2
        foot_rx = cx + spread + 2 - i
        line(img, rx, attach_y, foot_rx, foot_y, color)
        put(img, foot_rx, foot_y, dk)


def draw_stubby_legs(img, cx, base_y, width, color):
    """Draw two short rectangular feet (bipedal) under the body."""
    half = width // 2
    # Left foot
    rect_fill(img, cx - half, base_y, 3, 4, color)
    put(img, cx - half, base_y, METAL_HI)
    # Right foot
    rect_fill(img, cx + half - 2, base_y, 3, 4, color)
    put(img, cx + half - 2, base_y, METAL_HI)


def draw_treads(img, cx, base_y, width, colors):
    """Draw a pair of tank treads with track pattern."""
    half = width // 2
    tread_w = 3
    tread_h = 5
    c = colors if isinstance(colors, dict) else {
        "hi": METAL_HI, "mid": METAL_MID, "dk": METAL_DK, "sh": METAL_SH}
    # Left tread
    lx = cx - half
    shade_body(img, lx, base_y, tread_w, tread_h, c)
    for ty in range(base_y + 1, base_y + tread_h - 1):
        put(img, lx + 1, ty, c["dk"])  # track grooves
    # Right tread
    rx = cx + half - tread_w
    shade_body(img, rx, base_y, tread_w, tread_h, c)
    for ty in range(base_y + 1, base_y + tread_h - 1):
        put(img, rx + 1, ty, c["dk"])
    # Axle connecting treads
    line(img, lx + tread_w, base_y + tread_h - 2,
         rx, base_y + tread_h - 2, c["dk"])


def draw_hover_disc(img, cx, base_y, width, color, glow_color):
    """Draw a thin hovering disc with a glow underneath."""
    half = width // 2
    # Disc body (2px tall)
    rect_fill(img, cx - half, base_y, width, 2, color)
    put(img, cx - half, base_y, METAL_HI)  # highlight left edge
    # Glow underneath (1-2px of soft light)
    for x in range(cx - half + 1, cx + half - 1):
        dist = abs(x - cx)
        alpha = int(glow_color[3] * (1.0 - dist / max(1, half)))
        gc = (glow_color[0], glow_color[1], glow_color[2], max(0, alpha))
        put(img, x, base_y + 2, gc)
        if alpha > 40:
            put(img, x, base_y + 3, (gc[0], gc[1], gc[2], alpha // 2))


# ============================================================
# Sensors
# ============================================================

def draw_single_eye(img, cx, cy, r, lens_color):
    """Draw one round eye/sensor with a dark ring and bright lens."""
    circle_fill(img, cx, cy, r, METAL_DK)
    circle_fill(img, cx, cy, max(1, r - 1), lens_color)
    # Highlight dot (top-left lighting)
    put(img, cx - 1, cy - 1, (255, 255, 255, 200))


def draw_dual_sensors(img, cx, cy, spacing, color):
    """Draw two small sensor dots side by side."""
    half = spacing // 2
    # Left sensor
    put(img, cx - half, cy, METAL_DK)
    put(img, cx - half, cy - 1, color)
    # Right sensor
    put(img, cx + half, cy, METAL_DK)
    put(img, cx + half, cy - 1, color)


def draw_visor(img, cx, cy, width, color):
    """Draw a horizontal slit/visor across the face."""
    half = width // 2
    rect_fill(img, cx - half, cy, width, 2, METAL_DK)
    # Bright inner slit
    for x in range(cx - half + 1, cx + half - 1):
        put(img, x, cy, color)
    # Center glow
    put(img, cx, cy, (min(255, color[0] + 40), min(255, color[1] + 40),
                       min(255, color[2] + 40), 255))


# ============================================================
# Body Types
# ============================================================

def draw_dome_body(img, cx, cy, r, colors):
    """Draw a dome/hemisphere body with shading."""
    circle_fill(img, cx, cy, r, colors["mid"])
    # Highlight arc (top-left)
    circle_fill(img, cx - 1, cy - 1, max(1, r - 2), colors["hi"])
    circle_outline(img, cx, cy, r, colors["dk"])


def draw_box_body(img, x, y, w, h, colors):
    """Draw a rectangular chassis with shaded edges."""
    shade_body(img, x, y, w, h, colors)


def draw_angular_body(img, cx, cy, top_w, bot_w, h, colors):
    """Draw a trapezoidal body (variable width top vs bottom)."""
    half_h = h // 2
    top_y = cy - half_h
    for row in range(h):
        frac = row / max(1, h - 1)
        w = int(top_w + (bot_w - top_w) * frac)
        x_start = cx - w // 2
        c = colors["mid"]
        if row == 0:
            c = colors["hi"]
        elif row == h - 1:
            c = colors["dk"]
        for x in range(w):
            px = x_start + x
            if x == 0:
                put(img, px, top_y + row, colors["hi"])
            elif x == w - 1:
                put(img, px, top_y + row, colors["dk"])
            else:
                put(img, px, top_y + row, c)


def draw_cylinder_body(img, cx, cy, w, h, colors):
    """Draw a cylindrical tower body with highlight stripe."""
    x = cx - w // 2
    y = cy - h // 2
    shade_body(img, x, y, w, h, colors)
    # Vertical highlight stripe (1px wide, 1/3 from left)
    stripe_x = x + w // 3
    for py in range(y + 1, y + h - 1):
        put(img, stripe_x, py, colors["hi"])


# ============================================================
# Appendages
# ============================================================

def draw_antenna(img, x, y, height, tip_color):
    """Draw a thin 1px antenna going up with a bright tip dot."""
    for py in range(y - height, y):
        put(img, x, py, METAL_MID)
    put(img, x, y - height, tip_color)


def draw_weapon_barrel(img, cx, cy, direction, length, colors):
    """Draw a small barrel/cannon pointing in a direction. 2px wide."""
    c = colors if isinstance(colors, tuple) else colors["mid"]
    hi = METAL_HI
    if direction == "up":
        rect_fill(img, cx - 1, cy - length, 2, length, c)
        put(img, cx - 1, cy - length, hi)
    elif direction == "right":
        rect_fill(img, cx, cy - 1, length, 2, c)
        put(img, cx, cy - 1, hi)
    elif direction == "down":
        rect_fill(img, cx - 1, cy, 2, length, c)
        put(img, cx - 1, cy, hi)
    elif direction == "left":
        rect_fill(img, cx - length, cy - 1, length, 2, c)
        put(img, cx - length, cy - 1, hi)


def draw_dish(img, cx, cy, r, facing, colors):
    """Draw a parabolic dish (half-circle arc). facing: 'up' or 'right'."""
    c = colors["mid"] if isinstance(colors, dict) else colors
    if facing == "up":
        for angle_deg in range(180, 361):
            angle = math.radians(angle_deg)
            px = int(cx + r * math.cos(angle))
            py = int(cy + r * math.sin(angle))
            put(img, px, py, c)
        # Fill inner area lightly
        for px in range(cx - r + 1, cx + r):
            put(img, px, cy, METAL_DK)
    elif facing == "right":
        for angle_deg in range(-90, 91):
            angle = math.radians(angle_deg)
            px = int(cx + r * math.cos(angle))
            py = int(cy + r * math.sin(angle))
            put(img, px, py, c)


def draw_turbine(img, cx, cy, r, colors):
    """Draw a spinning fan/rotor: circle + radial blades + hub."""
    c = colors["hi"] if isinstance(colors, dict) else colors
    dk = colors["dk"] if isinstance(colors, dict) else METAL_DK
    circle_outline(img, cx, cy, r, dk)
    # 3 blades
    for i in range(3):
        angle = i * (2 * math.pi / 3)
        ex = int(cx + r * math.cos(angle))
        ey = int(cy + r * math.sin(angle))
        line(img, cx, cy, ex, ey, c)
    # Hub
    circle_fill(img, cx, cy, 1, METAL_HI)


# ============================================================
# Kept from original (used by specific towers/animations)
# ============================================================

def draw_tier_dots(img, tier):
    """Draw tier indicator dots at bottom of sprite.
    tier 0 = base (no dots), 1 = T2 (1 dot), 2+ = paths (2 dots)."""
    if tier <= 0:
        return
    dot_y = S - 1
    white = (220, 220, 240, 255)
    if tier == 1:
        put(img, CX, dot_y, white)
    elif tier >= 2:
        put(img, CX - 1, dot_y, white)
        put(img, CX + 1, dot_y, white)


def draw_spinning_blades(img, cx, cy, r, color, angle_offset=0):
    """Draw centrifuge-style spinning blades at a rotation offset."""
    for i in range(3):
        angle = angle_offset + i * (2 * math.pi / 3)
        ex = int(cx + r * math.cos(angle))
        ey = int(cy + r * math.sin(angle))
        line(img, cx, cy, ex, ey, color)
        put(img, ex, ey, color)


def draw_flame(img, cx, y_base, height, colors, width=5):
    """Draw a flame shape (cone narrowing upward with color gradient)."""
    for y in range(height):
        frac = y / max(1, height - 1)
        w = max(1, int(width * (1 - frac * 0.8)))
        if frac < 0.3:
            c = colors["sh"]
        elif frac < 0.6:
            c = colors["dk"]
        elif frac < 0.8:
            c = colors["mid"]
        else:
            c = colors["hi"]
        for x in range(-w // 2, w // 2 + 1):
            put(img, cx + x, y_base - y, c)


def draw_flame_horizontal(img, x_base, cy, length, colors, width=5):
    """Draw a horizontal flame extending rightward."""
    for x in range(length):
        frac = x / max(1, length - 1)
        w = max(1, int(width * (1 - frac * 0.8)))
        if frac < 0.3:
            c = colors["sh"]
        elif frac < 0.6:
            c = colors["dk"]
        elif frac < 0.8:
            c = colors["mid"]
        else:
            c = colors["hi"]
        for y in range(-w // 2, w // 2 + 1):
            put(img, x_base + x, cy + y, c)


def draw_droplet(img, cx, cy, color):
    """Draw a small droplet shape (3x5 pixels)."""
    put(img, cx, cy - 2, color)
    put(img, cx - 1, cy - 1, color)
    put(img, cx, cy - 1, color)
    put(img, cx + 1, cy - 1, color)
    put(img, cx - 1, cy, color)
    put(img, cx, cy, color)
    put(img, cx + 1, cy, color)
    put(img, cx, cy + 1, color)


# ============================================================
# Animation Generators (unchanged)
# ============================================================

def make_idle_pulse(base_img, frame_count, glow_color):
    """Generate idle frames by pulsing a glow effect."""
    frames = []
    for i in range(frame_count):
        frame = copy_frame(base_img)
        phase = (i / frame_count) * 2 * math.pi
        intensity = 0.5 + 0.5 * math.sin(phase)
        alpha = int(glow_color[3] * intensity)
        gc = (glow_color[0], glow_color[1], glow_color[2], alpha)
        glow_circle(frame, CX, CY - 2, 10, gc)
        frames.append(frame)
    return frames


def make_placement_frames(base_img, frame_count):
    """Generate placement animation: scale up from small to full size."""
    from PIL import Image
    frames = []
    for i in range(frame_count):
        frac = (i + 1) / frame_count
        new_w = max(1, int(base_img.width * frac))
        new_h = max(1, int(base_img.height * frac))
        scaled = base_img.resize((new_w, new_h), Image.NEAREST)
        frame = create_sprite(base_img.width, base_img.height)
        ox = (base_img.width - new_w) // 2
        oy = (base_img.height - new_h) // 2
        frame.paste(scaled, (ox, oy), scaled)
        frames.append(frame)
    return frames


def make_destruction_frames(base_img, frame_count):
    """Generate destruction: flash white then fade to scattered pixels."""
    from pixel_utils import tint
    import random
    frames = []
    for i in range(frame_count):
        frac = i / max(1, frame_count - 1)
        if frac < 0.3:
            frame = tint(base_img, (255, 255, 255, 255), frac * 2)
        else:
            fade = 1.0 - (frac - 0.3) / 0.7
            frame = base_img.copy()
            pixels = frame.load()
            random.seed(42 + i)
            for y in range(frame.height):
                for x in range(frame.width):
                    r, g, b, a = pixels[x, y]
                    if a > 0 and random.random() > fade:
                        pixels[x, y] = (0, 0, 0, 0)
                    elif a > 0:
                        pixels[x, y] = (r, g, b, int(a * fade))
        frames.append(frame)
    return frames


def make_powerdown_frames(base_img, frame_count):
    """Generate power-down: desaturate to grey."""
    from pixel_utils import desaturate
    frames = []
    for i in range(frame_count):
        frac = (i + 1) / frame_count
        frame = desaturate(base_img, frac * 0.8)
        frames.append(frame)
    return frames
