"""Generate sprites for all 30+ enemy types.

Each enemy function draws the enemy at a given position with colors.
Returns draw function for use with make_move_frames/make_death_frames.
"""

import math
from pixel_utils import (
    create_sprite, put, rect_fill, circle_fill, circle_outline, line,
    apply_outline, glow_circle,
)
from generators.enemy_base import (
    S, CX, CY, get_enemy_colors, draw_virus_blob, draw_virus_spikes,
    draw_bacteria_rod, draw_bacteria_coccus, draw_flagellum, draw_cilia,
    draw_eye, draw_shield_bubble, draw_armor_plates,
    make_move_frames, make_death_frames, make_special_frames,
)
from palette import OUTLINE
from config import ENEMY_MOVE_FRAMES, ENEMY_DEATH_FRAMES, ENEMY_SPECIAL_FRAMES


# ===== Tier 1 — Common =====

def _draw_rhinovirus(img, cx, cy, colors):
    """Small round virus with surface spikes."""
    draw_virus_blob(img, cx, cy, 4, colors)
    draw_virus_spikes(img, cx, cy, 4, 8, colors, 2)
    draw_eye(img, cx - 1, cy - 1)


def _draw_e_coli(img, cx, cy, colors):
    """Rod-shaped bacterium with flagella."""
    draw_bacteria_rod(img, cx, cy, 4, 8, colors)
    draw_flagellum(img, cx + 2, cy + 4, 4, "down", colors["dk"])
    draw_flagellum(img, cx - 1, cy + 4, 3, "down", colors["dk"])


def _draw_dust_mite(img, cx, cy, colors):
    """Tiny oval with 4 legs on each side."""
    circle_fill(img, cx, cy, 3, colors["mid"])
    circle_fill(img, cx, cy - 1, 2, colors["hi"])
    # Legs
    for i in range(-2, 3):
        if i != 0:
            put(img, cx - 4, cy + i, colors["dk"])
            put(img, cx + 4, cy + i, colors["dk"])
    draw_eye(img, cx, cy - 1, 1)


def _draw_candida(img, cx, cy, colors):
    """Oval yeast cell with budding."""
    circle_fill(img, cx, cy, 4, colors["mid"])
    circle_fill(img, cx - 1, cy - 1, 2, colors["hi"])
    # Bud
    circle_fill(img, cx + 3, cy - 2, 2, colors["mid"])
    put(img, cx + 3, cy - 3, colors["hi"])


def _draw_pollen(img, cx, cy, colors):
    """Spiky sphere with textured surface."""
    draw_virus_blob(img, cx, cy, 4, colors)
    draw_virus_spikes(img, cx, cy, 4, 6, colors, 1)
    # Texture dots
    put(img, cx - 1, cy, colors["dk"])
    put(img, cx + 1, cy - 1, colors["dk"])


def _draw_staph(img, cx, cy, colors):
    """Cluster of cocci (grape-like)."""
    for dx, dy in [(0, 0), (-2, -2), (2, -2), (-2, 2), (2, 2)]:
        draw_bacteria_coccus(img, cx + dx, cy + dy, 2, colors)
    draw_armor_plates(img, cx, cy, 3, colors)


# ===== Tier 2 — Uncommon =====

def _draw_influenza(img, cx, cy, colors):
    """Round virus with prominent spikes and surface proteins."""
    draw_virus_blob(img, cx, cy, 5, colors)
    draw_virus_spikes(img, cx, cy, 5, 10, colors, 2)
    draw_eye(img, cx - 1, cy - 1)
    draw_eye(img, cx + 1, cy - 1)


def _draw_salmonella(img, cx, cy, colors):
    """Long rod with multiple flagella."""
    draw_bacteria_rod(img, cx, cy, 3, 10, colors)
    draw_flagellum(img, cx, cy + 5, 3, "down", colors["dk"])
    draw_flagellum(img, cx - 1, cy + 5, 4, "down", colors["sh"])
    draw_flagellum(img, cx + 1, cy + 5, 3, "down", colors["dk"])


def _draw_strep(img, cx, cy, colors):
    """Chain of linked spheres."""
    for i in range(4):
        y = cy - 4 + i * 3
        draw_bacteria_coccus(img, cx, y, 2, colors)
        if i < 3:
            put(img, cx, y + 2, colors["dk"])


