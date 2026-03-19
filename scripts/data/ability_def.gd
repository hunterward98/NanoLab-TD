class_name AbilityDef
extends Resource

## Definition for a player ability — stats and unlock requirements.

@export var type: int = 0  # Enums.AbilityType
@export var ability_name: String = ""
@export var description: String = ""
@export var dmg_category: int = Enums.DamageCategory.NONE
@export var base_damage: float = 0.0
@export var base_radius: float = 0.0
@export var base_duration: float = 0.0
@export var base_cooldown: float = 30.0
@export var slow_percent: float = 0.0
@export var effect_type: String = "zone"  # zone, burst, path_block, global_buff, utility
@export var unlock_type: String = "story"  # story or research
@export var unlock_chapter: int = 0
@export var unlock_cost_rp: int = 0
