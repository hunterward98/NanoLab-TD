"""Low-level pixel art drawing primitives built on Pillow."""

from PIL import Image
import math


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
