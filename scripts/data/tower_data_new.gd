class_name TowerDataNew
extends RefCounted

## Tower data definitions for towers 13-20 (UV-C Sterilizer through Containment Drone)

static func _td(type: int, n: String, cost: int, rng: float, dmg: float,
		rate: float, cat: int, mech: int, batt: float, col: Color,
		slow: float = 0.0, sp1: float = 0.0, sp2: float = 0.0) -> TowerDef:
	var d := TowerDef.new()
	d.type = type; d.tower_name = n; d.gold_cost = cost; d.range_radius = rng
	d.damage = dmg; d.fire_rate = rate; d.dmg_cat = cat; d.mechanic = mech
	d.battery_drain = batt; d.color = col; d.slow_percent = slow
	d.special_param = sp1; d.special_param2 = sp2
	return d

static func _tbl(tiers: Array, paths: int) -> TowerUpgradeTable:
	var t := TowerUpgradeTable.new()
	t.tiers.assign(tiers)
	t.num_paths = paths
	return t

static func _empty(type: int, mech: int) -> TowerDef:
	return _td(type, "", 0, 0, 0, 0, Enums.DamageCategory.NONE, mech, 0, Color.BLACK)

static func init(upgrades: Array[TowerUpgradeTable]) -> void:
	_init_13_16(upgrades)
	_init_17_20(upgrades)

static func _init_13_16(u: Array[TowerUpgradeTable]) -> void:
	var T := Enums.TowerType
	var D := Enums.DamageCategory
	var M := Enums.TowerMechanic

	# T13: UV-C Sterilizer — PASSIVE_AOE, Light, 3.0 drain
	u[T.UV_C_STERILIZER] = _tbl([
		_td(T.UV_C_STERILIZER, "UV-C Sterilizer",    120, 90, 10, 0, D.LIGHT, M.PASSIVE_AOE, 3.0, Color(.63,.55,1), 0, 0, 0.3),
		_td(T.UV_C_STERILIZER, "UV-C Array",         170,110, 18, 0, D.LIGHT, M.PASSIVE_AOE, 4.0, Color(.67,.59,1), 0, 0, 0.4),
		_td(T.UV_C_STERILIZER, "Deep UV Purifier",   260,130, 30, 0, D.LIGHT, M.PASSIVE_AOE, 5.0, Color(.71,.63,1), 0, 0, 0.5),
		_td(T.UV_C_STERILIZER, "Pulsed UV Chamber",  240,100, 45,3.0, D.LIGHT, M.BURST_AOE,  6.0, Color(.75,.67,1), 0, 0, 0.3),
		_empty(T.UV_C_STERILIZER, M.PASSIVE_AOE),
	], 2)

	# T14: Phage Deployer — DEPLOY_SWARM (new), Bio, 0 drain
	u[T.PHAGE_DEPLOYER] = _tbl([
		_td(T.PHAGE_DEPLOYER, "Phage Deployer",     100,100, 15,2.0, D.BIO, M.DEPLOY_SWARM, 0, Color(.39,.86,.55), 0, 4.0, 0.5),
		_td(T.PHAGE_DEPLOYER, "Phage Factory",      150,120, 22,1.8, D.BIO, M.DEPLOY_SWARM, 0, Color(.43,.90,.59), 0, 5.0, 0.5),
		_td(T.PHAGE_DEPLOYER, "Lytic Swarm",        250,130, 35,1.5, D.BIO, M.DEPLOY_SWARM, 0, Color(.47,.94,.63), 0, 6.0, 0.6),
		_td(T.PHAGE_DEPLOYER, "Lysogenic Colony",   230,110, 20,2.5, D.BIO, M.DEPLOY_SWARM, 0, Color(.35,.82,.51), 0, 8.0, 0.4),
		_empty(T.PHAGE_DEPLOYER, M.DEPLOY_SWARM),
	], 2)

	# T15: Sonic Disruptor — BURST_AOE, Physical, 0 drain, double_wide
	var sd := [
		_td(T.SONIC_DISRUPTOR, "Sonic Disruptor",   130, 85, 40,3.5, D.PHYSICAL, M.BURST_AOE, 0, Color(.78,.78,.90)),
		_td(T.SONIC_DISRUPTOR, "Sonic Cannon",       180,100, 65,3.0, D.PHYSICAL, M.BURST_AOE, 0, Color(.82,.82,.94)),
		_td(T.SONIC_DISRUPTOR, "Resonance Array",    280,120, 50,2.5, D.PHYSICAL, M.BURST_AOE, 0, Color(.86,.86,.98), 0, 30.0),
		_td(T.SONIC_DISRUPTOR, "Shockwave Emitter",  260, 90,100,5.0, D.PHYSICAL, M.BURST_AOE, 0, Color(.74,.74,.86)),
		_empty(T.SONIC_DISRUPTOR, M.BURST_AOE),
	]
	for def in sd:
		if def.tower_name != "":
			def.double_wide = true
	u[T.SONIC_DISRUPTOR] = _tbl(sd, 2)

	# T16: Cryo Jet — DART_SHOOTER, Cold, 0 drain
	u[T.CRYO_JET] = _tbl([
		_td(T.CRYO_JET, "Cryo Jet",           90,120, 12,1.2, D.COLD, M.DART_SHOOTER, 0, Color(.47,.90,1), 0.15, 0.15, 3.0),
		_td(T.CRYO_JET, "Cryo Lance",        130,140, 20,1.0, D.COLD, M.DART_SHOOTER, 0, Color(.51,.94,1), 0.20, 0.20, 4.0),
		_td(T.CRYO_JET, "Absolute Zero Beam", 220,160, 35,0.8, D.COLD, M.DART_SHOOTER, 0, Color(.55,.98,1), 0.30, 0.30, 5.0),
		_td(T.CRYO_JET, "Cryo Cascade",      200,130, 18,1.5, D.COLD, M.DART_SHOOTER, 0, Color(.43,.86,1), 0.25, 0.20, 6.0),
		_empty(T.CRYO_JET, M.DART_SHOOTER),
	], 2)

