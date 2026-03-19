class_name EnemyDef
extends Resource

@export var type: int = 0  # Enums.EnemyType
@export var enemy_name: String = ""
@export var hp: float = 0.0
@export var speed: float = 0.0
@export var armor: float = 0.0
@export var life_damage: int = 1
@export var gold_reward: int = 0
@export var weakness: int = Enums.DamageCategory.NONE
@export var weakness2: int = Enums.DamageCategory.NONE  # dual weakness support
@export var resistance: int = Enums.DamageCategory.NONE
@export var color: Color = Color.WHITE
@export var tier: int = 1
@export var abilities: int = Enums.EnemyAbility.NONE  # bitmask
@export var spawn_type: int = 0  # Enums.EnemyType
@export var spawn_count: int = 0
@export var regen_rate: float = 0.0
@export var ability_param: float = 0.0
@export var is_boss: bool = false
@export var boss_chapter: int = 0  # which chapter this boss appears in (1-10)
@export var visual_size: float = 16.0  # sprite size (16 regular, 48 boss)
@export var flavor_text: String = ""
