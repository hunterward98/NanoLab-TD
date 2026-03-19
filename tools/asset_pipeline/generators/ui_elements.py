"""Generate UI sprite elements: HUD icons, buttons, panels.

UI sprites are various sizes:
- Icons: 16x16 (hearts, coins, battery, stars, status)
- Buttons: 50x50 (tower selection), 80x24 (action buttons)
- Panel backgrounds: generated as 9-slice or fixed-size
"""

from pixel_utils import (
    create_sprite, put, rect_fill, rect_outline, circle_fill,
    circle_outline, line, shade_body, triangle_fill, apply_outline,
)
from palette import UI, OUTLINE


def _draw_heart_icon():
    """16x16 heart icon for lives display."""
    img = create_sprite(16, 16)
    c = UI["health_low"]
    hi = (255, 100, 100, 255)
    # Heart shape using pixels
    heart = [
        "  ####  ####  ",
        " ########### ",
        " ############ ",
        "  ########## ",
        "  ########## ",
        "   ########  ",
        "    ######   ",
        "     ####    ",
        "      ##     ",
    ]
    for y, row in enumerate(heart):
        for x, ch in enumerate(row):
            if ch == '#':
                py = y + 3
                px = x + 1
                color = hi if y < 2 else c
                put(img, px, py, color)
    apply_outline(img, OUTLINE)
    return img


def _draw_coin_icon():
    """16x16 gold coin icon."""
    img = create_sprite(16, 16)
    circle_fill(img, 8, 8, 5, UI["gold"])
    circle_fill(img, 7, 7, 3, UI["gold"])
    circle_outline(img, 8, 8, 5, UI["gold_dk"])
    # Dollar sign
    put(img, 8, 6, UI["gold_dk"])
    put(img, 8, 7, UI["gold_dk"])
    put(img, 8, 8, UI["gold_dk"])
    put(img, 8, 9, UI["gold_dk"])
    put(img, 8, 10, UI["gold_dk"])
    put(img, 7, 7, UI["gold_dk"])
    put(img, 9, 9, UI["gold_dk"])
    apply_outline(img, OUTLINE)
    return img


def _draw_battery_icon():
    """16x16 battery icon."""
    img = create_sprite(16, 16)
    # Battery body
    rect_fill(img, 3, 4, 10, 10, UI["battery"])
    rect_outline(img, 3, 4, 10, 10, UI["battery_dk"])
    # Battery cap
    rect_fill(img, 6, 2, 4, 3, UI["battery_dk"])
    # Lightning bolt inside
    bolt = UI["panel_bg"]
    put(img, 8, 6, bolt)
    put(img, 7, 7, bolt)
    put(img, 6, 8, bolt)
    put(img, 7, 8, bolt)
    put(img, 8, 8, bolt)
    put(img, 9, 8, bolt)
    put(img, 8, 9, bolt)
    put(img, 7, 10, bolt)
    put(img, 6, 11, bolt)
    apply_outline(img, OUTLINE)
    return img


def _draw_star_icon(filled=True):
    """16x16 star icon for ratings."""
    img = create_sprite(16, 16)
    color = UI["star"] if filled else UI["btn_disabled"]
    dk = UI["star_dk"] if filled else (45, 45, 50, 255)
    # Star shape
    star = [
        "    ##    ",
        "    ##    ",
        "   ####   ",
        " ######## ",
        "##########",
        " ######## ",
        "  ##  ##  ",
        " ##    ## ",
        "##      ##",
    ]
    for y, row in enumerate(star):
        for x, ch in enumerate(row):
            if ch == '#':
                py = y + 3
                px = x + 3
                c = color if y < 4 else dk
                put(img, px, py, c)
    apply_outline(img, OUTLINE)
    return img


def _draw_wave_icon():
    """16x16 wave/enemy incoming icon."""
    img = create_sprite(16, 16)
    c = (200, 100, 100, 255)
    # Exclamation mark style
    rect_fill(img, 7, 3, 3, 7, c)
    rect_fill(img, 7, 12, 3, 3, c)
    apply_outline(img, OUTLINE)
    return img


