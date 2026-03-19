"""Generate tile sprites for the game grid.

Tiles are 40x40 pixels matching CELL_SIZE.
Types: floor, path, blocked, spawn, exit, deco, and chapter-themed variants.
"""

from pixel_utils import (
    create_sprite, put, rect_fill, rect_outline, line, apply_outline,
)
from palette import TILE, CHAPTER_TILE, OUTLINE
from config import TILE_SIZE as S


# ============================================================
# Base tiles (default / generic)
# ============================================================

def _draw_floor(variant=0):
    """Draw a laboratory floor tile with subtle grid pattern."""
    img = create_sprite(S, S)
    bg = TILE["floor"] if variant == 0 else TILE["floor_alt"]
    rect_fill(img, 0, 0, S, S, bg)
    for x in range(S):
        put(img, x, 0, TILE["grid_line"])
        put(img, x, S - 1, TILE["grid_line"])
    for y in range(S):
        put(img, 0, y, TILE["grid_line"])
        put(img, S - 1, y, TILE["grid_line"])
    if variant == 0:
        put(img, S // 4, S // 4, TILE["grid_line"])
        put(img, 3 * S // 4, 3 * S // 4, TILE["grid_line"])
    return img


def _draw_path():
    """Draw a path tile (where enemies walk)."""
    img = create_sprite(S, S)
    rect_fill(img, 0, 0, S, S, TILE["path"])
    for x in range(S):
        put(img, x, 0, TILE["path_edge"])
        put(img, x, S - 1, TILE["path_edge"])
    for y in range(S):
        put(img, 0, y, TILE["path_edge"])
        put(img, S - 1, y, TILE["path_edge"])
    for x in range(4, S - 4, 6):
        rect_fill(img, x, S // 2 - 1, 3, 2, TILE["path_edge"])
    return img


def _draw_blocked():
    """Draw a blocked/unbuildable tile."""
    img = create_sprite(S, S)
    rect_fill(img, 0, 0, S, S, TILE["blocked"])
    line(img, 2, 2, S - 3, S - 3, TILE["grid_line"])
    line(img, S - 3, 2, 2, S - 3, TILE["grid_line"])
    return img


def _draw_spawn():
    """Draw the enemy spawn point tile."""
    img = _draw_path()
    cx, cy = S // 2, S // 2
    color = TILE["spawn"]
    line(img, cx - 6, cy, cx + 4, cy, color)
    line(img, cx + 1, cy - 3, cx + 4, cy, color)
    line(img, cx + 1, cy + 3, cx + 4, cy, color)
    return img


def _draw_exit():
    """Draw the enemy exit/goal tile."""
    img = _draw_path()
    cx, cy = S // 2, S // 2
    color = TILE["exit"]
    line(img, cx - 4, cy - 4, cx + 4, cy + 4, color)
    line(img, cx + 4, cy - 4, cx - 4, cy + 4, color)
    return img


def _draw_lab_equipment(variant):
    """Draw decorative lab equipment on floor tiles."""
    img = _draw_floor(0)
    cx, cy = S // 2, S // 2
    equip_color = (60, 65, 80, 255)
    if variant == 0:
        rect_fill(img, cx - 6, cy - 2, 12, 5, equip_color)
        put(img, cx - 5, cy - 2, (70, 75, 90, 255))
    elif variant == 1:
        rect_fill(img, cx - 4, cy - 6, 8, 12, equip_color)
        rect_outline(img, cx - 4, cy - 6, 8, 12, (50, 55, 70, 255))
    elif variant == 2:
        for i in range(3):
            rect_fill(img, cx - 5, cy - 3 + i * 3, 10, 1, equip_color)
    return img


# ============================================================
# Chapter-themed tiles (6 chapters × 4 tile types = 24 tiles)
# ============================================================

def _ch_floor(pal, variant=0):
    """Draw a chapter-themed floor tile."""
    img = create_sprite(S, S)
    bg = pal["floor"] if variant == 0 else pal["floor_alt"]
    rect_fill(img, 0, 0, S, S, bg)
    for x in range(S):
        put(img, x, 0, pal["grid_line"])
        put(img, x, S - 1, pal["grid_line"])
    for y in range(S):
        put(img, 0, y, pal["grid_line"])
        put(img, S - 1, y, pal["grid_line"])
    if variant == 0:
        put(img, S // 4, S // 4, pal["grid_line"])
        put(img, 3 * S // 4, 3 * S // 4, pal["grid_line"])
    else:
        # Subtle accent dot for alt tiles
        put(img, S // 2, S // 2, pal["detail"])
    return img


def _ch_path(pal):
    """Draw a chapter-themed path tile."""
    img = create_sprite(S, S)
    rect_fill(img, 0, 0, S, S, pal["path"])
    for x in range(S):
        put(img, x, 0, pal["path_edge"])
        put(img, x, S - 1, pal["path_edge"])
    for y in range(S):
        put(img, 0, y, pal["path_edge"])
        put(img, S - 1, y, pal["path_edge"])
    for x in range(4, S - 4, 6):
        rect_fill(img, x, S // 2 - 1, 3, 2, pal["path_edge"])
    return img


def _ch_blocked(ch_num, pal):
    """Draw a chapter-themed blocked tile with unique decoration."""
    img = create_sprite(S, S)
    rect_fill(img, 0, 0, S, S, pal["blocked"])
    cx, cy = S // 2, S // 2
    acc = pal["accent"]
    det = pal["detail"]

    if ch_num == 1:
        # Lab bench — horizontal slab with legs
        rect_fill(img, cx - 10, cy - 3, 20, 6, det)
        rect_fill(img, cx - 8, cy + 3, 3, 4, det)
        rect_fill(img, cx + 5, cy + 3, 3, 4, det)
        put(img, cx - 8, cy - 3, acc)
        put(img, cx + 8, cy - 3, acc)
    elif ch_num == 2:
        # Incubator — rounded box with warm glow dot
        rect_fill(img, cx - 8, cy - 8, 16, 16, det)
        rect_outline(img, cx - 8, cy - 8, 16, 16, acc)
        rect_fill(img, cx - 2, cy - 2, 4, 4, acc)
    elif ch_num == 3:
        # Hazard barrel — cylinder with warning stripe
        rect_fill(img, cx - 6, cy - 8, 12, 16, det)
        rect_outline(img, cx - 6, cy - 8, 12, 16, acc)
        # Warning stripes (diagonal)
        for i in range(0, 12, 4):
            line(img, cx - 6 + i, cy - 2, cx - 4 + i, cy + 2, acc)
    elif ch_num == 4:
        # Steel panel — reinforced plate with rivets
        rect_fill(img, cx - 10, cy - 10, 20, 20, det)
        rect_outline(img, cx - 10, cy - 10, 20, 20, acc)
        # Corner rivets
        for rx, ry in [(-8, -8), (7, -8), (-8, 7), (7, 7)]:
            rect_fill(img, cx + rx, cy + ry, 2, 2, acc)
    elif ch_num == 5:
        # Rubble pile — scattered fragments
        for ox, oy, w, h in [(-8, -4, 5, 4), (-2, 2, 6, 5),
                              (4, -6, 4, 3), (1, -3, 3, 4), (6, 1, 4, 6)]:
            rect_fill(img, cx + ox, cy + oy, w, h, det)
        put(img, cx - 3, cy + 1, acc)
        put(img, cx + 5, cy - 2, acc)
    elif ch_num == 6:
        # Server rack — tall box with blinking lights
        rect_fill(img, cx - 7, cy - 10, 14, 20, det)
        rect_outline(img, cx - 7, cy - 10, 14, 20, pal["grid_line"])
        # LED lights along the front
        for i in range(5):
            put(img, cx - 4, cy - 7 + i * 4, acc)
            put(img, cx + 3, cy - 7 + i * 4, acc)

    return img


def generate_all_tiles():
    """Generate all tile sprites.
    Returns {tile_name: image}."""
    tiles = {
        # Base/default tiles
        "floor_0": _draw_floor(0),
        "floor_1": _draw_floor(1),
        "path": _draw_path(),
        "blocked": _draw_blocked(),
        "spawn": _draw_spawn(),
        "exit": _draw_exit(),
        "deco_desk": _draw_lab_equipment(0),
        "deco_cabinet": _draw_lab_equipment(1),
        "deco_vent": _draw_lab_equipment(2),
    }

    # Chapter-themed tiles: ch{1-6}_{floor_0, floor_1, path, blocked}
    for ch in range(1, 7):
        pal = CHAPTER_TILE[ch]
        tiles[f"ch{ch}_floor_0"] = _ch_floor(pal, 0)
        tiles[f"ch{ch}_floor_1"] = _ch_floor(pal, 1)
        tiles[f"ch{ch}_path"] = _ch_path(pal)
        tiles[f"ch{ch}_blocked"] = _ch_blocked(ch, pal)

    return tiles
