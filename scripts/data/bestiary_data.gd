class_name BestiaryData
## Static helpers for bestiary: chapter mapping, ability names, damage category names.

## Maps enemy type index to chapter number (1-10). Spawned types return 0.
static func get_enemy_chapter(type: int) -> int:
	var E := Enums.EnemyType
	# Bosses — use boss_chapter from their EnemyDef
	if type >= E.BOSS_MEGA_RHINOVIRUS and type < E.COUNT:
		return 0  # handled via EnemyDef.boss_chapter
	# Spawned types — no chapter
	if type >= E.MINI_YEAST and type <= E.CORDYCEPS_SPORELING:
		return 0
	# Regular enemies by tier range
	if type <= E.STAPHYLOCOCCUS:
		return 1  # Tier 1 — Chapter 1
	if type <= E.AMOEBA:
		return 2  # Tier 2 — Chapter 2
	if type <= E.TOXOPLASMA:
		return 3  # Tier 3 — Chapter 3
	if type <= E.CORDYCEPS:
		return 5  # Tier 4 — Chapters 4-6
	if type <= E.PANDEMIC_OMEGA:
		return 7  # Tier 5 — Chapters 7-8
	if type <= E.PRION_SPRINTER:
		return 8  # Late tier 5
	return 0


## Returns enemy types that belong to a specific chapter (1-10).
static func get_enemies_for_chapter(chapter: int) -> Array[int]:
	var result: Array[int] = []
	var E := Enums.EnemyType
	for i in E.COUNT:
		if i >= E.MINI_YEAST and i <= E.CORDYCEPS_SPORELING:
			continue  # skip spawned
		if i >= E.BOSS_MEGA_RHINOVIRUS:
			continue  # skip bosses
		if get_enemy_chapter(i) == chapter:
			result.append(i)
	return result


## Returns all boss enemy type indices.
static func get_boss_types() -> Array[int]:
	var result: Array[int] = []
	var E := Enums.EnemyType
	for i in range(E.BOSS_MEGA_RHINOVIRUS, E.COUNT):
		result.append(i)
	return result


## Returns all regular (non-spawned, non-boss) enemy type indices.
static func get_regular_types() -> Array[int]:
	var result: Array[int] = []
	var E := Enums.EnemyType
	for i in E.COUNT:
		if i >= E.MINI_YEAST and i <= E.CORDYCEPS_SPORELING:
			continue
		if i >= E.BOSS_MEGA_RHINOVIRUS:
			continue
		result.append(i)
	return result


## Returns all enemy types (including spawned and bosses).
static func get_all_types() -> Array[int]:
	var result: Array[int] = []
	for i in Enums.EnemyType.COUNT:
		result.append(i)
	return result


## Returns human-readable name for a damage category.
static func get_damage_name(cat: int) -> String:
	match cat:
		Enums.DamageCategory.HEAT: return TranslationServer.translate("DMG_HEAT")
		Enums.DamageCategory.CHEMICAL: return TranslationServer.translate("DMG_CHEMICAL")
		Enums.DamageCategory.COLD: return TranslationServer.translate("DMG_COLD")
		Enums.DamageCategory.LIGHT: return TranslationServer.translate("DMG_LIGHT")
		Enums.DamageCategory.PHYSICAL: return TranslationServer.translate("DMG_PHYSICAL")
		Enums.DamageCategory.BIO: return TranslationServer.translate("DMG_BIO")
		_: return TranslationServer.translate("DMG_NONE")


## Returns color for a damage category.
static func get_damage_color(cat: int) -> Color:
	match cat:
		Enums.DamageCategory.HEAT: return Color8(255, 130, 50)
		Enums.DamageCategory.CHEMICAL: return Color8(80, 200, 80)
		Enums.DamageCategory.COLD: return Color8(100, 200, 255)
		Enums.DamageCategory.LIGHT: return Color8(255, 255, 100)
		Enums.DamageCategory.PHYSICAL: return Color8(180, 180, 200)
		Enums.DamageCategory.BIO: return Color8(255, 120, 180)
		_: return Color8(140, 140, 140)


## Returns list of ability names for an ability bitmask.
static func get_ability_names(flags: int) -> Array[String]:
	var names: Array[String] = []
	var ability_map := _get_ability_name_map()
	for bit in ability_map:
		if (flags & bit) != 0:
			names.append(ability_map[bit])
	return names


static func _get_ability_name_map() -> Dictionary:
	var A := Enums.EnemyAbility
	return {
		A.SPLIT_ON_DEATH: TranslationServer.translate("ABILITY_SPLIT_ON_DEATH"),
		A.RANGE_DEBUFF: TranslationServer.translate("ABILITY_RANGE_DEBUFF"),
		A.MUTATE_AT_HALF: TranslationServer.translate("ABILITY_MUTATE_AT_HALF"),
		A.TOXIN_TRAIL: TranslationServer.translate("ABILITY_TOXIN_TRAIL"),
		A.CHAIN_LINK: TranslationServer.translate("ABILITY_CHAIN_LINK"),
		A.SPAWN_ON_DEATH: TranslationServer.translate("ABILITY_SPAWN_ON_DEATH"),
		A.SPEED_BUFF: TranslationServer.translate("ABILITY_SPEED_BUFF"),
		A.PERIODIC_SHIELD: TranslationServer.translate("ABILITY_PERIODIC_SHIELD"),
		A.REGENERATION: TranslationServer.translate("ABILITY_REGENERATION"),
		A.CHEMICAL_HEALS: TranslationServer.translate("ABILITY_CHEMICAL_HEALS"),
		A.DISABLE_TOWER: TranslationServer.translate("ABILITY_DISABLE_TOWER"),
		A.ENRAGE_AURA: TranslationServer.translate("ABILITY_ENRAGE_AURA"),
		A.TOXIC_DEATH: TranslationServer.translate("ABILITY_TOXIC_DEATH"),
		A.UNKILLABLE: TranslationServer.translate("ABILITY_UNKILLABLE"),
		A.HEMORRHAGE: TranslationServer.translate("ABILITY_HEMORRHAGE"),
		A.INFECT_TOWER: TranslationServer.translate("ABILITY_INFECT_TOWER"),
		A.CREATE_NODES: TranslationServer.translate("ABILITY_CREATE_NODES"),
		A.SHIELD_AURA: TranslationServer.translate("ABILITY_SHIELD_AURA"),
		A.REQUIRE_DEBUFF: TranslationServer.translate("ABILITY_REQUIRE_DEBUFF"),
		A.PHASE_SHIFT: TranslationServer.translate("ABILITY_PHASE_SHIFT"),
		A.POWER_SCALING: TranslationServer.translate("ABILITY_POWER_SCALING"),
	}
