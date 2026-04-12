"""Low-level pixel art drawing primitives built on Pillow."""

from PIL import Image, ImageDraw
import math
import random


def create_sprite(w, h):
    """Create a transparent RGBA canvas."""
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def put(img, x, y, color):
    """Set a single pixel with bounds checking."""
    if 0 <= x < img.width and 0 <= y < img.height and color[3] > 0:
        img.putpixel((x, y), color)


def rect_fill(img, x, y, w, h, color):
    """Draw a filled rectangle."""
    for py in range(y, y + h):
        for px in range(x, x + w):
            put(img, px, py, color)


def rect_outline(img, x, y, w, h, color):
    """Draw a 1px rectangle outline."""
    for px in range(x, x + w):
        put(img, px, y, color)
        put(img, px, y + h - 1, color)
    for py in range(y, y + h):
        put(img, x, py, color)
        put(img, x + w - 1, py, color)


def circle_fill(img, cx, cy, r, color):
    """Draw a filled circle (pixel-perfect midpoint algorithm)."""
    for py in range(cy - r, cy + r + 1):
        for px in range(cx - r, cx + r + 1):
            dx, dy = px - cx, py - cy
            if dx * dx + dy * dy <= r * r:
                put(img, px, py, color)


def circle_outline(img, cx, cy, r, color):
    """Draw a circle outline using midpoint algorithm."""
    x, y = r, 0
    d = 1 - r
    while x >= y:
        for sx, sy in [(x, y), (y, x), (-x, y), (-y, x),
                        (x, -y), (y, -x), (-x, -y), (-y, -x)]:
            put(img, cx + sx, cy + sy, color)
        y += 1
        if d < 0:
            d += 2 * y + 1
        else:
            x -= 1
            d += 2 * (y - x) + 1


def line(img, x1, y1, x2, y2, color):
    """Bresenham line drawing."""
    dx = abs(x2 - x1)
    dy = abs(y2 - y1)
    sx = 1 if x1 < x2 else -1
    sy = 1 if y1 < y2 else -1
    err = dx - dy
    while True:
        put(img, x1, y1, color)
        if x1 == x2 and y1 == y2:
            break
        e2 = 2 * err
        if e2 > -dy:
            err -= dy
            x1 += sx
        if e2 < dx:
            err += dx
            y1 += sy


def triangle_fill(img, x1, y1, x2, y2, x3, y3, color):
    """Fill a triangle using scanline."""
    min_y = max(0, min(y1, y2, y3))
    max_y = min(img.height - 1, max(y1, y2, y3))
    for y in range(min_y, max_y + 1):
        xs = []
        edges = [(x1, y1, x2, y2), (x2, y2, x3, y3), (x3, y3, x1, y1)]
        for ax, ay, bx, by in edges:
            if ay == by:
                continue
            if min(ay, by) <= y <= max(ay, by):
                t = (y - ay) / (by - ay)
                xs.append(int(ax + t * (bx - ax)))
        if len(xs) >= 2:
            xs.sort()
            for px in range(xs[0], xs[-1] + 1):
                put(img, px, y, color)


def apply_outline(img, color=(15, 15, 20, 255)):
    """Add a 1px dark outline around all non-transparent pixels."""
    w, h = img.size
    pixels = img.load()
    outline_pixels = set()

    for y in range(h):
        for x in range(w):
            if pixels[x, y][3] > 0:
                for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and pixels[nx, ny][3] == 0:
                        outline_pixels.add((nx, ny))

    for x, y in outline_pixels:
        pixels[x, y] = color
    return img


def apply_shadow(img, offset=(1, 1), color=(0, 0, 0, 60)):
    """Add a drop shadow behind the sprite."""
    w, h = img.size
    result = create_sprite(w, h)
    src = img.load()
    dst = result.load()

    ox, oy = offset
    for y in range(h):
        for x in range(w):
            if src[x, y][3] > 0:
                sx, sy = x + ox, y + oy
                if 0 <= sx < w and 0 <= sy < h and src[sx, sy][3] == 0:
                    dst[sx, sy] = color

    result.paste(img, (0, 0), img)
    return result


def tint(img, color, factor=0.5):
    """Tint an image toward a color by factor (0=unchanged, 1=full tint)."""
    result = img.copy()
    pixels = result.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = pixels[x, y]
            if a > 0:
                pixels[x, y] = (
                    int(r + (color[0] - r) * factor),
                    int(g + (color[1] - g) * factor),
                    int(b + (color[2] - b) * factor),
                    a,
                )
    return result


def desaturate(img, factor=0.7):
    """Desaturate an image (for power-down state)."""
    result = img.copy()
    pixels = result.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = pixels[x, y]
            if a > 0:
                grey = int(0.3 * r + 0.59 * g + 0.11 * b)
                pixels[x, y] = (
                    int(r + (grey - r) * factor),
                    int(g + (grey - g) * factor),
                    int(b + (grey - b) * factor),
                    a,
                )
    return result


