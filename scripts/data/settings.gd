class_name GameSettings
extends Resource

# Audio
@export var master_volume: float = 1.0
@export var bgm_volume: float = 0.8
@export var sfx_volume: float = 1.0
@export var ambient_volume: float = 0.6

# Display
@export var text_scale: float = 1.0
@export var screen_shake: bool = false
@export var show_fps: bool = false

# Gameplay
@export var default_game_speed: int = 1
@export var auto_start_waves: bool = false
@export var camera_pan_sensitivity: float = 1.0
@export var camera_zoom_sensitivity: float = 1.0
@export var camera_edge_pan: bool = true

# Language
@export var language: String = "en"