def _draw_aspergillus(img, cx, cy, colors):
    """Fungal mold with branching hyphae."""
    # Central mass
    circle_fill(img, cx, cy, 3, colors["mid"])
    # Branching hyphae
    line(img, cx, cy, cx - 4, cy - 4, colors["dk"])
    line(img, cx, cy, cx + 4, cy - 3, colors["dk"])
    line(img, cx, cy, cx - 3, cy + 4, colors["dk"])
    line(img, cx, cy, cx + 3, cy + 4, colors["dk"])
    # Spore heads
    for dx, dy in [(-4, -4), (4, -3), (-3, 4), (3, 4)]:
        put(img, cx + dx, cy + dy, colors["hi"])


def _draw_rotavirus(img, cx, cy, colors):
    """Wheel-shaped virus with distinctive inner/outer ring."""
    circle_outline(img, cx, cy, 5, colors["dk"])
    circle_fill(img, cx, cy, 3, colors["mid"])
    circle_outline(img, cx, cy, 3, colors["hi"])
    draw_eye(img, cx, cy)


def _draw_giardia(img, cx, cy, colors):
    """Teardrop/pear shape with two nuclei."""
    # Pear-shaped body
    circle_fill(img, cx, cy - 1, 4, colors["mid"])
    circle_fill(img, cx, cy + 2, 3, colors["mid"])
    circle_fill(img, cx, cy - 2, 3, colors["hi"])
    # Two nuclei (eyes)
    draw_eye(img, cx - 1, cy - 1)
    draw_eye(img, cx + 1, cy - 1)
    # Flagella
    draw_flagellum(img, cx, cy + 5, 3, "down", colors["dk"])
    draw_armor_plates(img, cx, cy, 3, colors)


# ===== Tier 3 — Dangerous =====

def _draw_mrsa(img, cx, cy, colors):
    """Armored coccus cluster with metallic sheen."""
    draw_bacteria_coccus(img, cx, cy, 5, colors)
    draw_armor_plates(img, cx, cy, 4, colors)
    # Metallic highlight
    put(img, cx - 2, cy - 2, (200, 200, 210, 200))
    put(img, cx - 1, cy - 2, (200, 200, 210, 200))


def _draw_norovirus(img, cx, cy, colors):
    """Small round virus (appears in swarms)."""
    draw_virus_blob(img, cx, cy, 4, colors)
    draw_virus_spikes(img, cx, cy, 4, 6, colors, 1)
    draw_eye(img, cx, cy - 1)


def _draw_tuberculosis(img, cx, cy, colors):
    """Large, heavily armored rod bacterium."""
    draw_bacteria_rod(img, cx, cy, 5, 10, colors)
    draw_armor_plates(img, cx, cy, 4, colors)
    # Waxy coating (extra highlight)
    for y in range(cy - 4, cy + 5):
        put(img, cx - 2, y, colors["hi"])


def _draw_plasmodium(img, cx, cy, colors):
    """Crescent-shaped parasite inside a red blood cell."""
    # Red blood cell
    circle_fill(img, cx, cy, 5, (180, 60, 60, 200))
    circle_outline(img, cx, cy, 5, (140, 40, 40, 255))
    # Parasite inside (crescent)
    circle_fill(img, cx - 1, cy, 3, colors["mid"])
    circle_fill(img, cx + 1, cy, 2, (180, 60, 60, 200))  # cut out
    put(img, cx - 2, cy, colors["hi"])


def _draw_hookworm(img, cx, cy, colors):
    """C-shaped worm body."""
    # Draw curved body using circle arc approximation
    for angle_deg in range(45, 315):
        angle = math.radians(angle_deg)
        px = int(cx + 4 * math.cos(angle))
        py = int(cy + 4 * math.sin(angle))
        put(img, px, py, colors["mid"])
        put(img, px, py - 1, colors["hi"])
    # Hook at mouth
    put(img, cx + 3, cy - 3, colors["dk"])
    put(img, cx + 4, cy - 2, colors["dk"])


def _draw_h_pylori(img, cx, cy, colors):
    """Spiral-shaped bacterium with flagella."""
    # Spiral body
    for i in range(8):
        x = cx + int(2 * math.sin(i * 0.8))
        y = cy - 4 + i
        put(img, x, y, colors["mid"])
        put(img, x - 1, y, colors["hi"])
        put(img, x + 1, y, colors["dk"])
    # Flagella at tail
    draw_flagellum(img, cx, cy + 4, 3, "down", colors["dk"])


# ===== Tier 4 — Severe =====

