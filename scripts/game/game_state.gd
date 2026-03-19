class_name GameState
extends RefCounted

## Grid and layout constants
const CELL_SIZE := 40
const GRID_COLS := 26
const GRID_ROWS := 17
const HUD_HEIGHT := 40
const PANEL_WIDTH := 240
const GAME_OFFSET_X := 0
const GAME_OFFSET_Y := HUD_HEIGHT
const TOWER_VISUAL_SIZE := 30.0
const ENEMY_VISUAL_SIZE := 16.0

## Grid: 0=buildable, 1=path, 2=tower, 3=blocked
var grid: Array[int] = []

## Paths (world coordinates, computed from level paths)
var paths: Array = []  # Array of {waypoints: Array[Vector2], segment_lengths: Array[float], total_length: float}

## Wave state
var wave_defs: Array = []
var current_wave: int = 0
var current_group: int = 0
var enemies_spawned: int = 0
var spawn_timer: float = 0.0
var wave_delay_timer: float = 0.0
var spawning_active: bool = false
var enemies_alive: int = 0

## Economy
var gold: int = 0
var battery: float = 0.0
var battery_max: float = 0.0
var lives: int = 0
var lives_max: int = 0

## Game phase
var phase: int = Enums.GamePhase.PREP
var prep_timer: float = 0.0

## UI state
var selected_tower_type: int = Enums.TowerType.HALOGEN_LAMP
var has_tower_selected: bool = false
var hover_gx: int = -1
var hover_gy: int = -1
var hover_valid: bool = false

## Stats
var enemies_killed: int = 0
var total_waves: int = 0
var star_rating: int = 0
var breach_count: int = 0

## Events (drained by GameScene each frame)
var events: Array = []

## Node references (set by GameScene)
var enemy_container: Node2D
var tower_container: Node2D
var zone_container: Node2D

func init_grid() -> void:
	grid.resize(GRID_COLS * GRID_ROWS)
	grid.fill(0)

static func grid_to_world(gx: int, gy: int) -> Vector2:
	return Vector2(
		GAME_OFFSET_X + gx * CELL_SIZE + CELL_SIZE / 2.0,
		GAME_OFFSET_Y + gy * CELL_SIZE + CELL_SIZE / 2.0
	)

static func world_to_grid(world_pos: Vector2) -> Vector2i:
	return Vector2i(
		int((world_pos.x - GAME_OFFSET_X) / CELL_SIZE),
		int((world_pos.y - GAME_OFFSET_Y) / CELL_SIZE)
	)

static func grid_in_bounds(gx: int, gy: int) -> bool:
	return gx >= 0 and gx < GRID_COLS and gy >= 0 and gy < GRID_ROWS

static func grid_cell_rect(gx: int, gy: int) -> Rect2:
	return Rect2(
		GAME_OFFSET_X + gx * CELL_SIZE,
		GAME_OFFSET_Y + gy * CELL_SIZE,
		CELL_SIZE, CELL_SIZE
	)

func get_enemies() -> Array:
	if enemy_container:
		return enemy_container.get_children()
	return []

func get_towers() -> Array:
	if tower_container:
		return tower_container.get_children()
	return []

func get_zones() -> Array:
	if zone_container:
		return zone_container.get_children()
	return []

## Total count of all active entities (enemies + towers + zones).
func get_entity_count() -> int:
	var count: int = 0
	if enemy_container:
		count += enemy_container.get_child_count()
	if tower_container:
		count += tower_container.get_child_count()
	if zone_container:
		count += zone_container.get_child_count()
	return count

## Returns true when entity count exceeds the high-load threshold (100).
func is_high_load() -> bool:
	return get_entity_count() > 100
