extends RefCounted

## Represents a single bot decision during automated play.

enum Type { PLACE, UPGRADE, SELL, USE_ABILITY, SKIP }

var type: int = Type.SKIP
var tower_type: int = -1       ## TowerType enum for PLACE
var grid_x: int = 0
var grid_y: int = 0
var target_tier: int = -1      ## Upgrade tier for UPGRADE
var ability_type: int = -1     ## AbilityType enum for USE_ABILITY
var ability_pos: Vector2 = Vector2.ZERO  ## World position for USE_ABILITY

const _Self := preload("res://tools/autoplay/bot_action.gd")


static func place(ttype: int, gx: int, gy: int) -> RefCounted:
	var a: RefCounted = _Self.new()
	a.type = Type.PLACE
	a.tower_type = ttype
	a.grid_x = gx
	a.grid_y = gy
	return a


static func upgrade(gx: int, gy: int, tier: int) -> RefCounted:
	var a: RefCounted = _Self.new()
	a.type = Type.UPGRADE
	a.grid_x = gx
	a.grid_y = gy
	a.target_tier = tier
	return a


static func sell(gx: int, gy: int) -> RefCounted:
	var a: RefCounted = _Self.new()
	a.type = Type.SELL
	a.grid_x = gx
	a.grid_y = gy
	return a


static func use_ability(atype: int, pos: Vector2) -> RefCounted:
	var a: RefCounted = _Self.new()
	a.type = Type.USE_ABILITY
	a.ability_type = atype
	a.ability_pos = pos
	return a


static func skip() -> RefCounted:
	return _Self.new()


func _to_string() -> String:
	match type:
		Type.PLACE:
			return "PLACE tower=%d at (%d,%d)" % [tower_type, grid_x, grid_y]
		Type.UPGRADE:
			return "UPGRADE at (%d,%d) to tier %d" % [grid_x, grid_y, target_tier]
		Type.SELL:
			return "SELL at (%d,%d)" % [grid_x, grid_y]
		Type.USE_ABILITY:
			return "ABILITY %d at %s" % [ability_type, ability_pos]
	return "SKIP"


func to_dict() -> Dictionary:
	return {
		"type": type, "tower_type": tower_type,
		"grid_x": grid_x, "grid_y": grid_y,
		"target_tier": target_tier,
		"ability_type": ability_type,
		"ability_pos": [ability_pos.x, ability_pos.y],
	}