static func _init_17_20(u: Array[TowerUpgradeTable]) -> void:
	var T := Enums.TowerType
	var D := Enums.DamageCategory
	var M := Enums.TowerMechanic
	var N := D.NONE

	# T17: Photocatalytic Oxidizer — DIRECTIONAL, Light, 4.0 drain, double_wide
	var po := [
		_td(T.PHOTOCATALYTIC_OXIDIZER, "Photocatalytic Oxidizer", 150,110, 18, 0, D.LIGHT, M.DIRECTIONAL, 4.0, Color(.86,.78,.31), 0, 25.0),
		_td(T.PHOTOCATALYTIC_OXIDIZER, "TiO2 Reactor",            200,130, 30, 0, D.LIGHT, M.DIRECTIONAL, 5.0, Color(.90,.82,.35), 0, 30.0),
		_td(T.PHOTOCATALYTIC_OXIDIZER, "Solar Furnace",            300,150, 50, 0, D.LIGHT, M.DIRECTIONAL, 7.0, Color(.94,.86,.39), 0, 40.0),
		_td(T.PHOTOCATALYTIC_OXIDIZER, "Oxidation Field",          280,120, 25, 0, D.LIGHT, M.DIRECTIONAL, 6.0, Color(.82,.74,.27), 0, 60.0, 4.0),
		_empty(T.PHOTOCATALYTIC_OXIDIZER, M.DIRECTIONAL),
	]
	for def in po:
		if def.tower_name != "":
			def.double_wide = true
	u[T.PHOTOCATALYTIC_OXIDIZER] = _tbl(po, 2)

	# T18: Enzyme Sprayer — TARGETED_CONE, Bio, 0 drain
	u[T.ENZYME_SPRAYER] = _tbl([
		_td(T.ENZYME_SPRAYER, "Enzyme Sprayer",     90, 90, 14,1.2, D.BIO, M.TARGETED_CONE, 0, Color(.47,.78,.39), 0, 0.5),
		_td(T.ENZYME_SPRAYER, "Protease Cannon",   130,110, 22,1.0, D.BIO, M.TARGETED_CONE, 0, Color(.51,.82,.43), 0, 0.6),
		_td(T.ENZYME_SPRAYER, "Lytic Enzyme Blast", 220,120, 40,0.8, D.BIO, M.TARGETED_CONE, 0, Color(.55,.86,.47), 0, 0.7),
		_td(T.ENZYME_SPRAYER, "Catalytic Cascade",  200,100, 18,1.5, D.BIO, M.TARGETED_CONE, 0, Color(.43,.74,.35), 0, 0.4),
		_empty(T.ENZYME_SPRAYER, M.TARGETED_CONE),
	], 2)

	# T19: Electroporation Array — CHAIN_LIGHTNING, Physical, 5.0 drain, double_wide
	var ea := [
		_td(T.ELECTROPORATION_ARRAY, "Electroporation Array", 160,100, 30,2.0, D.PHYSICAL, M.CHAIN_LIGHTNING, 5.0, Color(.55,.71,1), 0, 3.0, 0.7),
		_td(T.ELECTROPORATION_ARRAY, "High-Voltage Grid",     220,120, 45,1.8, D.PHYSICAL, M.CHAIN_LIGHTNING, 6.0, Color(.59,.75,1), 0, 4.0, 0.7),
		_td(T.ELECTROPORATION_ARRAY, "Tesla Coil Array",      350,140, 70,1.5, D.PHYSICAL, M.CHAIN_LIGHTNING, 8.0, Color(.63,.78,1), 0, 5.0, 0.75),
		_td(T.ELECTROPORATION_ARRAY, "Arc Storm Generator",   320,110, 50,2.5, D.PHYSICAL, M.CHAIN_LIGHTNING, 7.0, Color(.51,.67,1), 0, 6.0, 0.6),
		_empty(T.ELECTROPORATION_ARRAY, M.CHAIN_LIGHTNING),
	]
	for def in ea:
		if def.tower_name != "":
			def.double_wide = true
	u[T.ELECTROPORATION_ARRAY] = _tbl(ea, 2)

	# T20: Containment Drone — TETHER_BEAM, None, 0 drain
	u[T.CONTAINMENT_DRONE] = _tbl([
		_td(T.CONTAINMENT_DRONE, "Containment Drone",   100,130, 8, 0, N, M.TETHER_BEAM, 0, Color(.78,.55,.86), 0.15),
		_td(T.CONTAINMENT_DRONE, "Patrol Drone",        140,150, 14, 0, N, M.TETHER_BEAM, 0, Color(.82,.59,.90), 0.20),
		_td(T.CONTAINMENT_DRONE, "Barrier Drone Net",   240,170, 25, 0, N, M.TETHER_BEAM, 0, Color(.86,.63,.94), 0.30),
		_td(T.CONTAINMENT_DRONE, "Quarantine Grid",     220,160, 18, 0, N, M.TETHER_BEAM, 0, Color(.74,.51,.82), 0.25),
		_empty(T.CONTAINMENT_DRONE, M.TETHER_BEAM),
	], 2)
