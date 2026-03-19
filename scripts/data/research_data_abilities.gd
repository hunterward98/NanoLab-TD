class_name ResearchDataAbilities
## Ability research node definitions — unlocks and per-aspect upgrades.
## Kept separate from game_data.gd to respect the 500-line limit.

## Create a research node for an ability unlock.
static func _abn(n: String, desc: String, cost: int,
		ab: int, prereq: int = -1) -> ResearchNodeDef:
	var r := ResearchNodeDef.new()
	r.node_name = n; r.description = desc
	r.category = Enums.ResearchCategory.ABILITY_UNLOCK
	r.cost_rp = cost; r.ability = ab; r.prerequisite = prereq
	return r

## Create a research node for an ability upgrade aspect.
static func _abu(n: String, desc: String, cost: int,
		ab: int, aspect: String, level: int, prereq: int = -1) -> ResearchNodeDef:
	var r := ResearchNodeDef.new()
	r.node_name = n; r.description = desc
	r.category = Enums.ResearchCategory.ABILITY_UPGRADE
	r.cost_rp = cost; r.ability = ab
	r.upgrade_aspect = aspect; r.upgrade_level = level
	r.prerequisite = prereq
	return r

## Append all ability research nodes to the given array.
## base_index is the index of the first node appended (for prerequisite chaining).
static func append_all(nodes: Array[ResearchNodeDef], base_index: int) -> void:
	_append_unlocks(nodes, base_index)
	_append_upgrades(nodes, base_index)

## --- Ability Unlocks (6 nodes, indices base+0 through base+5) ---
static func _append_unlocks(nodes: Array[ResearchNodeDef], bi: int) -> void:
	var A := Enums.AbilityType
	nodes.append_array([
		# bi+0: Iso Alcohol Wash — 1 RP freebie
		_abn("Iso Alcohol Wash", "Unlock Iso Alcohol Wash ability", 1, A.ISO_ALCOHOL_WASH),
		# bi+1: Emergency Freeze — 2 RP, story-gated Ch1
		_abn("Emergency Freeze", "Unlock Emergency Freeze ability", 2, A.EMERGENCY_FREEZE),
		# bi+2: UV Flash — 3 RP, story-gated Ch3
		_abn("UV Flash", "Unlock UV Flash ability", 3, A.UV_FLASH),
		# bi+3: Quarantine Barrier — 5 RP, Ch5
		_abn("Quarantine Barrier", "Unlock Quarantine Barrier ability", 5, A.QUARANTINE_BARRIER),
		# bi+4: Adrenaline Surge — 5 RP, Ch7
		_abn("Adrenaline Surge", "Unlock Adrenaline Surge ability", 5, A.ADRENALINE_SURGE),
		# bi+5: Emergency Power — 5 RP, Ch9
		_abn("Emergency Power", "Unlock Emergency Power ability", 5, A.EMERGENCY_POWER),
	])

## --- Ability Upgrades (46 nodes, indices bi+6 through bi+51) ---
static func _append_upgrades(nodes: Array[ResearchNodeDef], bi: int) -> void:
	var A := Enums.AbilityType
	# Iso Alcohol Wash upgrades (9 nodes: bi+6 through bi+14)
	_append_iso_wash(nodes, A.ISO_ALCOHOL_WASH, bi + 0, bi)
	# Emergency Freeze upgrades (7 nodes: bi+15 through bi+21)
	_append_emergency_freeze(nodes, A.EMERGENCY_FREEZE, bi + 1, bi)
	# UV Flash upgrades (9 nodes: bi+22 through bi+30)
	_append_uv_flash(nodes, A.UV_FLASH, bi + 2, bi)
	# Quarantine Barrier upgrades (7 nodes: bi+31 through bi+37)
	_append_quarantine(nodes, A.QUARANTINE_BARRIER, bi + 3, bi)
	# Adrenaline Surge upgrades (7 nodes: bi+38 through bi+44)
	_append_adrenaline(nodes, A.ADRENALINE_SURGE, bi + 4, bi)
	# Emergency Power upgrades (7 nodes: bi+45 through bi+51)
	_append_emergency_power(nodes, A.EMERGENCY_POWER, bi + 5, bi)

