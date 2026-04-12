"""Shared constants for the sprite generation pipeline."""

import os

# Sprite dimensions (must match C++ constants in components.h)
CELL_SIZE = 40
TOWER_SPRITE_SIZE = 32
ENEMY_SPRITE_SIZE = 32
ENEMY_SPAWNED_SIZE = 16
BOSS_SPRITE_SIZE = 48
TILE_SIZE = 40
UI_ICON_SIZE = 16
PROJECTILE_SIZE = 8
EFFECT_SIZE = 32

# Grid dimensions
GRID_COLS = 26
GRID_ROWS = 17
HUD_HEIGHT = 40
PANEL_WIDTH = 240
WINDOW_WIDTH = 1280
WINDOW_HEIGHT = 720

# Animation frame counts
TOWER_IDLE_FRAMES = 4
TOWER_ATTACK_FRAMES = 5
TOWER_PLACEMENT_FRAMES = 4
TOWER_DESTRUCTION_FRAMES = 5
TOWER_POWERDOWN_FRAMES = 3

ENEMY_MOVE_FRAMES = 4
ENEMY_DEATH_FRAMES = 5
ENEMY_SPECIAL_FRAMES = 4

# Frame durations (seconds)
TOWER_IDLE_DURATION = 0.3
TOWER_ATTACK_DURATION = 0.1
TOWER_PLACEMENT_DURATION = 0.08
TOWER_DESTRUCTION_DURATION = 0.12
TOWER_POWERDOWN_DURATION = 0.15

ENEMY_MOVE_DURATION = 0.15
ENEMY_DEATH_DURATION = 0.1
ENEMY_SPECIAL_DURATION = 0.12

# Paths
PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ASSET_DIR = os.path.join(PROJECT_ROOT, "assets", "sprites")
RAW_DIR = os.path.join(ASSET_DIR, "raw")
TOWER_RAW_DIR = os.path.join(RAW_DIR, "towers")
ENEMY_RAW_DIR = os.path.join(RAW_DIR, "enemies")
TILE_RAW_DIR = os.path.join(RAW_DIR, "tiles")
UI_RAW_DIR = os.path.join(RAW_DIR, "ui")
EFFECT_RAW_DIR = os.path.join(RAW_DIR, "effects")

# Tower type names (must match TowerType enum order in components.h)
TOWER_TYPES = [
    "halogen_lamp", "disinfectant_sprayer", "centrifuge", "microscope_laser",
    "autoclave", "pipette_dropper", "magnetic_stirrer", "bunsen_burner",
    "cryogenic_cooler", "antibody_injector", "ph_modulator", "solar_cell_array",
    "uv_c_sterilizer", "phage_deployer", "sonic_disruptor", "cryo_jet",
    "photocatalytic_oxidizer", "enzyme_sprayer", "electroporation_array", "containment_drone",
]

# Tower tier names
TOWER_TIERS = ["base", "tier2", "path_a", "path_b", "path_c"]

# Enemy type names (must match EnemyType enum order in components.h)
ENEMY_TYPES = [
    "rhinovirus", "e_coli", "dust_mite", "candida_yeast", "pollen_spore",
    "staphylococcus", "influenza", "salmonella", "strep_chain", "aspergillus",
    "rotavirus", "giardia", "mrsa", "norovirus", "tuberculosis", "plasmodium",
    "hookworm", "h_pylori", "hiv", "rabies_virus", "anthrax_spore",
    "c_difficile", "prion", "necrotizing_fasciitis", "ebola_virus",
    "bubonic_plague", "smallpox", "biofilm_colony", "superbug",
    "pandemic_omega",
    # New regular enemies
    "ringworm", "amoeba", "tapeworm", "toxoplasma",
    "botulinum", "cordyceps", "naegleria", "prion_sprinter",
    # Spawned types
    "mini_yeast", "tiny_spore", "pox_node", "cordyceps_sporeling",
    # Boss enemies
    "boss_mega_rhinovirus", "boss_ultra_salmonella", "boss_omega_tuberculosis",
    "boss_prion_prime", "boss_superbug_supreme", "boss_pandemic_omega",
    "boss_cordyceps_colossus", "boss_naegleria_devourer",
    "boss_biofilm_leviathan", "boss_patient_zero",
]

# Enemy tiers (index into ENEMY_TYPES -> tier number)
ENEMY_TIERS = {
    "rhinovirus": 1, "e_coli": 1, "dust_mite": 1, "candida_yeast": 1,
    "pollen_spore": 1, "staphylococcus": 1,
    "influenza": 2, "salmonella": 2, "strep_chain": 2, "aspergillus": 2,
    "rotavirus": 2, "giardia": 2,
    "ringworm": 2, "amoeba": 2,
    "mrsa": 3, "norovirus": 3, "tuberculosis": 3, "plasmodium": 3,
    "hookworm": 3, "h_pylori": 3,
    "tapeworm": 3, "toxoplasma": 3,
    "hiv": 4, "rabies_virus": 4, "anthrax_spore": 4, "c_difficile": 4,
    "prion": 4, "necrotizing_fasciitis": 4,
    "botulinum": 4, "cordyceps": 4,
    "ebola_virus": 5, "bubonic_plague": 5, "smallpox": 5,
    "biofilm_colony": 5, "superbug": 5, "pandemic_omega": 5,
    "naegleria": 5, "prion_sprinter": 5,
    "mini_yeast": 1, "tiny_spore": 1, "pox_node": 5, "cordyceps_sporeling": 1,
    # Boss enemies (tier 6)
    "boss_mega_rhinovirus": 6, "boss_ultra_salmonella": 6,
    "boss_omega_tuberculosis": 6, "boss_prion_prime": 6,
    "boss_superbug_supreme": 6, "boss_pandemic_omega": 6,
    "boss_cordyceps_colossus": 6, "boss_naegleria_devourer": 6,
    "boss_biofilm_leviathan": 6, "boss_patient_zero": 6,
}

# Tower mechanic mapping (must match TowerMechanic enum in game_systems.gd)
# Used by derive_attack_animations.py to generate mechanic-specific attack frames
TOWER_MECHANICS = {
    "halogen_lamp": "PASSIVE_AOE",
    "disinfectant_sprayer": "TARGETED_CONE",
    "centrifuge": "KNOCKBACK_AURA",
    "microscope_laser": "LOCK_ON_BEAM",
    "autoclave": "BURST_AOE",
    "pipette_dropper": "ZONE_DROP",
    "magnetic_stirrer": "SLOW_AURA",
    "bunsen_burner": "DIRECTIONAL",
    "cryogenic_cooler": "SLOW_AURA",
    "antibody_injector": "DART_SHOOTER",
    "ph_modulator": "PASSIVE_AOE",
    "solar_cell_array": "BATTERY_GEN",
    "uv_c_sterilizer": "PASSIVE_AOE",
    "phage_deployer": "DEPLOY_SWARM",
    "sonic_disruptor": "BURST_AOE",
    "cryo_jet": "DART_SHOOTER",
    "photocatalytic_oxidizer": "DIRECTIONAL",
    "enzyme_sprayer": "TARGETED_CONE",
    "electroporation_array": "CHAIN_LIGHTNING",
    "containment_drone": "TETHER_BEAM",
}

# 8 rotation directions for PixelLab character generation
ROTATION_DIRECTIONS = [
    "south", "south-west", "west", "north-west",
    "north", "north-east", "east", "south-east",
]
