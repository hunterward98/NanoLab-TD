class_name TowerDef
extends Resource

## One tier of a tower's stats
@export var type: int = 0  # Enums.TowerType
@export var tower_name: String = ""
@export var gold_cost: int = 0
@export var range_radius: float = 0.0
@export var damage: float = 0.0
@export var fire_rate: float = 0.0  # seconds between attacks; 0 = continuous
@export var dmg_cat: int = Enums.DamageCategory.NONE
@export var mechanic: int = Enums.TowerMechanic.PASSIVE_AOE
@export var battery_drain: float = 0.0  # negative = generation
@export var color: Color = Color.WHITE
@export var slow_percent: float = 0.0
@export var special_param: float = 0.0
@export var special_param2: float = 0.0
@export var double_wide: bool = false