# --- Iso Alcohol Wash: Damage+(3), Range+(2), Duration+(2), Cooldown-(2) = 9 ---
static func _append_iso_wash(nodes: Array[ResearchNodeDef], ab: int,
		unlock_idx: int, bi: int) -> void:
	# Damage: bi+6, bi+7, bi+8
	nodes.append(_abu("Wash Damage I",   "+15% wash damage",   2, ab, "damage", 1, unlock_idx))
	nodes.append(_abu("Wash Damage II",  "+15% wash damage",   2, ab, "damage", 2, bi + 6))
	nodes.append(_abu("Wash Damage III", "+15% wash damage",   2, ab, "damage", 3, bi + 7))
	# Range: bi+9, bi+10
	nodes.append(_abu("Wash Range I",    "+10 wash radius",    2, ab, "range", 1, unlock_idx))
	nodes.append(_abu("Wash Range II",   "+10 wash radius",    2, ab, "range", 2, bi + 9))
	# Duration: bi+11, bi+12
	nodes.append(_abu("Wash Duration I", "+3s wash duration",  2, ab, "duration", 1, unlock_idx))
	nodes.append(_abu("Wash Duration II","+3s wash duration",  2, ab, "duration", 2, bi + 11))
	# Cooldown: bi+13, bi+14
	nodes.append(_abu("Wash Cooldown I", "-4s wash cooldown",  2, ab, "cooldown", 1, unlock_idx))
	nodes.append(_abu("Wash Cooldown II","-4s wash cooldown",  2, ab, "cooldown", 2, bi + 13))

# --- Emergency Freeze: Duration+(3), Range+(2), Cooldown-(2) = 7 ---
static func _append_emergency_freeze(nodes: Array[ResearchNodeDef], ab: int,
		unlock_idx: int, bi: int) -> void:
	# Duration: bi+15, bi+16, bi+17
	nodes.append(_abu("Freeze Duration I",  "+1s freeze time",  2, ab, "duration", 1, unlock_idx))
	nodes.append(_abu("Freeze Duration II", "+1s freeze time",  2, ab, "duration", 2, bi + 15))
	nodes.append(_abu("Freeze Duration III","+1s freeze time",  2, ab, "duration", 3, bi + 16))
	# Range: bi+18, bi+19
	nodes.append(_abu("Freeze Range I",     "+15 freeze radius",2, ab, "range", 1, unlock_idx))
	nodes.append(_abu("Freeze Range II",    "+15 freeze radius",2, ab, "range", 2, bi + 18))
	# Cooldown: bi+20, bi+21
	nodes.append(_abu("Freeze Cooldown I",  "-5s freeze CD",    2, ab, "cooldown", 1, unlock_idx))
	nodes.append(_abu("Freeze Cooldown II", "-5s freeze CD",    2, ab, "cooldown", 2, bi + 20))

# --- UV Flash: Damage+(3), Range+(2), Sterilize+(2), Cooldown-(2) = 9 ---
static func _append_uv_flash(nodes: Array[ResearchNodeDef], ab: int,
		unlock_idx: int, bi: int) -> void:
	# Damage: bi+22, bi+23, bi+24
	nodes.append(_abu("UV Damage I",     "+20% UV damage",     2, ab, "damage", 1, unlock_idx))
	nodes.append(_abu("UV Damage II",    "+20% UV damage",     2, ab, "damage", 2, bi + 22))
	nodes.append(_abu("UV Damage III",   "+20% UV damage",     2, ab, "damage", 3, bi + 23))
	# Range: bi+25, bi+26
	nodes.append(_abu("UV Range I",      "+15 UV radius",      2, ab, "range", 1, unlock_idx))
	nodes.append(_abu("UV Range II",     "+15 UV radius",      3, ab, "range", 2, bi + 25))
	# Sterilize: bi+27, bi+28
	nodes.append(_abu("UV Sterilize I",  "+2s sterilize time", 3, ab, "sterilize", 1, unlock_idx))
	nodes.append(_abu("UV Sterilize II", "+2s sterilize time", 3, ab, "sterilize", 2, bi + 27))
	# Cooldown: bi+29, bi+30
	nodes.append(_abu("UV Cooldown I",   "-8s UV cooldown",    3, ab, "cooldown", 1, unlock_idx))
	nodes.append(_abu("UV Cooldown II",  "-8s UV cooldown",    3, ab, "cooldown", 2, bi + 29))

