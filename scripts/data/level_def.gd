class_name LevelDef
extends Resource

@export var id: int = 0
@export var level_name: String = ""
@export var starting_gold: int = 300
@export var starting_lives: int = 20
@export var battery_capacity: float = 500.0
@export var chapter: int = 0  # 0-5

## Grid coordinates of blocked (non-buildable) cells: [[x,y], ...]
@export var blocked_cells: Array = []

## Paths: Array of path definitions. Each path is an array of [x,y] waypoints.
@export var paths: Array = []

## Waves: Array of wave definitions.
## Each wave: { "delay": float, "groups": [{ "type": EnemyType, "count": int, "interval": float }] }
@export var waves: Array = []