def glow_circle(img, cx, cy, r, color):
    """Draw a soft radial glow (alpha fades with distance)."""
    for py in range(cy - r, cy + r + 1):
        for px in range(cx - r, cx + r + 1):
            dx, dy = px - cx, py - cy
            dist = math.sqrt(dx * dx + dy * dy)
            if dist <= r and 0 <= px < img.width and 0 <= py < img.height:
                alpha = int(color[3] * (1.0 - dist / r))
                if alpha > 0:
                    existing = img.getpixel((px, py))
                    if existing[3] == 0:
                        img.putpixel((px, py), (color[0], color[1], color[2], alpha))


def shade_body(img, x, y, w, h, colors):
    """Draw a shaded rectangle with top-left highlight and bottom-right shadow.
    colors = {'hi': ..., 'mid': ..., 'dk': ..., 'sh': ...}"""
    rect_fill(img, x, y, w, h, colors["mid"])
    # Highlight top and left edges
    for px in range(x, x + w):
        put(img, px, y, colors["hi"])
    for py in range(y, y + h):
        put(img, x, py, colors["hi"])
    # Dark right and bottom edges
    for px in range(x, x + w):
        put(img, px, y + h - 1, colors["dk"])
    for py in range(y, y + h):
        put(img, x + w - 1, py, colors["dk"])
    # Shadow corner
    put(img, x + w - 1, y + h - 1, colors["sh"])


def copy_frame(img):
    """Return a copy of a sprite image."""
    return img.copy()


def save_png(img, path):
    """Save image as PNG with no compression artifacts."""
    img.save(path, "PNG")


# ---------------------------------------------------------------------------
# Animation-specific primitives (used by derive_attack_animations.py)
# ---------------------------------------------------------------------------

def offset_sprite(img, dx, dy):
    """Shift all non-transparent pixels by (dx, dy). Returns a new image."""
    result = create_sprite(img.width, img.height)
    pixels = img.load()
    out = result.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            if pixels[x, y][3] == 0:
                continue
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h:
                out[nx, ny] = pixels[x, y]
    return result


def additive_glow(base, overlay):
    """Composite overlay onto base using additive blending for glow effects."""
    result = base.copy()
    bp = result.load()
    op = overlay.load()
    w, h = base.size
    for y in range(h):
        for x in range(w):
            or_, og, ob, oa = op[x, y]
            if oa == 0:
                continue
            br, bg, bb, ba = bp[x, y]
            alpha = oa / 255.0
            bp[x, y] = (
                min(255, int(br + or_ * alpha)),
                min(255, int(bg + og * alpha)),
                min(255, int(bb + ob * alpha)),
                max(ba, oa),
            )
    return result


def radial_glow_img(size, cx, cy, radius, color, intensity=1.0):
    """Create a soft radial glow on a transparent image."""
    img = create_sprite(size, size)
    pixels = img.load()
    r, g, b = color[0], color[1], color[2]
    for py in range(size):
        for px in range(size):
            dist = math.sqrt((px - cx) ** 2 + (py - cy) ** 2)
            if dist < radius:
                falloff = 1.0 - (dist / radius)
                alpha = int(255 * falloff * falloff * intensity)
                alpha = min(255, max(0, alpha))
                pixels[px, py] = (r, g, b, alpha)
    return img


def cone_fill_img(size, cx, cy, angle, spread, length, color, intensity=1.0):
    """Draw a filled cone from (cx, cy) outward at angle with given spread.

    angle and spread are in radians.
    """
    img = create_sprite(size, size)
    pixels = img.load()
    r, g, b = color[0], color[1], color[2]
    half_spread = spread / 2.0
    for py in range(size):
        for px in range(size):
            dx = px - cx
            dy = py - cy
            dist = math.sqrt(dx * dx + dy * dy)
            if dist < 1.0 or dist > length:
                continue
            px_angle = math.atan2(dy, dx)
            diff = abs(_angle_diff(px_angle, angle))
            if diff <= half_spread:
                falloff = 1.0 - (dist / length) * 0.5
                angular = 1.0 - (diff / half_spread) * 0.4
                alpha = int(255 * falloff * angular * intensity)
                alpha = min(255, max(0, alpha))
                pixels[px, py] = (r, g, b, alpha)
    return img


def arc_segment_img(size, cx, cy, radius, start_angle, end_angle, color,
                    thickness=1, intensity=1.0):
    """Draw an arc segment (partial ring) on a transparent image."""
    img = create_sprite(size, size)
    pixels = img.load()
    r, g, b = color[0], color[1], color[2]
    for py in range(size):
        for px in range(size):
            dx = px - cx
            dy = py - cy
            dist = math.sqrt(dx * dx + dy * dy)
            if abs(dist - radius) > thickness:
                continue
            px_angle = math.atan2(dy, dx)
            if _angle_in_range(px_angle, start_angle, end_angle):
                ring_falloff = 1.0 - abs(dist - radius) / max(thickness, 1)
                alpha = int(255 * ring_falloff * intensity)
                alpha = min(255, max(0, alpha))
                pixels[px, py] = (r, g, b, alpha)
    return img


