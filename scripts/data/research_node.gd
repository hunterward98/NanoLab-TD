class_name ResearchNodeDef
extends Resource

@export var node_name: String = ""
@export var description: String = ""
@export var category: int = Enums.ResearchCategory.TOWER_UNLOCK
@export var cost_rp: int = 0
@export var tower: int = Enums.TowerType.COUNT  # For tower-specific nodes
@export var path_index: int = 0  # 0=A, 1=B, 2=C
@export var prerequisite: int = -1  # Index into research tree, -1 = none
@export var ability: int = Enums.AbilityType.COUNT  # For ability nodes (COUNT = N/A)
@export var upgrade_aspect: String = ""  # e.g., "damage", "range", "duration", "cooldown"
@export var upgrade_level: int = 0  # Which level of this upgrade (1, 2, 3)