def _draw_hiv(img, cx, cy, colors):
    """Icosahedral virus with glycoprotein spikes."""
    draw_virus_blob(img, cx, cy, 5, colors)
    draw_virus_spikes(img, cx, cy, 5, 12, colors, 2)
    # Core
    circle_fill(img, cx, cy, 2, colors["dk"])
    put(img, cx, cy, colors["hi"])


def _draw_rabies(img, cx, cy, colors):
    """Bullet-shaped virus."""
    # Bullet body
    rect_fill(img, cx - 3, cy - 2, 6, 7, colors["mid"])
    # Rounded top
    circle_fill(img, cx, cy - 2, 3, colors["mid"])
    put(img, cx - 1, cy - 3, colors["hi"])
    # Flat bottom
    rect_fill(img, cx - 3, cy + 4, 6, 1, colors["dk"])
    draw_eye(img, cx, cy - 1)


def _draw_anthrax(img, cx, cy, colors):
    """Large oval spore with thick coat."""
    circle_fill(img, cx, cy, 5, colors["mid"])
    circle_outline(img, cx, cy, 5, colors["dk"])
    circle_outline(img, cx, cy, 4, colors["sh"])
    # Inner spore
    circle_fill(img, cx, cy, 2, colors["hi"])


def _draw_c_difficile(img, cx, cy, colors):
    """Drum-shaped bacterium with spore."""
    draw_bacteria_rod(img, cx, cy, 5, 8, colors)
    # Internal spore (lighter oval)
    circle_fill(img, cx, cy + 1, 2, colors["hi"])
    circle_outline(img, cx, cy + 1, 2, colors["mid"])


def _draw_prion(img, cx, cy, colors):
    """Misfolded protein — angular, crystalline shape."""
    # Angular body
    pts = [(cx, cy - 5), (cx + 4, cy - 1), (cx + 2, cy + 4),
           (cx - 2, cy + 4), (cx - 4, cy - 1)]
    for i in range(len(pts)):
        x1, y1 = pts[i]
        x2, y2 = pts[(i + 1) % len(pts)]
        line(img, x1, y1, x2, y2, colors["mid"])
    circle_fill(img, cx, cy, 2, colors["hi"])


def _draw_necrotizing(img, cx, cy, colors):
    """Irregular, aggressive-looking bacterial mass."""
    circle_fill(img, cx, cy, 4, colors["mid"])
    # Irregular edges
    for dx, dy in [(-3, -3), (3, -3), (-3, 3), (3, 3), (0, -5), (0, 5)]:
        put(img, cx + dx, cy + dy, colors["mid"])
    circle_fill(img, cx, cy - 1, 2, colors["hi"])
    draw_eye(img, cx, cy)


# ===== Tier 5 — Boss / Legendary =====

def _draw_ebola(img, cx, cy, colors):
    """Long filamentous virus with hook."""
    # Long filament body
    for i in range(12):
        x = cx + int(math.sin(i * 0.5) * 1)
        y = cy - 6 + i
        put(img, x - 1, y, colors["mid"])
        put(img, x, y, colors["hi"])
        put(img, x + 1, y, colors["mid"])
    # Hook at end
    put(img, cx + 1, cy + 5, colors["dk"])
    put(img, cx + 2, cy + 5, colors["dk"])


def _draw_plague(img, cx, cy, colors):
    """Oval bacterium with dark aura."""
    draw_bacteria_coccus(img, cx, cy, 5, colors)
    draw_armor_plates(img, cx, cy, 4, colors)
    # Dark aura
    glow_circle(img, cx, cy, 7, (40, 40, 50, 60))
    draw_eye(img, cx - 1, cy - 1)
    draw_eye(img, cx + 1, cy - 1)


def _draw_smallpox(img, cx, cy, colors):
    """Brick-shaped virus with surface texture."""
    rect_fill(img, cx - 5, cy - 3, 10, 7, colors["mid"])
    # Texture
    for dx in range(-4, 5, 2):
        for dy in range(-2, 3, 2):
            put(img, cx + dx, cy + dy, colors["dk"])
    # Highlight
    rect_fill(img, cx - 4, cy - 2, 3, 2, colors["hi"])


def _draw_biofilm(img, cx, cy, colors):
    """Amorphous colony mass with shield bubble."""
    # Irregular blob
    for dx in range(-5, 6):
        for dy in range(-5, 6):
            if dx * dx + dy * dy <= 25:
                noise = (dx * 7 + dy * 13) % 3
                c = [colors["mid"], colors["dk"], colors["hi"]][noise]
                put(img, cx + dx, cy + dy, c)
    draw_shield_bubble(img, cx, cy, 7, (100, 200, 255, 120))


