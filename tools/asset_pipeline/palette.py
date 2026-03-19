"""Laboratory-themed color palette for all game sprites.

Each color set has 4 shades: highlight, mid, dark, shadow.
Directional lighting from top-left (highlight = top-left, shadow = bottom-right).
"""


def rgba(r, g, b, a=255):
    return (r, g, b, a)


TRANSPARENT = (0, 0, 0, 0)

# -- Tower palettes (keyed by tower type name) --
TOWER = {
    "halogen_lamp": {
        "hi": rgba(255, 240, 160), "mid": rgba(255, 200, 50),
        "dk": rgba(200, 150, 30), "sh": rgba(140, 100, 20),
        "glow": rgba(255, 230, 120, 100),
    },
    "disinfectant_sprayer": {
        "hi": rgba(120, 245, 160), "mid": rgba(50, 200, 80),
        "dk": rgba(30, 150, 55), "sh": rgba(20, 100, 40),
        "glow": rgba(80, 255, 130, 80),
    },
    "centrifuge": {
        "hi": rgba(200, 200, 220), "mid": rgba(150, 150, 170),
        "dk": rgba(110, 110, 135), "sh": rgba(70, 70, 90),
        "glow": rgba(180, 180, 220, 60),
    },
    "microscope_laser": {
        "hi": rgba(255, 140, 140), "mid": rgba(255, 50, 50),
        "dk": rgba(180, 30, 30), "sh": rgba(120, 20, 20),
        "glow": rgba(255, 80, 80, 120),
    },
    "autoclave": {
        "hi": rgba(230, 235, 240), "mid": rgba(200, 205, 210),
        "dk": rgba(160, 165, 170), "sh": rgba(110, 115, 120),
        "glow": rgba(220, 230, 255, 80),
    },
    "pipette_dropper": {
        "hi": rgba(200, 150, 255), "mid": rgba(150, 80, 220),
        "dk": rgba(110, 50, 180), "sh": rgba(70, 30, 130),
        "glow": rgba(180, 120, 255, 80),
    },
    "magnetic_stirrer": {
        "hi": rgba(130, 180, 255), "mid": rgba(60, 120, 220),
        "dk": rgba(40, 80, 180), "sh": rgba(25, 50, 130),
        "glow": rgba(100, 160, 255, 100),
    },
    "bunsen_burner": {
        "hi": rgba(255, 200, 100), "mid": rgba(255, 130, 30),
        "dk": rgba(200, 80, 20), "sh": rgba(140, 50, 10),
        "glow": rgba(255, 160, 60, 100),
    },
    "cryogenic_cooler": {
        "hi": rgba(180, 230, 255), "mid": rgba(100, 190, 240),
        "dk": rgba(60, 140, 200), "sh": rgba(30, 90, 150),
        "glow": rgba(150, 220, 255, 100),
    },
    "antibody_injector": {
        "hi": rgba(255, 170, 200), "mid": rgba(230, 100, 150),
        "dk": rgba(180, 60, 110), "sh": rgba(130, 30, 70),
        "glow": rgba(255, 150, 190, 80),
    },
    "ph_modulator": {
        "hi": rgba(180, 255, 100), "mid": rgba(120, 200, 50),
        "dk": rgba(80, 150, 30), "sh": rgba(50, 100, 20),
        "glow": rgba(150, 240, 80, 80),
    },
    "solar_cell_array": {
        "hi": rgba(255, 240, 100), "mid": rgba(220, 200, 50),
        "dk": rgba(170, 150, 30), "sh": rgba(120, 100, 20),
        "glow": rgba(255, 230, 80, 100),
    },
}

# -- Enemy palettes by tier --
ENEMY_TIER = {
    1: {"hi": rgba(150, 220, 150), "mid": rgba(100, 180, 100),
        "dk": rgba(60, 130, 60), "sh": rgba(35, 80, 35)},
    2: {"hi": rgba(140, 170, 235), "mid": rgba(90, 130, 210),
        "dk": rgba(55, 90, 170), "sh": rgba(30, 55, 120)},
    3: {"hi": rgba(200, 155, 220), "mid": rgba(160, 110, 190),
        "dk": rgba(120, 70, 150), "sh": rgba(75, 40, 105)},
    4: {"hi": rgba(245, 130, 130), "mid": rgba(210, 70, 70),
        "dk": rgba(160, 40, 40), "sh": rgba(110, 25, 25)},
    5: {"hi": rgba(255, 230, 100), "mid": rgba(240, 190, 50),
        "dk": rgba(190, 140, 30), "sh": rgba(130, 95, 20)},
}

# -- Per-enemy accent colors (override tier base) --
ENEMY_ACCENT = {
    "rhinovirus": rgba(100, 200, 100),
    "e_coli": rgba(140, 180, 80),
    "dust_mite": rgba(180, 160, 130),
    "candida_yeast": rgba(200, 180, 120),
    "pollen_spore": rgba(220, 200, 80),
    "staphylococcus": rgba(200, 170, 50),
    "influenza": rgba(100, 140, 200),
    "salmonella": rgba(180, 120, 80),
    "strep_chain": rgba(150, 100, 180),
    "aspergillus": rgba(120, 160, 100),
    "rotavirus": rgba(80, 130, 200),
    "giardia": rgba(100, 170, 130),
    "mrsa": rgba(200, 160, 50),
    "norovirus": rgba(150, 100, 180),
    "tuberculosis": rgba(160, 130, 100),
    "plasmodium": rgba(200, 80, 80),
    "hookworm": rgba(180, 140, 100),
    "h_pylori": rgba(150, 180, 80),
    "hiv": rgba(180, 50, 50),
    "rabies_virus": rgba(200, 80, 120),
    "anthrax_spore": rgba(100, 100, 100),
    "c_difficile": rgba(140, 160, 80),
    "prion": rgba(180, 180, 200),
    "necrotizing_fasciitis": rgba(160, 60, 80),
    "ebola_virus": rgba(200, 50, 50),
    "bubonic_plague": rgba(80, 80, 80),
    "smallpox": rgba(200, 150, 100),
    "biofilm_colony": rgba(100, 160, 140),
    "superbug": rgba(200, 200, 60),
    "pandemic_omega": rgba(180, 50, 200),
    "mini_yeast": rgba(200, 180, 120),
    "tiny_spore": rgba(120, 160, 100),
    "pox_node": rgba(200, 150, 100),
}