def _draw_speed_icon():
    """16x16 fast-forward icon."""
    img = create_sprite(16, 16)
    c = UI["text_primary"]
    # Double right arrows
    triangle_fill(img, 3, 4, 8, 8, 3, 12, c)
    triangle_fill(img, 8, 4, 13, 8, 8, 12, c)
    apply_outline(img, OUTLINE)
    return img


def _draw_button(w, h, state="normal"):
    """Draw a button frame in the given state."""
    img = create_sprite(w, h)
    colors = {
        "normal": (UI["btn_normal"], UI["panel_border"]),
        "hover": (UI["btn_hover"], UI["text_dim"]),
        "pressed": (UI["btn_pressed"], UI["panel_border"]),
        "disabled": (UI["btn_disabled"], (40, 40, 45, 255)),
    }
    fill, border = colors.get(state, colors["normal"])
    rect_fill(img, 0, 0, w, h, fill)
    rect_outline(img, 0, 0, w, h, border)
    # Top highlight for normal/hover
    if state in ("normal", "hover"):
        for x in range(1, w - 1):
            put(img, x, 1, (fill[0] + 15, fill[1] + 15, fill[2] + 15, 255))
    return img


def _draw_panel_bg(w, h):
    """Draw a panel background."""
    img = create_sprite(w, h)
    rect_fill(img, 0, 0, w, h, UI["panel_bg"])
    rect_outline(img, 0, 0, w, h, UI["panel_border"])
    # Inner highlight line at top
    for x in range(1, w - 1):
        put(img, x, 1, (28, 30, 38, 255))
    return img


def _draw_progress_bar_bg(w, h):
    """Draw an empty progress bar background."""
    img = create_sprite(w, h)
    rect_fill(img, 0, 0, w, h, (20, 22, 28, 255))
    rect_outline(img, 0, 0, w, h, UI["panel_border"])
    return img


def _draw_damage_icon():
    """16x16 damage/sword icon."""
    img = create_sprite(16, 16)
    c = (220, 100, 80, 255)
    # Diagonal sword blade
    line(img, 3, 12, 12, 3, c)
    line(img, 4, 12, 13, 3, c)
    # Crossguard
    line(img, 5, 8, 10, 8, c)
    # Handle
    line(img, 3, 12, 2, 13, (140, 80, 60, 255))
    apply_outline(img, OUTLINE)
    return img


def _draw_range_icon():
    """16x16 range/crosshair icon."""
    img = create_sprite(16, 16)
    c = (80, 180, 220, 255)
    circle_outline(img, 8, 8, 5, c)
    # Crosshair lines
    line(img, 8, 2, 8, 5, c)
    line(img, 8, 11, 8, 14, c)
    line(img, 2, 8, 5, 8, c)
    line(img, 11, 8, 14, 8, c)
    put(img, 8, 8, c)
    apply_outline(img, OUTLINE)
    return img


def _draw_power_icon():
    """16x16 power/lightning icon."""
    img = create_sprite(16, 16)
    c = (100, 200, 255, 255)
    # Lightning bolt shape
    pts = [(8, 2), (5, 8), (7, 8), (6, 14), (11, 7), (9, 7), (10, 2)]
    for i in range(len(pts) - 1):
        line(img, pts[i][0], pts[i][1], pts[i+1][0], pts[i+1][1], c)
    apply_outline(img, OUTLINE)
    return img


def _draw_sell_button(state="normal"):
    """190x22 sell button with red tint."""
    w, h = 190, 22
    img = create_sprite(w, h)
    if state == "hover":
        fill = (90, 40, 40, 255)
        border = (200, 80, 80, 255)
    else:
        fill = (80, 35, 35, 255)
        border = (180, 60, 60, 255)
    rect_fill(img, 0, 0, w, h, fill)
    rect_outline(img, 0, 0, w, h, border)
    for x in range(1, w - 1):
        put(img, x, 1, (fill[0] + 12, fill[1] + 8, fill[2] + 8, 255))
    return img


def _draw_upgrade_button(state="normal"):
    """190x26 upgrade button."""
    w, h = 190, 26
    img = create_sprite(w, h)
    colors = {
        "normal": ((50, 70, 50, 255), (100, 200, 100, 255)),
        "hover": ((60, 85, 60, 255), (120, 220, 120, 255)),
        "disabled": ((35, 35, 40, 255), (60, 60, 70, 255)),
    }
    fill, border = colors.get(state, colors["normal"])
    rect_fill(img, 0, 0, w, h, fill)
    rect_outline(img, 0, 0, w, h, border)
    if state != "disabled":
        for x in range(1, w - 1):
            put(img, x, 1, (fill[0] + 12, fill[1] + 12, fill[2] + 8, 255))
    return img