def ring_outline_img(size, cx, cy, radius, color, thickness=1, intensity=1.0):
    """Draw a full ring outline at given radius."""
    return arc_segment_img(size, cx, cy, radius, -math.pi, math.pi,
                           color, thickness, intensity)


def lightning_branch_img(size, x1, y1, x2, y2, color, seed=0,
                         branch_prob=0.3):
    """Draw a jagged lightning line from (x1,y1) to (x2,y2) with branches."""
    img = create_sprite(size, size)
    rng = random.Random(seed)
    _draw_bolt_segment(img, x1, y1, x2, y2, color, rng, branch_prob, depth=0)
    return img


def _draw_bolt_segment(img, x1, y1, x2, y2, color, rng, branch_prob, depth):
    """Recursively draw a jagged lightning segment."""
    if depth > 3:
        return
    draw = ImageDraw.Draw(img)
    dx = x2 - x1
    dy = y2 - y1
    dist = math.sqrt(dx * dx + dy * dy)
    if dist < 2:
        draw.point((x1, y1), fill=color)
        return

    steps = max(2, int(dist / 3))
    points = [(x1, y1)]
    for i in range(1, steps):
        t = i / steps
        mx = int(x1 + dx * t + rng.randint(-2, 2))
        my = int(y1 + dy * t + rng.randint(-2, 2))
        mx = max(0, min(img.width - 1, mx))
        my = max(0, min(img.height - 1, my))
        points.append((mx, my))
    points.append((x2, y2))

    for i in range(len(points) - 1):
        draw.line([points[i], points[i + 1]], fill=color, width=1)

    if depth < 2:
        for i in range(1, len(points) - 1):
            if rng.random() < branch_prob:
                bx = max(0, min(img.width - 1, points[i][0] + rng.randint(-4, 4)))
                by = max(0, min(img.height - 1, points[i][1] + rng.randint(-4, 4)))
                fade = (max(0, color[0] - 40), max(0, color[1] - 40),
                        max(0, color[2] - 40), color[3] if len(color) == 4 else 255)
                _draw_bolt_segment(img, points[i][0], points[i][1],
                                   bx, by, fade, rng, branch_prob * 0.5, depth + 1)


def scatter_pixels(img, frame_frac, seed=0, fade=True):
    """Scatter non-transparent pixels outward from center.

    frame_frac: 0.0 (no scatter) to 1.0 (maximum scatter).
    """
    w, h = img.size
    cx, cy = w // 2, h // 2
    result = create_sprite(w, h)
    pixels = img.load()
    out = result.load()
    rng = random.Random(seed)

    for y in range(h):
        for x in range(w):
            r, g, b, a = pixels[x, y]
            if a == 0:
                continue
            dx = x - cx
            dy = y - cy
            dist = math.sqrt(dx * dx + dy * dy) + 0.001
            velocity = frame_frac * (2.0 + rng.random() * 3.0)
            nx = int(x + (dx / dist) * velocity)
            ny = int(y + (dy / dist) * velocity)
            if 0 <= nx < w and 0 <= ny < h:
                alpha = a
                if fade:
                    alpha = int(a * (1.0 - frame_frac * 0.7))
                out[nx, ny] = (r, g, b, max(0, alpha))
    return result


def white_flash(img, intensity):
    """Apply a white flash overlay to all non-transparent pixels."""
    result = img.copy()
    pixels = result.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = pixels[x, y]
            if a == 0:
                continue
            pixels[x, y] = (
                min(255, int(r + (255 - r) * intensity)),
                min(255, int(g + (255 - g) * intensity)),
                min(255, int(b + (255 - b) * intensity)),
                a,
            )
    return result


def tint_pixels(img, color, strength):
    """Tint all non-transparent pixels toward a color."""
    return tint(img, color, strength)


def draw_droplet(size, cx, cy, radius, color):
    """Draw a small teardrop/droplet shape."""
    img = create_sprite(size, size)
    draw = ImageDraw.Draw(img)
    draw.ellipse(
        [cx - radius, cy - radius, cx + radius, cy + radius],
        fill=color,
    )
    if radius >= 2:
        draw.point((cx, cy - radius - 1), fill=color)
    return img


def draw_small_dots(size, positions, color, dot_radius=1):
    """Draw small dots at given positions."""
    img = create_sprite(size, size)
    for px, py in positions:
        if dot_radius <= 1:
            put(img, px, py, color)
        else:
            circle_fill(img, px, py, dot_radius, color)
    return img


def _angle_diff(a, b):
    """Signed shortest angle difference between two angles in radians."""
    diff = (a - b + math.pi) % (2 * math.pi) - math.pi
    return diff


def _angle_in_range(angle, start, end):
    """Check if angle is within [start, end] arc (handles wrapping)."""
    angle = angle % (2 * math.pi)
    start = start % (2 * math.pi)
    end = end % (2 * math.pi)
    if start <= end:
        return start <= angle <= end
    return angle >= start or angle <= end