# -- UI colors --
UI = {
    "panel_bg": rgba(22, 24, 30), "panel_border": rgba(50, 55, 70),
    "btn_normal": rgba(40, 44, 55), "btn_hover": rgba(55, 60, 75),
    "btn_pressed": rgba(28, 32, 42), "btn_disabled": rgba(30, 30, 35),
    "text_primary": rgba(220, 220, 240), "text_dim": rgba(130, 130, 160),
    "gold": rgba(255, 220, 50), "gold_dk": rgba(200, 170, 30),
    "health_high": rgba(60, 200, 60), "health_mid": rgba(220, 180, 30),
    "health_low": rgba(220, 50, 50),
    "battery": rgba(100, 200, 255), "battery_dk": rgba(60, 140, 200),
    "star": rgba(255, 220, 50), "star_dk": rgba(200, 170, 30),
}

# -- Tile colors --
TILE = {
    "floor": rgba(30, 33, 40), "floor_alt": rgba(33, 36, 44),
    "path": rgba(50, 55, 70), "path_edge": rgba(60, 65, 80),
    "blocked": rgba(22, 22, 28), "grid_line": rgba(38, 40, 48),
    "spawn": rgba(60, 100, 60), "exit": rgba(100, 60, 60),
}

# -- Chapter tile palettes (6 distinct lab environments) --
CHAPTER_TILE = {
    # Ch1: Clean Lab — sterile white-blue, pristine
    1: {
        "floor": rgba(38, 42, 52), "floor_alt": rgba(42, 46, 56),
        "path": rgba(55, 65, 80), "path_edge": rgba(65, 78, 95),
        "blocked": rgba(28, 30, 38), "grid_line": rgba(48, 52, 62),
        "accent": rgba(80, 120, 180), "detail": rgba(60, 80, 110),
    },
    # Ch2: Culture Lab — warm amber-brown, organic
    2: {
        "floor": rgba(42, 36, 30), "floor_alt": rgba(46, 40, 34),
        "path": rgba(65, 55, 45), "path_edge": rgba(78, 68, 55),
        "blocked": rgba(32, 26, 22), "grid_line": rgba(52, 46, 38),
        "accent": rgba(180, 140, 60), "detail": rgba(110, 85, 50),
    },
    # Ch3: Biohazard Wing — olive-yellow, warning
    3: {
        "floor": rgba(38, 40, 30), "floor_alt": rgba(42, 44, 34),
        "path": rgba(60, 62, 45), "path_edge": rgba(72, 75, 55),
        "blocked": rgba(30, 30, 22), "grid_line": rgba(48, 50, 38),
        "accent": rgba(200, 180, 40), "detail": rgba(120, 110, 30),
    },
    # Ch4: Containment Zone — deep purple-gray, heavy
    4: {
        "floor": rgba(35, 30, 42), "floor_alt": rgba(38, 34, 46),
        "path": rgba(55, 48, 68), "path_edge": rgba(68, 60, 82),
        "blocked": rgba(26, 22, 32), "grid_line": rgba(44, 40, 52),
        "accent": rgba(160, 60, 70), "detail": rgba(100, 50, 65),
    },
    # Ch5: Outbreak Ward — damaged red-brown, urgent
    5: {
        "floor": rgba(42, 32, 30), "floor_alt": rgba(46, 36, 34),
        "path": rgba(65, 50, 48), "path_edge": rgba(80, 62, 58),
        "blocked": rgba(32, 24, 22), "grid_line": rgba(52, 42, 40),
        "accent": rgba(200, 60, 50), "detail": rgba(130, 50, 40),
    },
    # Ch6: Core Facility — deep tech blue, glowing
    6: {
        "floor": rgba(25, 32, 48), "floor_alt": rgba(28, 36, 52),
        "path": rgba(40, 55, 80), "path_edge": rgba(50, 68, 100),
        "blocked": rgba(20, 24, 38), "grid_line": rgba(35, 42, 58),
        "accent": rgba(50, 180, 220), "detail": rgba(40, 120, 160),
    },
}

# -- Status effect colors --
STATUS = {
    "slow": rgba(80, 120, 255), "dot": rgba(200, 50, 50),
    "sterilized": rgba(200, 200, 255), "frozen": rgba(100, 220, 255),
    "marked": rgba(255, 150, 200), "catalyzed": rgba(200, 100, 230),
    "burning": rgba(255, 140, 40), "shielded": rgba(100, 200, 255),
}

# -- Common structural colors --
OUTLINE = rgba(15, 15, 20)
OUTLINE_LIGHT = rgba(40, 42, 50)
METAL_HI = rgba(190, 195, 205)
METAL_MID = rgba(140, 145, 155)
METAL_DK = rgba(95, 100, 110)
METAL_SH = rgba(60, 65, 75)
GLASS_HI = rgba(200, 220, 240, 180)
GLASS_MID = rgba(160, 185, 210, 150)
