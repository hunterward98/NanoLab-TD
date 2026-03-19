class_name Damage
extends RefCounted

## Calculate damage with weakness/resistance/armor/status effects.
## Returns effective damage (negative = healing for ChemicalHeals).
## For continuous damage (towers that deal damage*dt each frame), pass
## armor_scale=dt so armor is proportionally reduced per tick. Without this,
## armor completely negates continuous towers since each tiny tick is
## individually reduced by the full armor value.
static func calc_damage(base_damage: float, category: int,
		hp: float, armor: float, edef: EnemyDef,
		status: Dictionary, armor_scale: float = 1.0) -> float:
	var dmg := base_damage

	# ChemicalHeals: C. difficile — chemical damage heals instead
	if Enums.has_ability(edef.abilities, Enums.EnemyAbility.CHEMICAL_HEALS) \
			and category == Enums.DamageCategory.CHEMICAL:
		return -dmg

	# Weakness/resistance (supports dual weakness)
	if category != Enums.DamageCategory.NONE:
		if edef.weakness == category or edef.weakness2 == category:
			dmg *= 1.5
		if edef.resistance == category:
			dmg *= 0.5

	# Status effect multipliers
	if status.get("sterilized", false):
		dmg *= 1.3
	if status.get("catalyzed", false):
		dmg *= 1.5
	var mark_bonus: float = status.get("mark_bonus", 0.0)
	if mark_bonus > 0:
		dmg *= (1.0 + mark_bonus)

	# Armor (reduced by status, scaled for continuous damage)
	var effective_armor: float = armor - status.get("armor_reduction", 0.0)
	if effective_armor < 0:
		effective_armor = 0
	dmg -= effective_armor * armor_scale

	return maxf(dmg, 0.0)

## Apply damage with Biofilm Colony shield redirect
static func apply_damage_shielded(gs: GameState, target: Node2D, dmg: float) -> void:
	if dmg <= 0:
		# Allow healing (ChemicalHeals)
		target.current_hp -= dmg
		target.current_hp = minf(target.current_hp, target.max_hp)
		return

	var remaining := dmg

	# Periodic shield on the target absorbs damage first
	if target.shielded and target.shield > 0:
		var absorbed := minf(remaining, target.shield)
		target.shield -= absorbed
		remaining -= absorbed
		if remaining <= 0:
			return

	# Check for nearby Biofilm Colony shields
	for enemy in gs.get_enemies():
		if enemy == target or remaining <= 0:
			continue
		var edef: EnemyDef = GameData.get_enemy_def(enemy.enemy_type)
		if not Enums.has_ability(edef.abilities, Enums.EnemyAbility.SHIELD_AURA):
			continue
		if enemy.shield <= 0:
			continue
		if enemy.position.distance_to(target.position) > edef.ability_param:
			continue
		var absorbed := minf(remaining, enemy.shield)
		enemy.shield -= absorbed
		remaining -= absorbed

	target.current_hp -= remaining
