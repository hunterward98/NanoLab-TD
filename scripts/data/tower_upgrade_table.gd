class_name TowerUpgradeTable
extends Resource

## Full upgrade table for one tower type: 5 tiers [base, tier2, pathA, pathB, pathC]
@export var tiers: Array[TowerDef] = []
@export var num_paths: int = 2  # 2 or 3

func get_base() -> TowerDef:
	return tiers[Enums.UPGRADE_BASE]

func get_tier(tier: int) -> TowerDef:
	return tiers[clampi(tier, 0, 4)]

func get_upgrade_cost(_from_tier: int, to_tier: int) -> int:
	return get_tier(to_tier).gold_cost