def _draw_speed_button(active=False):
    """28x20 speed control button."""
    w, h = 28, 20
    img = create_sprite(w, h)
    if active:
        fill = (80, 60, 20, 255)
        border = (255, 200, 80, 255)
    else:
        fill = (30, 32, 40, 255)
        border = (50, 55, 65, 255)
    rect_fill(img, 0, 0, w, h, fill)
    rect_outline(img, 0, 0, w, h, border)
    return img


def _draw_panel_hud_full():
    """1040x40 full-width HUD background panel."""
    w, h = 1040, 40
    img = create_sprite(w, h)
    rect_fill(img, 0, 0, w, h, UI["panel_bg"])
    # Bottom border with tech detail
    for x in range(w):
        put(img, x, h - 1, UI["panel_border"])
    # Subtle inner line
    for x in range(w):
        put(img, x, h - 2, (30, 35, 45, 255))
    # Corner details
    for i in range(3):
        put(img, i, 0, UI["panel_border"])
        put(img, w - 1 - i, 0, UI["panel_border"])
    return img


def _draw_panel_info():
    """220x260 tower inspection info panel."""
    w, h = 220, 260
    img = create_sprite(w, h)
    rect_fill(img, 0, 0, w, h, (30, 32, 40, 255))
    rect_outline(img, 0, 0, w, h, (80, 85, 100, 255))
    # Top highlight
    for x in range(1, w - 1):
        put(img, x, 1, (38, 40, 50, 255))
    # Section divider lines
    for x in range(4, w - 4):
        put(img, x, 30, (50, 55, 65, 255))
    return img


def _draw_divider_h():
    """220x2 horizontal divider line."""
    w, h = 220, 2
    img = create_sprite(w, h)
    for x in range(w):
        put(img, x, 0, (50, 55, 70, 255))
        put(img, x, 1, (35, 38, 48, 255))
    return img


def generate_all_ui():
    """Generate all UI sprites.
    Returns {name: image}."""
    ui = {
        # Icons
        "icon_heart": _draw_heart_icon(),
        "icon_coin": _draw_coin_icon(),
        "icon_battery": _draw_battery_icon(),
        "icon_star_filled": _draw_star_icon(True),
        "icon_star_empty": _draw_star_icon(False),
        "icon_wave": _draw_wave_icon(),
        "icon_speed": _draw_speed_icon(),
        "icon_damage": _draw_damage_icon(),
        "icon_range": _draw_range_icon(),
        "icon_power": _draw_power_icon(),
        # Tower selection buttons
        "btn_tower_normal": _draw_button(50, 50, "normal"),
        "btn_tower_hover": _draw_button(50, 50, "hover"),
        "btn_tower_pressed": _draw_button(50, 50, "pressed"),
        "btn_tower_disabled": _draw_button(50, 50, "disabled"),
        # Action buttons
        "btn_action_normal": _draw_button(80, 24, "normal"),
        "btn_action_hover": _draw_button(80, 24, "hover"),
        "btn_action_pressed": _draw_button(80, 24, "pressed"),
        # Sell/upgrade buttons
        "btn_sell_normal": _draw_sell_button("normal"),
        "btn_sell_hover": _draw_sell_button("hover"),
        "btn_upgrade_normal": _draw_upgrade_button("normal"),
        "btn_upgrade_hover": _draw_upgrade_button("hover"),
        "btn_upgrade_disabled": _draw_upgrade_button("disabled"),
        # Speed buttons
        "btn_speed_normal": _draw_speed_button(False),
        "btn_speed_active": _draw_speed_button(True),
        # Panels
        "panel_hud": _draw_panel_bg(240, 40),
        "panel_hud_full": _draw_panel_hud_full(),
        "panel_sidebar": _draw_panel_bg(240, 680),
        "panel_info": _draw_panel_info(),
        # Misc
        "progress_bar_bg": _draw_progress_bar_bg(100, 8),
        "divider_h": _draw_divider_h(),
    }
    return ui