def _draw_superbug(img, cx, cy, colors):
    """Heavily armored, glowing bacterium."""
    draw_bacteria_coccus(img, cx, cy, 6, colors)
    draw_armor_plates(img, cx, cy, 5, colors)
    # Warning glow
    glow_circle(img, cx, cy, 7, (colors["hi"][0], colors["hi"][1],
                                   colors["hi"][2], 80))
    draw_eye(img, cx - 1, cy)
    draw_eye(img, cx + 1, cy)


def _draw_pandemic(img, cx, cy, colors):
    """Ultimate boss — large, multi-featured virus."""
    draw_virus_blob(img, cx, cy, 6, colors)
    draw_virus_spikes(img, cx, cy, 6, 16, colors, 2)
    # Crown/corona
    for i in range(8):
        angle = (i / 8) * 2 * math.pi
        px = int(cx + 7 * math.cos(angle))
        py = int(cy + 7 * math.sin(angle))
        put(img, px, py, colors["hi"])
    # Inner core
    circle_fill(img, cx, cy, 2, colors["dk"])
    put(img, cx, cy, (255, 50, 50, 255))


# ===== Sub-types =====

def _draw_mini_yeast(img, cx, cy, colors):
    """Smaller version of candida."""
    circle_fill(img, cx, cy, 3, colors["mid"])
    put(img, cx - 1, cy - 1, colors["hi"])


def _draw_tiny_spore(img, cx, cy, colors):
    """Tiny spore from Aspergillus."""
    circle_fill(img, cx, cy, 2, colors["mid"])
    put(img, cx, cy - 1, colors["hi"])


def _draw_pox_node(img, cx, cy, colors):
    """Pox node spawner."""
    rect_fill(img, cx - 3, cy - 3, 7, 7, colors["mid"])
    rect_fill(img, cx - 2, cy - 2, 5, 5, colors["dk"])
    put(img, cx, cy, colors["hi"])


# ===== Master mapping =====
ENEMY_DRAW_FNS = {
    "rhinovirus": _draw_rhinovirus, "e_coli": _draw_e_coli,
    "dust_mite": _draw_dust_mite, "candida_yeast": _draw_candida,
    "pollen_spore": _draw_pollen, "staphylococcus": _draw_staph,
    "influenza": _draw_influenza, "salmonella": _draw_salmonella,
    "strep_chain": _draw_strep, "aspergillus": _draw_aspergillus,
    "rotavirus": _draw_rotavirus, "giardia": _draw_giardia,
    "mrsa": _draw_mrsa, "norovirus": _draw_norovirus,
    "tuberculosis": _draw_tuberculosis, "plasmodium": _draw_plasmodium,
    "hookworm": _draw_hookworm, "h_pylori": _draw_h_pylori,
    "hiv": _draw_hiv, "rabies_virus": _draw_rabies,
    "anthrax_spore": _draw_anthrax, "c_difficile": _draw_c_difficile,
    "prion": _draw_prion, "necrotizing_fasciitis": _draw_necrotizing,
    "ebola_virus": _draw_ebola, "bubonic_plague": _draw_plague,
    "smallpox": _draw_smallpox, "biofilm_colony": _draw_biofilm,
    "superbug": _draw_superbug, "pandemic_omega": _draw_pandemic,
    "mini_yeast": _draw_mini_yeast, "tiny_spore": _draw_tiny_spore,
    "pox_node": _draw_pox_node,
}


def generate_enemy(enemy_name):
    """Generate all animations for an enemy type.
    Returns {anim_name: [frame_images]}."""
    draw_fn = ENEMY_DRAW_FNS[enemy_name]
    colors = get_enemy_colors(enemy_name)

    move_frames = make_move_frames(draw_fn, enemy_name, ENEMY_MOVE_FRAMES)

    # Use first move frame as base for death/special
    base = move_frames[0]
    death_frames = make_death_frames(base, ENEMY_DEATH_FRAMES)
    special_frames = make_special_frames(
        base, (255, 255, 100, 255), ENEMY_SPECIAL_FRAMES
    )

    return {
        "move": move_frames,
        "death": death_frames,
        "special": special_frames,
    }


def generate_all_enemies():
    """Generate sprites for all enemy types.
    Returns {enemy_name: {anim_name: [frames]}}."""
    results = {}
    for name in ENEMY_DRAW_FNS:
        results[name] = generate_enemy(name)
    return results