# --- Quarantine Barrier: Duration+(3), Width+(2), Cooldown-(2) = 7 ---
static func _append_quarantine(nodes: Array[ResearchNodeDef], ab: int,
		unlock_idx: int, bi: int) -> void:
	# Duration: bi+31, bi+32, bi+33
	nodes.append(_abu("Barrier Duration I",  "+1.5s barrier",   2, ab, "duration", 1, unlock_idx))
	nodes.append(_abu("Barrier Duration II", "+1.5s barrier",   2, ab, "duration", 2, bi + 31))
	nodes.append(_abu("Barrier Duration III","+1.5s barrier",   2, ab, "duration", 3, bi + 32))
	# Width: bi+34, bi+35
	nodes.append(_abu("Barrier Width I",     "+1 barrier cell", 3, ab, "width", 1, unlock_idx))
	nodes.append(_abu("Barrier Width II",    "+1 barrier cell", 3, ab, "width", 2, bi + 34))
	# Cooldown: bi+36, bi+37
	nodes.append(_abu("Barrier Cooldown I",  "-10s barrier CD", 3, ab, "cooldown", 1, unlock_idx))
	nodes.append(_abu("Barrier Cooldown II", "-10s barrier CD", 3, ab, "cooldown", 2, bi + 36))

# --- Adrenaline Surge: FireRate+(2), Duration+(2), Cooldown-(2), DmgBonus(1) = 7 ---
static func _append_adrenaline(nodes: Array[ResearchNodeDef], ab: int,
		unlock_idx: int, bi: int) -> void:
	# FireRate: bi+38, bi+39
	nodes.append(_abu("Surge Rate I",    "+10% fire rate boost",2, ab, "fire_rate", 1, unlock_idx))
	nodes.append(_abu("Surge Rate II",   "+10% fire rate boost",2, ab, "fire_rate", 2, bi + 38))
	# Duration: bi+40, bi+41
	nodes.append(_abu("Surge Duration I", "+3s surge duration", 2, ab, "duration", 1, unlock_idx))
	nodes.append(_abu("Surge Duration II","+3s surge duration", 2, ab, "duration", 2, bi + 40))
	# Cooldown: bi+42, bi+43
	nodes.append(_abu("Surge Cooldown I", "-15s surge CD",      3, ab, "cooldown", 1, unlock_idx))
	nodes.append(_abu("Surge Cooldown II","-15s surge CD",      3, ab, "cooldown", 2, bi + 42))
	# DmgBonus: bi+44
	nodes.append(_abu("Surge Damage",     "+15% tower damage",  4, ab, "damage_bonus", 1, unlock_idx))

# --- Emergency Power: DmgBonus+(2), BonusDur+(2), Cooldown-(2), Shield(1) = 7 ---
static func _append_emergency_power(nodes: Array[ResearchNodeDef], ab: int,
		unlock_idx: int, bi: int) -> void:
	# DmgBonus: bi+45, bi+46
	nodes.append(_abu("Power Damage I",   "+5% tower damage",  2, ab, "damage_bonus", 1, unlock_idx))
	nodes.append(_abu("Power Damage II",  "+5% tower damage",  2, ab, "damage_bonus", 2, bi + 45))
	# BonusDur: bi+47, bi+48
	nodes.append(_abu("Power Duration I", "+3s power duration", 2, ab, "bonus_duration", 1, unlock_idx))
	nodes.append(_abu("Power Duration II","+3s power duration", 2, ab, "bonus_duration", 2, bi + 47))
	# Cooldown: bi+49, bi+50
	nodes.append(_abu("Power Cooldown I", "-10s power CD",      3, ab, "cooldown", 1, unlock_idx))
	nodes.append(_abu("Power Cooldown II","-10s power CD",      3, ab, "cooldown", 2, bi + 49))
	# Shield: bi+51
	nodes.append(_abu("Power Shield",     "Temporary damage shield", 4, ab, "shield", 1, unlock_idx))
