extends Node
## Preloaded game data — towers, enemies, levels, research, chapters.
const _TDN := preload("res://scripts/data/tower_data_new.gd")

var tower_upgrades: Array[TowerUpgradeTable] = []
var enemy_defs: Array[EnemyDef] = []
var research_nodes: Array[ResearchNodeDef] = []
var ability_defs: Array[AbilityDef] = []
var chapters: Array[Dictionary] = []  # {name, first_level, last_level}
var chapter_themes: Array[Dictionary] = []

func _ready() -> void:
	_init_towers()
	_init_enemies()
	_init_bosses()
	_init_research()
	_init_abilities()
	_init_chapters()

func get_tower_def(type: int) -> TowerDef:
	return tower_upgrades[type].get_base()

func get_tower_tier_def(type: int, tier: int) -> TowerDef:
	return tower_upgrades[type].get_tier(tier)

func get_upgrade_cost(type: int, _from_tier: int, to_tier: int) -> int:
	return tower_upgrades[type].get_upgrade_cost(_from_tier, to_tier)

func get_num_paths(type: int) -> int:
	return tower_upgrades[type].num_paths

func get_enemy_def(type: int) -> EnemyDef:
	return enemy_defs[type]

func get_ability_def(type: int) -> AbilityDef:
	return ability_defs[type]

func get_level(level_num: int) -> LevelDef:
	return LevelDB.get_level(level_num)

func get_chapter_theme(chapter: int) -> Dictionary:
	return chapter_themes[clampi(chapter, 0, chapter_themes.size() - 1)]

func get_level_chapter(level_num: int) -> int:
	if level_num <= 0:
		return 0
	return (level_num - 1) / 10

# --- Tower Data ---
func _init_towers() -> void:
	tower_upgrades.resize(Enums.TowerType.COUNT)
	# Helper to build one tier
	var td := func(type: int, n: String, cost: int, rng: float, dmg: float,
			rate: float, cat: int, mech: int, batt: float, col: Color,
			slow: float = 0.0, sp1: float = 0.0, sp2: float = 0.0) -> TowerDef:
		var d := TowerDef.new()
		d.type = type; d.tower_name = n; d.gold_cost = cost; d.range_radius = rng
		d.damage = dmg; d.fire_rate = rate; d.dmg_cat = cat; d.mechanic = mech
		d.battery_drain = batt; d.color = col; d.slow_percent = slow
		d.special_param = sp1; d.special_param2 = sp2
		return d

	var tbl := func(tiers: Array, paths: int) -> TowerUpgradeTable:
		var t := TowerUpgradeTable.new()
		t.tiers.assign(tiers)
		t.num_paths = paths
		return t

	var T := Enums.TowerType
	var D := Enums.DamageCategory
	var M := Enums.TowerMechanic
	var N := Enums.DamageCategory.NONE
	var empty_td := func(type: int, mech: int) -> TowerDef:
		return td.call(type, "", 0, 0, 0, 0, N, mech, 0, Color.BLACK)

	# T1: Halogen Lamp
	tower_upgrades[T.HALOGEN_LAMP] = tbl.call([
		td.call(T.HALOGEN_LAMP, "Halogen Lamp",    100, 80,  8,  0, D.HEAT, M.PASSIVE_AOE, 2.0, Color(1,.78,.2)),
		td.call(T.HALOGEN_LAMP, "UV Lamp",          150,100, 15, 0, D.HEAT, M.PASSIVE_AOE, 3.0, Color(.78,.71,1)),
		td.call(T.HALOGEN_LAMP, "Focused UV Beam",  250,160, 45, 0, D.LIGHT,M.LOCK_ON_BEAM,5.0, Color(.71,.55,1), 0, 0.2),
		td.call(T.HALOGEN_LAMP, "Germicidal Array", 200,130, 20, 0, D.HEAT, M.PASSIVE_AOE, 4.0, Color(.86,.78,1), 0, 0, 0.3),
		empty_td.call(T.HALOGEN_LAMP, M.PASSIVE_AOE),
	], 2)

	# T2: Disinfectant Sprayer
	tower_upgrades[T.DISINFECTANT_SPRAYER] = tbl.call([
		td.call(T.DISINFECTANT_SPRAYER, "Disinfectant Spray", 80, 90, 12,1.0, D.CHEMICAL, M.TARGETED_CONE, 0, Color(.2,.78,.31), 0, 0.5),
		td.call(T.DISINFECTANT_SPRAYER, "Industrial Sprayer",120,110, 20,0.8, D.CHEMICAL, M.TARGETED_CONE, 0, Color(.16,.86,.35), 0, 0.6),
		td.call(T.DISINFECTANT_SPRAYER, "Pressure Washer",   200,170, 55,0.5, D.CHEMICAL, M.LOCK_ON_BEAM,  0, Color(.12,.94,.39), 0, 0.2),
		td.call(T.DISINFECTANT_SPRAYER, "Fumigation Cloud",  180,120, 15,3.0, D.CHEMICAL, M.ZONE_DROP,     0, Color(.31,.78,.24), 0, 40.0, 3.0),
		empty_td.call(T.DISINFECTANT_SPRAYER, M.TARGETED_CONE),
	], 2)

	# T3: Centrifuge
	tower_upgrades[T.CENTRIFUGE] = tbl.call([
		td.call(T.CENTRIFUGE, "Centrifuge",        120, 70, 0, 2.0, D.PHYSICAL, M.KNOCKBACK_AURA, 0, Color(.59,.59,.67), 0, 40.0),
		td.call(T.CENTRIFUGE, "Ultracentrifuge",   150, 90, 0, 1.5, D.PHYSICAL, M.KNOCKBACK_AURA, 0, Color(.67,.67,.78), 0, 70.0),
		td.call(T.CENTRIFUGE, "Density Separator", 200,100, 5, 1.0, D.PHYSICAL, M.KNOCKBACK_AURA, 0, Color(.71,.71,.86), 0, 60.0),
		td.call(T.CENTRIFUGE, "Cyclone Generator", 250, 85, 0, 6.0, D.PHYSICAL, M.KNOCKBACK_AURA, 0, Color(.63,.63,.94), 0,100.0, 2.0),
		empty_td.call(T.CENTRIFUGE, M.KNOCKBACK_AURA),
	], 2)

	# T4: Microscope Laser
	tower_upgrades[T.MICROSCOPE_LASER] = tbl.call([
		td.call(T.MICROSCOPE_LASER, "Microscope Laser", 150,132, 25, 0, D.LIGHT, M.LOCK_ON_BEAM, 3.0, Color(1,.2,.2), 0, 0.5),
		td.call(T.MICROSCOPE_LASER, "Electron Beam",    200,140, 40, 0, D.LIGHT, M.LOCK_ON_BEAM, 4.0, Color(1,.31,.31), 0, 0.3),
		td.call(T.MICROSCOPE_LASER, "Scanning Array",   300,130, 25, 0, D.LIGHT, M.LOCK_ON_BEAM, 6.0, Color(1,.39,.39), 0, 0.3, 3),
		td.call(T.MICROSCOPE_LASER, "Tunneling Probe",  350,150, 80, 0, D.LIGHT, M.LOCK_ON_BEAM, 8.0, Color(1,.16,.16), 0, 0.2),
		empty_td.call(T.MICROSCOPE_LASER, M.LOCK_ON_BEAM),
	], 2)

	# T5: Autoclave — double_wide (2x1 cells)
	var acl := [
		td.call(T.AUTOCLAVE, "Autoclave",            130, 70, 50,4.0, D.HEAT, M.BURST_AOE,  0, Color(.78,.78,.86)),
		td.call(T.AUTOCLAVE, "Industrial Autoclave", 180, 85, 80,3.0, D.HEAT, M.BURST_AOE,  0, Color(.82,.82,.92)),
		td.call(T.AUTOCLAVE, "Pressure Chamber",     250, 75, 30,3.0, D.HEAT, M.BURST_AOE,  0, Color(.86,.86,.94), 0, 80.0),
		td.call(T.AUTOCLAVE, "Steam Pipeline",       300,150, 20,  0, D.HEAT, M.PASSIVE_AOE, 0, Color(.90,.90,.98)),
		td.call(T.AUTOCLAVE, "Decontamination Blast",280,130,200,10.0,D.HEAT, M.BURST_AOE,  0, Color(.94,.94,1)),
	]
	for def in acl:
		if def.tower_name != "":
			def.double_wide = true
	tower_upgrades[T.AUTOCLAVE] = tbl.call(acl, 3)

	# T6: Pipette Dropper
	tower_upgrades[T.PIPETTE_DROPPER] = tbl.call([
		td.call(T.PIPETTE_DROPPER, "Pipette Dropper",    90, 90, 10,2.5, D.CHEMICAL, M.ZONE_DROP, 0, Color(.63,.31,.78), 0, 30.0, 3.0),
		td.call(T.PIPETTE_DROPPER, "Automated Titrator", 130,100, 18,2.0, D.CHEMICAL, M.ZONE_DROP, 0, Color(.67,.35,.82), 0, 40.0, 4.0),
		td.call(T.PIPETTE_DROPPER, "Corrosive Reagent",  200,100, 30,2.0, D.CHEMICAL, M.ZONE_DROP, 0, Color(.71,.24,.86), 0, 35.0, 5.0),
		td.call(T.PIPETTE_DROPPER, "Catalytic Agent",    220,110, 15,1.8, D.CHEMICAL, M.ZONE_DROP, 0, Color(.78,.39,.90), 0, 50.0, 4.0),
		empty_td.call(T.PIPETTE_DROPPER, M.ZONE_DROP),
	], 2)

	# T7: Magnetic Stirrer
	tower_upgrades[T.MAGNETIC_STIRRER] = tbl.call([
		td.call(T.MAGNETIC_STIRRER, "Magnetic Stirrer",     110, 80, 0, 0, D.PHYSICAL, M.SLOW_AURA, 0, Color(.31,.47,.86), 0.20),
		td.call(T.MAGNETIC_STIRRER, "EM Array",             160,100, 0, 0, D.PHYSICAL, M.SLOW_AURA, 0, Color(.35,.51,.92), 0.35),
		td.call(T.MAGNETIC_STIRRER, "EMP Pulse",            280,110, 0,8.0, D.PHYSICAL, M.SLOW_AURA, 6.0, Color(.39,.55,1), 0.35, 1.5),
		td.call(T.MAGNETIC_STIRRER, "Magnetic Containment", 250, 90, 0,5.0, D.PHYSICAL, M.SLOW_AURA, 0, Color(.27,.43,.94), 0.35, 3.0, 3),
		empty_td.call(T.MAGNETIC_STIRRER, M.SLOW_AURA),
	], 2)

	# T8: Bunsen Burner
	tower_upgrades[T.BUNSEN_BURNER] = tbl.call([
		td.call(T.BUNSEN_BURNER, "Bunsen Burner", 100,100, 20, 0, D.HEAT, M.DIRECTIONAL, 0, Color(1,.55,.12), 0, 20.0),
		td.call(T.BUNSEN_BURNER, "Plasma Torch",  150,130, 35, 0, D.HEAT, M.DIRECTIONAL, 0, Color(1,.63,.20), 0, 25.0),
		td.call(T.BUNSEN_BURNER, "Inferno Jet",   220,110, 25, 0, D.HEAT, M.DIRECTIONAL, 0, Color(1,.47,.08), 0, 60.0, 5.0),
		td.call(T.BUNSEN_BURNER, "Plasma Cutter",  280,160, 60, 0, D.HEAT, M.DIRECTIONAL, 0, Color(1,.31,.04), 0, 10.0),
		empty_td.call(T.BUNSEN_BURNER, M.DIRECTIONAL),
	], 2)

	# T9: Cryogenic Cooler
	tower_upgrades[T.CRYOGENIC_COOLER] = tbl.call([
		td.call(T.CRYOGENIC_COOLER, "Cryogenic Cooler",100, 75, 0, 0, D.COLD, M.SLOW_AURA, 2.0, Color(.39,.86,1), 0.25),
		td.call(T.CRYOGENIC_COOLER, "LN2 System",      140, 95, 0, 0, D.COLD, M.SLOW_AURA, 3.0, Color(.47,.90,1), 0.40),
		td.call(T.CRYOGENIC_COOLER, "Flash Freeze",     250,100, 0,8.0, D.COLD, M.SLOW_AURA, 5.0, Color(.55,.94,1), 0.40, 2.0),
		td.call(T.CRYOGENIC_COOLER, "Cryo Trail",       230,120, 0,5.0, D.COLD, M.SLOW_AURA, 4.0, Color(.31,.78,1), 0.50, 6.0, 0.4),
		empty_td.call(T.CRYOGENIC_COOLER, M.SLOW_AURA),
	], 2)

	# T10: Antibody Injector
	tower_upgrades[T.ANTIBODY_INJECTOR] = tbl.call([
		td.call(T.ANTIBODY_INJECTOR, "Antibody Injector",  120,130, 0,1.5, D.BIO, M.DART_SHOOTER, 0, Color(1,.47,.71), 0, 0.20, 4.0),
		td.call(T.ANTIBODY_INJECTOR, "Monoclonal Injector",160,150, 0,1.0, D.BIO, M.DART_SHOOTER, 0, Color(1,.55,.75), 0, 0.25, 6.0),
		td.call(T.ANTIBODY_INJECTOR, "Immune Cascade",     280,140, 0,1.2, D.BIO, M.DART_SHOOTER, 0, Color(1,.63,.78), 0, 0.40, 5.0),
		td.call(T.ANTIBODY_INJECTOR, "Vaccine Protocol",   250,160, 0,0.8, D.BIO, M.DART_SHOOTER, 0, Color(1,.39,.67), 0, 0.20, 8.0),
		empty_td.call(T.ANTIBODY_INJECTOR, M.DART_SHOOTER),
	], 2)

	# T11: pH Modulator
	tower_upgrades[T.PH_MODULATOR] = tbl.call([
		td.call(T.PH_MODULATOR, "pH Modulator",          100, 90, 12,2.5, D.CHEMICAL, M.ZONE_DROP, 0, Color(.71,1,.20), 0, 35.0, 4.0),
		td.call(T.PH_MODULATOR, "Advanced pH Controller",140,100, 20,2.0, D.CHEMICAL, M.ZONE_DROP, 0, Color(.75,1,.24), 0, 45.0, 5.0),
		td.call(T.PH_MODULATOR, "Acid Bath",             230,100, 35,2.0, D.CHEMICAL, M.ZONE_DROP, 0, Color(.78,1,.12), 0, 40.0, 6.0),
		td.call(T.PH_MODULATOR, "Alkaline Wash",         230,110, 20,2.0, D.BIO,      M.ZONE_DROP, 0, Color(.59,1,.31), 0, 50.0, 5.0),
		empty_td.call(T.PH_MODULATOR, M.ZONE_DROP),
	], 2)

	# T12: Solar Cell Array
	tower_upgrades[T.SOLAR_CELL_ARRAY] = tbl.call([
		td.call(T.SOLAR_CELL_ARRAY, "Solar Cell Array",     80, 0, 0, 0, N, M.BATTERY_GEN,-3.0, Color(1,.86,.31)),
		td.call(T.SOLAR_CELL_ARRAY, "Photovoltaic Station",120, 0, 0, 0, N, M.BATTERY_GEN,-5.0, Color(1,.90,.39)),
		td.call(T.SOLAR_CELL_ARRAY, "Capacitor Bank",      250,100, 0,20.0,N, M.BATTERY_GEN,-4.0, Color(1,.94,.47), 0, 5.0),
		td.call(T.SOLAR_CELL_ARRAY, "Wireless Charger",    200,120, 0, 0, N, M.BATTERY_GEN,-4.0, Color(1,.98,.55), 0, 0.4),
		empty_td.call(T.SOLAR_CELL_ARRAY, M.BATTERY_GEN),
	], 2)

	_TDN.init(tower_upgrades)

# --- Enemy Data ---
static func _ed(type: int, n: String, hp: float, spd: float, arm: float,
		life: int, gold: int, weak: int, resist: int, col: Color,
		t: int, ab: int = 0, spawn_t: int = 0, spawn_c: int = 0,
		regen: float = 0.0, param: float = 0.0) -> EnemyDef:
	var d := EnemyDef.new()
	d.type = type; d.enemy_name = n; d.hp = hp; d.speed = spd; d.armor = arm
	d.life_damage = life; d.gold_reward = gold; d.weakness = weak; d.resistance = resist
	d.color = col; d.tier = t; d.abilities = ab; d.spawn_type = spawn_t
	d.spawn_count = spawn_c; d.regen_rate = regen; d.ability_param = param
	return d

func _init_enemies() -> void:
	enemy_defs.resize(Enums.EnemyType.COUNT)
	_init_enemies_t1_t3()
	_init_enemies_t4_t5()
	_init_enemies_spawned()

func _init_enemies_t1_t3() -> void:
	var E := Enums.EnemyType
	var D := Enums.DamageCategory
	var A := Enums.EnemyAbility
	var NN := D.NONE
	# Tier 1
	enemy_defs[E.RHINOVIRUS]     = _ed(E.RHINOVIRUS,     "Rhinovirus",       60,  60, 0, 1, 5, D.CHEMICAL, NN, Color(.47,.78,.47), 1)
	enemy_defs[E.E_COLI]         = _ed(E.E_COLI,         "E. coli",          80,  45, 0, 1, 4, D.HEAT,     NN, Color(.55,.82,.39), 1)
	enemy_defs[E.DUST_MITE]      = _ed(E.DUST_MITE,      "Dust Mite",        30,  80, 0, 1, 3, NN,         NN, Color(.71,.71,.63), 1)
	enemy_defs[E.CANDIDA_YEAST]  = _ed(E.CANDIDA_YEAST,  "Candida Yeast",   120,  30, 0, 1, 6, D.CHEMICAL, D.COLD, Color(.86,.78,.55), 1, A.SPLIT_ON_DEATH, E.MINI_YEAST, 2)
	enemy_defs[E.POLLEN_SPORE]   = _ed(E.POLLEN_SPORE,   "Pollen Spore",     50,  65, 0, 1, 4, D.COLD,     NN, Color(.78,.78,.31), 1, A.RANGE_DEBUFF, E.POLLEN_SPORE, 0, 0, 60)
	enemy_defs[E.STAPHYLOCOCCUS] = _ed(E.STAPHYLOCOCCUS, "Staphylococcus",  100,  50, 2, 1, 5, D.CHEMICAL, NN, Color(.71,.63,.39), 1)
	# Tier 2
	enemy_defs[E.INFLUENZA]   = _ed(E.INFLUENZA,   "Influenza",    160,  50, 0, 2, 8, NN,         D.LIGHT,    Color(.39,.59,.86), 2, A.MUTATE_AT_HALF)
	enemy_defs[E.SALMONELLA]  = _ed(E.SALMONELLA,  "Salmonella",   140,  60, 0, 2, 7, D.HEAT,     NN,         Color(.47,.71,.78), 2, A.TOXIN_TRAIL, E.SALMONELLA, 0, 0, 40)
	enemy_defs[E.STREP_CHAIN] = _ed(E.STREP_CHAIN, "Strep Chain",   90,  40, 0, 2, 6, D.CHEMICAL, NN,         Color(.55,.55,.86), 2, A.CHAIN_LINK, E.STREP_CHAIN, 0, 0, 0.15)
	enemy_defs[E.ASPERGILLUS] = _ed(E.ASPERGILLUS, "Aspergillus",  180,  35, 0, 2, 9, D.HEAT,     D.CHEMICAL, Color(.39,.51,.39), 2, A.SPAWN_ON_DEATH, E.TINY_SPORE, 3)
	enemy_defs[E.ROTAVIRUS]   = _ed(E.ROTAVIRUS,   "Rotavirus",    150,  50, 0, 2, 7, D.CHEMICAL, NN,         Color(.47,.47,.78), 2, A.SPEED_BUFF, E.ROTAVIRUS, 0, 0, 80)
	enemy_defs[E.GIARDIA]     = _ed(E.GIARDIA,     "Giardia",      240,  30, 8, 2,10, D.CHEMICAL, NN,         Color(.39,.63,.71), 2)
	enemy_defs[E.RINGWORM]    = _ed(E.RINGWORM,    "Ringworm",     170,  50, 3, 1, 8, D.PHYSICAL, NN,         Color(.78,.63,.47), 2)
	enemy_defs[E.AMOEBA]      = _ed(E.AMOEBA,      "Amoeba",       140,  40, 0, 1, 7, D.BIO,      NN,         Color(.47,.71,.63), 2, A.REGENERATION, 0, 0, 3.0)
	# Tier 3
	enemy_defs[E.MRSA]         = _ed(E.MRSA,         "MRSA",         400, 45,12, 3,15, D.HEAT,     D.CHEMICAL, Color(.71,.39,.78), 3)
	enemy_defs[E.NOROVIRUS]    = _ed(E.NOROVIRUS,    "Norovirus",    200, 65, 0, 2,10, D.COLD,     NN,         Color(.67,.47,.86), 3)
	enemy_defs[E.TUBERCULOSIS] = _ed(E.TUBERCULOSIS, "Tuberculosis", 700, 20,20, 4,25, D.HEAT,     D.CHEMICAL, Color(.63,.51,.71), 3)
	enemy_defs[E.PLASMODIUM]   = _ed(E.PLASMODIUM,   "Plasmodium",   300, 50, 0, 3,15, D.CHEMICAL, NN,         Color(.78,.39,.39), 3, A.PERIODIC_SHIELD, E.PLASMODIUM, 0, 0, 4.0)
	enemy_defs[E.HOOKWORM]     = _ed(E.HOOKWORM,     "Hookworm",     360, 45, 5, 3,15, D.COLD,     NN,         Color(.71,.55,.63), 3, A.REGENERATION, E.HOOKWORM, 0, 5.0)
	enemy_defs[E.H_PYLORI]     = _ed(E.H_PYLORI,     "H. pylori",    320, 45, 5, 3,12, D.HEAT,     D.CHEMICAL, Color(.59,.63,.51), 3)
	enemy_defs[E.TAPEWORM]     = _ed(E.TAPEWORM,     "Tapeworm",     560, 35, 8, 3,15, D.PHYSICAL, D.CHEMICAL, Color(.82,.71,.55), 3, A.CHAIN_LINK, 0, 0, 0, 0.15)
	enemy_defs[E.TOXOPLASMA]   = _ed(E.TOXOPLASMA,   "Toxoplasma",   320, 55, 0, 3,12, D.BIO,      D.HEAT,     Color(.55,.78,.63), 3, A.PHASE_SHIFT, 0, 0, 0, 8.0)

func _init_enemies_t4_t5() -> void:
	var E := Enums.EnemyType
	var D := Enums.DamageCategory
	var A := Enums.EnemyAbility
	var NN := D.NONE
	# Tier 4
	enemy_defs[E.HIV]                    = _ed(E.HIV,                    "HIV",             500, 40, 0, 5,20, D.LIGHT,    D.BIO,      Color(.86,.31,.31), 4, A.DISABLE_TOWER, E.HIV, 0, 0, 50)
	enemy_defs[E.RABIES_VIRUS]           = _ed(E.RABIES_VIRUS,           "Rabies Virus",    400, 70, 0, 4,18, D.COLD,     D.HEAT,     Color(.94,.39,.39), 4, A.ENRAGE_AURA, E.RABIES_VIRUS, 0, 0, 100)
	enemy_defs[E.ANTHRAX_SPORE]          = _ed(E.ANTHRAX_SPORE,          "Anthrax Spore",   800, 25,15, 5,30, D.CHEMICAL, NN,         Color(.78,.31,.24), 4, A.TOXIC_DEATH, E.ANTHRAX_SPORE, 0, 0, 60)
	enemy_defs[E.C_DIFFICILE]            = _ed(E.C_DIFFICILE,            "C. difficile",    560, 40, 5, 4,22, D.HEAT,     D.CHEMICAL, Color(.71,.39,.31), 4, A.REGENERATION | A.CHEMICAL_HEALS, E.C_DIFFICILE, 0, 10.0)
	enemy_defs[E.PRION]                  = _ed(E.PRION,                  "Prion",           200, 50, 0, 8,40, NN,         NN,         Color(1,.24,.24), 4, A.UNKILLABLE, E.PRION, 0, 0, 3.0)
	enemy_defs[E.NECROTIZING_FASCIITIS]  = _ed(E.NECROTIZING_FASCIITIS,  "Nec. Fasciitis",  440, 65, 0, 5,25, D.LIGHT,    NN,         Color(.90,.27,.27), 4, A.POWER_SCALING)
	enemy_defs[E.BOTULINUM]  = _ed(E.BOTULINUM, "Botulinum", 700, 30,10, 4,25, D.PHYSICAL, D.COLD,     Color(.71,.47,.39), 4, A.TOXIC_DEATH | A.SPEED_BUFF, 0, 0, 0, 60)
	enemy_defs[E.CORDYCEPS]  = _ed(E.CORDYCEPS, "Cordyceps", 480, 50, 0, 4,20, D.BIO,      D.PHYSICAL, Color(.47,.63,.39), 4, A.INFECT_TOWER | A.SPAWN_ON_DEATH, E.CORDYCEPS_SPORELING, 3, 0, 40)
	# Tier 5
	enemy_defs[E.EBOLA_VIRUS]    = _ed(E.EBOLA_VIRUS,    "Ebola Virus",   1600, 40, 5, 8, 50, D.COLD,     NN,    Color(1,.71,.20), 5, A.HEMORRHAGE, E.RHINOVIRUS, 1, 0, 200)
	enemy_defs[E.BUBONIC_PLAGUE] = _ed(E.BUBONIC_PLAGUE,  "Bubonic Plague", 2400, 20,10,10, 80, D.HEAT,    D.COLD, Color(1,.78,.24), 5, A.INFECT_TOWER, E.BUBONIC_PLAGUE, 0, 0, 40)
	enemy_defs[E.SMALLPOX]       = _ed(E.SMALLPOX,       "Smallpox",       2000, 30, 5, 8, 60, D.LIGHT,   NN,    Color(1,.75,.27), 5, A.CREATE_NODES, E.POX_NODE, 1, 0, 200)
	enemy_defs[E.BIOFILM_COLONY] = _ed(E.BIOFILM_COLONY, "Biofilm Colony", 1200, 25, 0,10, 70, NN,        NN,    Color(1,.82,.31), 5, A.SHIELD_AURA, E.BIOFILM_COLONY, 0, 0, 100)
	enemy_defs[E.SUPERBUG]       = _ed(E.SUPERBUG,       "Superbug",       3000, 35,25,15,100, NN,        NN,    Color(1,.86,.39), 5, A.REQUIRE_DEBUFF, E.SUPERBUG, 0, 0, 8.0)
	enemy_defs[E.PANDEMIC_OMEGA] = _ed(E.PANDEMIC_OMEGA, "Pandemic Omega", 6000, 30,15,20,200, NN,        NN,    Color(1,.20,.20), 5, A.PHASE_SHIFT, E.RHINOVIRUS, 2, 15.0)
	enemy_defs[E.NAEGLERIA]      = _ed(E.NAEGLERIA,      "Naegleria",      1800, 45, 5, 8, 50, D.PHYSICAL, D.BIO, Color(.86,.39,.47), 5, A.DISABLE_TOWER | A.REGENERATION, 0, 0, 15.0, 50)
	enemy_defs[E.PRION_SPRINTER] = _ed(E.PRION_SPRINTER, "Prion Sprinter",  120, 95, 0, 2, 10, D.PHYSICAL, NN,   Color(1,.39,.39), 5)
	enemy_defs[E.PRION_SPRINTER].weakness2 = Enums.DamageCategory.LIGHT

func _init_enemies_spawned() -> void:
	var E := Enums.EnemyType
	var D := Enums.DamageCategory
	var NN := D.NONE
	enemy_defs[E.MINI_YEAST] = _ed(E.MINI_YEAST, "Mini Yeast",  40, 35, 0, 1, 2, D.CHEMICAL, NN, Color(.86,.78,.55), 1)
	enemy_defs[E.TINY_SPORE] = _ed(E.TINY_SPORE, "Tiny Spore",  20, 70, 0, 1, 1, D.HEAT,     NN, Color(.39,.51,.39), 1)
	enemy_defs[E.POX_NODE]   = _ed(E.POX_NODE,   "Pox Node",   200,  0, 0, 0,10, D.LIGHT,    NN, Color(.78,.39,.39), 3, 0, E.DUST_MITE, 1, 0, 5.0)
	enemy_defs[E.CORDYCEPS_SPORELING] = _ed(E.CORDYCEPS_SPORELING, "Cordyceps Sporeling", 40, 70, 0, 1, 1, D.BIO, NN, Color(.55,.71,.47), 1)
	# Dual weakness updates for existing enemies
	enemy_defs[E.STAPHYLOCOCCUS].weakness2 = Enums.DamageCategory.PHYSICAL
	enemy_defs[E.CANDIDA_YEAST].weakness2 = Enums.DamageCategory.BIO

func _make_boss(type: int, n: String, hp: float, spd: float, arm: float,
		life: int, gold: int, weak: int, resist: int, col: Color,
		ab: int, spawn_t: int = 0, spawn_c: int = 0,
		regen: float = 0.0, param: float = 0.0, ch: int = 0) -> EnemyDef:
	var d := _ed(type, n, hp, spd, arm, life, gold, weak, resist, col, 6, ab, spawn_t, spawn_c, regen, param)
	d.is_boss = true; d.boss_chapter = ch; d.visual_size = 48.0
	return d

# --- Boss Data ---
func _init_bosses() -> void:
	var E := Enums.EnemyType
	var A := Enums.EnemyAbility
	var NN := Enums.DamageCategory.NONE
	var mb := _make_boss

	enemy_defs[E.BOSS_MEGA_RHINOVIRUS] = mb.call(E.BOSS_MEGA_RHINOVIRUS, "MEGA-RHINOVIRUS", 1000, 30, 0, 5, 50, NN, NN, Color(.55,.94,.55), A.SPAWN_ON_DEATH, E.RHINOVIRUS, 6, 0, 0, 1)
	enemy_defs[E.BOSS_ULTRA_SALMONELLA] = mb.call(E.BOSS_ULTRA_SALMONELLA, "ULTRA-SALMONELLA REX", 3000, 35, 0, 10, 100, NN, NN, Color(.55,.82,.90), A.TOXIN_TRAIL | A.REGENERATION | A.ENRAGE_AURA, 0, 0, 5.0, 100, 2)
	enemy_defs[E.BOSS_OMEGA_TUBERCULOSIS] = mb.call(E.BOSS_OMEGA_TUBERCULOSIS, "OMEGA TUBERCULOSIS", 6000, 15, 30, 15, 200, NN, NN, Color(.71,.59,.82), A.PERIODIC_SHIELD | A.CHEMICAL_HEALS, 0, 0, 0, 4.0, 3)
	enemy_defs[E.BOSS_PRION_PRIME] = mb.call(E.BOSS_PRION_PRIME, "PRION PRIME", 4000, 40, 0, 20, 300, NN, NN, Color(1,.31,.31), A.UNKILLABLE | A.PHASE_SHIFT | A.POWER_SCALING, 0, 0, 0, 8.0, 4)
	enemy_defs[E.BOSS_SUPERBUG_SUPREME] = mb.call(E.BOSS_SUPERBUG_SUPREME, "THE SUPERBUG SUPREME", 10000, 30, 25, 25, 400, NN, NN, Color(1,.94,.47), A.REQUIRE_DEBUFF | A.SHIELD_AURA | A.REGENERATION, 0, 0, 10.0, 100, 5)
	enemy_defs[E.BOSS_PANDEMIC_OMEGA] = mb.call(E.BOSS_PANDEMIC_OMEGA, "PANDEMIC OMEGA PRIME", 16000, 25, 15, 30, 500, NN, NN, Color(1,.27,.27), A.PHASE_SHIFT | A.CREATE_NODES | A.SPAWN_ON_DEATH, E.RHINOVIRUS, 4, 0, 200, 6)
	enemy_defs[E.BOSS_CORDYCEPS_COLOSSUS] = mb.call(E.BOSS_CORDYCEPS_COLOSSUS, "CORDYCEPS COLOSSUS", 12000, 35, 0, 30, 500, NN, NN, Color(.55,.78,.47), A.INFECT_TOWER | A.SPAWN_ON_DEATH | A.ENRAGE_AURA, E.CORDYCEPS_SPORELING, 6, 0, 100, 7)
	enemy_defs[E.BOSS_NAEGLERIA_DEVOURER] = mb.call(E.BOSS_NAEGLERIA_DEVOURER, "NAEGLERIA THE DEVOURER", 20000, 40, 5, 40, 600, NN, NN, Color(.94,.47,.55), A.DISABLE_TOWER | A.HEMORRHAGE | A.REGENERATION, 0, 0, 20.0, 200, 8)
	enemy_defs[E.BOSS_BIOFILM_LEVIATHAN] = mb.call(E.BOSS_BIOFILM_LEVIATHAN, "BIOFILM LEVIATHAN", 24000, 20, 0, 50, 800, NN, NN, Color(1,.90,.39), A.SHIELD_AURA | A.CREATE_NODES | A.SPEED_BUFF, E.POX_NODE, 2, 0, 150, 9)
	enemy_defs[E.BOSS_PATIENT_ZERO] = mb.call(E.BOSS_PATIENT_ZERO, "PATIENT ZERO", 40000, 30, 15, 99, 1000, NN, NN, Color(1,.16,.16), A.PHASE_SHIFT | A.CREATE_NODES | A.SPAWN_ON_DEATH | A.REGENERATION | A.SHIELD_AURA | A.DISABLE_TOWER, E.RHINOVIRUS, 6, 25.0, 200, 10)

func _init_research() -> void:
	research_nodes = []
	_init_research_base()
	_init_research_new_towers()
	_init_research_globals()
	var ability_base: int = research_nodes.size()
	ResearchDataAbilities.append_all(research_nodes, ability_base)

static func _rn(n: String, desc: String, cat: int, cost: int,
		tower: int = Enums.TowerType.COUNT, path: int = 0, prereq: int = -1) -> ResearchNodeDef:
	var r := ResearchNodeDef.new()
	r.node_name = n; r.description = desc; r.category = cat; r.cost_rp = cost
	r.tower = tower; r.path_index = path; r.prerequisite = prereq
	return r

func _init_research_base() -> void:
	var R := Enums.ResearchCategory
	var T := Enums.TowerType
	research_nodes.append_array([
		# Tower unlocks (5-8: 3RP, 9-12: 5RP) — indices 0-7
		_rn("Pollen Spore Filter", "Unlock Autoclave",        R.TOWER_UNLOCK, 3, T.AUTOCLAVE),
		_rn("Pipette Training",    "Unlock Pipette Dropper",  R.TOWER_UNLOCK, 3, T.PIPETTE_DROPPER),
		_rn("Magnetic Theory",     "Unlock Magnetic Stirrer", R.TOWER_UNLOCK, 3, T.MAGNETIC_STIRRER),
		_rn("Combustion Lab",      "Unlock Bunsen Burner",    R.TOWER_UNLOCK, 3, T.BUNSEN_BURNER),
		_rn("Cryogenics Lab",      "Unlock Cryogenic Cooler", R.TOWER_UNLOCK, 5, T.CRYOGENIC_COOLER),
		_rn("Immunology Dept",     "Unlock Antibody Injector",R.TOWER_UNLOCK, 5, T.ANTIBODY_INJECTOR),
		_rn("Chemistry Wing",      "Unlock pH Modulator",     R.TOWER_UNLOCK, 5, T.PH_MODULATOR),
		_rn("Solar Research",      "Unlock Solar Cell Array", R.TOWER_UNLOCK, 5, T.SOLAR_CELL_ARRAY),
		# Tier 2 upgrades (3RP each) — indices 8-19
		_rn("UV Technology",    "UV Lamp upgrade",       R.TOWER_TIER2, 3, T.HALOGEN_LAMP),
		_rn("Industrial Spray", "Industrial Sprayer",    R.TOWER_TIER2, 3, T.DISINFECTANT_SPRAYER),
		_rn("Ultra Spin",       "Ultracentrifuge",       R.TOWER_TIER2, 3, T.CENTRIFUGE),
		_rn("Electron Optics",  "Electron Beam",         R.TOWER_TIER2, 3, T.MICROSCOPE_LASER),
		_rn("Pressure Systems", "Industrial Autoclave",  R.TOWER_TIER2, 3, T.AUTOCLAVE, 0, 0),
		_rn("Auto Titration",   "Automated Titrator",    R.TOWER_TIER2, 3, T.PIPETTE_DROPPER, 0, 1),
		_rn("EM Field Theory",  "EM Array",              R.TOWER_TIER2, 3, T.MAGNETIC_STIRRER, 0, 2),
		_rn("Plasma Physics",   "Plasma Torch",          R.TOWER_TIER2, 3, T.BUNSEN_BURNER, 0, 3),
		_rn("Liquid Nitrogen",  "LN2 System",            R.TOWER_TIER2, 3, T.CRYOGENIC_COOLER, 0, 4),
		_rn("Monoclonal Abs",   "Monoclonal Injector",   R.TOWER_TIER2, 3, T.ANTIBODY_INJECTOR, 0, 5),
		_rn("pH Precision",     "Advanced pH Controller",R.TOWER_TIER2, 3, T.PH_MODULATOR, 0, 6),
		_rn("Photovoltaics",    "Photovoltaic Station",  R.TOWER_TIER2, 3, T.SOLAR_CELL_ARRAY, 0, 7),
		# Path specializations (5RP each) — indices 20-44
		_rn("Focused UV",     "Focused UV Beam (Path A)",  R.TOWER_PATH, 5, T.HALOGEN_LAMP, 0, 8),
		_rn("Germicidal",     "Germicidal Array (Path B)", R.TOWER_PATH, 5, T.HALOGEN_LAMP, 1, 8),
		_rn("Pressure Wash",  "Pressure Washer (Path A)",  R.TOWER_PATH, 5, T.DISINFECTANT_SPRAYER, 0, 9),
		_rn("Fumigation",     "Fumigation Cloud (Path B)", R.TOWER_PATH, 5, T.DISINFECTANT_SPRAYER, 1, 9),
		_rn("Density Sep",    "Density Separator (A)",     R.TOWER_PATH, 5, T.CENTRIFUGE, 0, 10),
		_rn("Cyclone Gen",    "Cyclone Generator (B)",     R.TOWER_PATH, 5, T.CENTRIFUGE, 1, 10),
		_rn("Scanning",       "Scanning Array (Path A)",   R.TOWER_PATH, 5, T.MICROSCOPE_LASER, 0, 11),
		_rn("Tunneling",      "Tunneling Probe (Path B)",  R.TOWER_PATH, 5, T.MICROSCOPE_LASER, 1, 11),
		_rn("Pressure Ch",    "Pressure Chamber (A)",      R.TOWER_PATH, 5, T.AUTOCLAVE, 0, 12),
		_rn("Steam Pipe",     "Steam Pipeline (B)",        R.TOWER_PATH, 5, T.AUTOCLAVE, 1, 12),
		_rn("Decon Blast",    "Decon Blast (Path C)",      R.TOWER_PATH, 5, T.AUTOCLAVE, 2, 12),
		_rn("Corrosive",      "Corrosive Reagent (A)",     R.TOWER_PATH, 5, T.PIPETTE_DROPPER, 0, 13),
		_rn("Catalytic",      "Catalytic Agent (B)",       R.TOWER_PATH, 5, T.PIPETTE_DROPPER, 1, 13),
		_rn("EMP Pulse",      "EMP Pulse (Path A)",        R.TOWER_PATH, 5, T.MAGNETIC_STIRRER, 0, 14),
		_rn("Containment",    "Magnetic Containment (B)",  R.TOWER_PATH, 5, T.MAGNETIC_STIRRER, 1, 14),
		_rn("Inferno Jet",    "Inferno Jet (Path A)",      R.TOWER_PATH, 5, T.BUNSEN_BURNER, 0, 15),
		_rn("Plasma Cut",     "Plasma Cutter (Path B)",    R.TOWER_PATH, 5, T.BUNSEN_BURNER, 1, 15),
		_rn("Flash Freeze",   "Flash Freeze (Path A)",     R.TOWER_PATH, 5, T.CRYOGENIC_COOLER, 0, 16),
		_rn("Cryo Trail",     "Cryo Trail (Path B)",       R.TOWER_PATH, 5, T.CRYOGENIC_COOLER, 1, 16),
		_rn("Immune Cascade", "Immune Cascade (A)",        R.TOWER_PATH, 5, T.ANTIBODY_INJECTOR, 0, 17),
		_rn("Vaccine",        "Vaccine Protocol (B)",      R.TOWER_PATH, 5, T.ANTIBODY_INJECTOR, 1, 17),
		_rn("Acid Bath",      "Acid Bath (Path A)",        R.TOWER_PATH, 5, T.PH_MODULATOR, 0, 18),
		_rn("Alkaline Wash",  "Alkaline Wash (Path B)",    R.TOWER_PATH, 5, T.PH_MODULATOR, 1, 18),
		_rn("Capacitor",      "Capacitor Bank (A)",        R.TOWER_PATH, 5, T.SOLAR_CELL_ARRAY, 0, 19),
		_rn("Wireless",       "Wireless Charger (B)",      R.TOWER_PATH, 5, T.SOLAR_CELL_ARRAY, 1, 19),
	])

func _init_research_new_towers() -> void:
	var R := Enums.ResearchCategory
	var T := Enums.TowerType
	research_nodes.append_array([
		# Tower unlocks 13-20 (6 RP each, reduced from 8) — indices 45-52
		_rn("UV-C Research",       "Unlock UV-C Sterilizer",        R.TOWER_UNLOCK, 6, T.UV_C_STERILIZER),
		_rn("Phage Lab",           "Unlock Phage Deployer",         R.TOWER_UNLOCK, 6, T.PHAGE_DEPLOYER),
		_rn("Acoustics Lab",       "Unlock Sonic Disruptor",        R.TOWER_UNLOCK, 6, T.SONIC_DISRUPTOR),
		_rn("Cryo Engineering",    "Unlock Cryo Jet",               R.TOWER_UNLOCK, 6, T.CRYO_JET),
		_rn("Photocatalysis",      "Unlock Photocatalytic Oxidizer",R.TOWER_UNLOCK, 6, T.PHOTOCATALYTIC_OXIDIZER),
		_rn("Enzyme Science",      "Unlock Enzyme Sprayer",         R.TOWER_UNLOCK, 6, T.ENZYME_SPRAYER),
		_rn("Electro-Bio Lab",     "Unlock Electroporation Array",  R.TOWER_UNLOCK, 6, T.ELECTROPORATION_ARRAY),
		_rn("Drone Engineering",   "Unlock Containment Drone",      R.TOWER_UNLOCK, 6, T.CONTAINMENT_DRONE),
		# Tier 2 upgrades for towers 13-20 (3RP each) — indices 53-60
		_rn("UV-C Enhancement",    "UV-C Array",            R.TOWER_TIER2, 3, T.UV_C_STERILIZER,        0, 45),
		_rn("Phage Production",    "Phage Factory",         R.TOWER_TIER2, 3, T.PHAGE_DEPLOYER,         0, 46),
		_rn("Sonic Amplification", "Sonic Cannon",          R.TOWER_TIER2, 3, T.SONIC_DISRUPTOR,        0, 47),
		_rn("Cryo Focusing",       "Cryo Lance",            R.TOWER_TIER2, 3, T.CRYO_JET,               0, 48),
		_rn("TiO2 Catalyst",       "TiO2 Reactor",          R.TOWER_TIER2, 3, T.PHOTOCATALYTIC_OXIDIZER,0, 49),
		_rn("Protease Research",   "Protease Cannon",       R.TOWER_TIER2, 3, T.ENZYME_SPRAYER,         0, 50),
		_rn("High Voltage",        "High-Voltage Grid",     R.TOWER_TIER2, 3, T.ELECTROPORATION_ARRAY,  0, 51),
		_rn("Drone AI",            "Patrol Drone",           R.TOWER_TIER2, 3, T.CONTAINMENT_DRONE,      0, 52),
		# Path specializations for towers 13-20 (8 RP each, reduced from 12) — indices 61-76
		_rn("Deep UV",        "Deep UV Purifier (A)",   R.TOWER_PATH, 8, T.UV_C_STERILIZER,        0, 53),
		_rn("Pulsed UV",      "Pulsed UV Chamber (B)",  R.TOWER_PATH, 8, T.UV_C_STERILIZER,        1, 53),
		_rn("Lytic Swarm",    "Lytic Swarm (A)",        R.TOWER_PATH, 8, T.PHAGE_DEPLOYER,         0, 54),
		_rn("Lysogenic",      "Lysogenic Colony (B)",   R.TOWER_PATH, 8, T.PHAGE_DEPLOYER,         1, 54),
		_rn("Resonance",      "Resonance Array (A)",    R.TOWER_PATH, 8, T.SONIC_DISRUPTOR,        0, 55),
		_rn("Shockwave",      "Shockwave Emitter (B)",  R.TOWER_PATH, 8, T.SONIC_DISRUPTOR,        1, 55),
		_rn("Absolute Zero",  "Absolute Zero Beam (A)", R.TOWER_PATH, 8, T.CRYO_JET,               0, 56),
		_rn("Cryo Cascade",   "Cryo Cascade (B)",       R.TOWER_PATH, 8, T.CRYO_JET,               1, 56),
		_rn("Solar Furnace",  "Solar Furnace (A)",      R.TOWER_PATH, 8, T.PHOTOCATALYTIC_OXIDIZER,0, 57),
		_rn("Oxidation",      "Oxidation Field (B)",    R.TOWER_PATH, 8, T.PHOTOCATALYTIC_OXIDIZER,1, 57),
		_rn("Lytic Enzyme",   "Lytic Enzyme Blast (A)", R.TOWER_PATH, 8, T.ENZYME_SPRAYER,         0, 58),
		_rn("Catalytic Casc", "Catalytic Cascade (B)",  R.TOWER_PATH, 8, T.ENZYME_SPRAYER,         1, 58),
		_rn("Tesla Coil",     "Tesla Coil Array (A)",   R.TOWER_PATH, 8, T.ELECTROPORATION_ARRAY,  0, 59),
		_rn("Arc Storm",      "Arc Storm Generator (B)",R.TOWER_PATH, 8, T.ELECTROPORATION_ARRAY,  1, 59),
		_rn("Barrier Net",    "Barrier Drone Net (A)",  R.TOWER_PATH, 8, T.CONTAINMENT_DRONE,      0, 60),
		_rn("Quarantine Grid","Quarantine Grid (B)",    R.TOWER_PATH, 8, T.CONTAINMENT_DRONE,      1, 60),
	])

func _init_research_globals() -> void:
	var R := Enums.ResearchCategory
	var TC: int = Enums.TowerType.COUNT
	research_nodes.append_array([
		_rn("Battery +100 (1)", "+100 battery capacity", R.GLOBAL_BATTERY, 2, TC),
		_rn("Battery +100 (2)", "+100 battery capacity", R.GLOBAL_BATTERY, 2, TC, 0, 77),
		_rn("Battery +100 (3)", "+100 battery capacity", R.GLOBAL_BATTERY, 2, TC, 0, 78),
		_rn("Battery +100 (4)", "+100 battery capacity", R.GLOBAL_BATTERY, 2, TC, 0, 79),
		_rn("Battery +100 (5)", "+100 battery capacity", R.GLOBAL_BATTERY, 2, TC, 0, 80),
		_rn("Gold +50 (1)", "+50 starting gold",  R.GLOBAL_GOLD, 2, TC),
		_rn("Gold +50 (2)", "+50 starting gold",  R.GLOBAL_GOLD, 2, TC, 0, 82),
		_rn("Gold +50 (3)", "+50 starting gold",  R.GLOBAL_GOLD, 2, TC, 0, 83),
		_rn("Gold +50 (4)", "+50 starting gold",  R.GLOBAL_GOLD, 2, TC, 0, 84),
		_rn("Gold +50 (5)", "+50 starting gold",  R.GLOBAL_GOLD, 2, TC, 0, 85),
		_rn("Range +5% (1)", "+5% tower range",   R.GLOBAL_RANGE, 3, TC),
		_rn("Range +5% (2)", "+5% tower range",   R.GLOBAL_RANGE, 3, TC, 0, 87),
		_rn("Range +5% (3)", "+5% tower range",   R.GLOBAL_RANGE, 3, TC, 0, 88),
		_rn("Reward +10% (1)", "+10% gold rewards",R.GLOBAL_REWARD, 3, TC),
		_rn("Reward +10% (2)", "+10% gold rewards",R.GLOBAL_REWARD, 3, TC, 0, 90),
		_rn("Reward +10% (3)", "+10% gold rewards",R.GLOBAL_REWARD, 3, TC, 0, 91),
	])

# --- Chapters ---
func _init_chapters() -> void:
	chapters = [
		{"name": "Orientation",        "first_level": 1,  "last_level": 10},
		{"name": "Escalation",         "first_level": 11, "last_level": 20},
		{"name": "Arms Race",          "first_level": 21, "last_level": 30},
		{"name": "Critical Mass",      "first_level": 31, "last_level": 40},
		{"name": "Containment Breach", "first_level": 41, "last_level": 50},
		{"name": "Pandemic Protocol",  "first_level": 51, "last_level": 60},
		{"name": "Fungal Frontier",    "first_level": 61, "last_level": 70},
		{"name": "Neural Siege",       "first_level": 71, "last_level": 80},
		{"name": "Biofilm Depths",     "first_level": 81, "last_level": 90},
		{"name": "Patient Zero",       "first_level": 91, "last_level": 100},
	]
	_init_chapter_themes()

func _init_chapter_themes() -> void:
	var ct := func(n: String, f: Color, fa: Color, p: Color, b: Color, g: Color, pd: Color) -> Dictionary:
		return {"name": n, "floor": f, "floor_alt": fa, "path": p, "blocked": b, "grid_line": g, "path_dash": pd}
	chapter_themes = [
		ct.call("Clean Lab",        Color8(38,42,52), Color8(42,46,56), Color8(55,65,80), Color8(28,30,38), Color8(48,52,62), Color8(80,100,130,180)),
		ct.call("Culture Lab",      Color8(42,36,30), Color8(46,40,34), Color8(65,55,45), Color8(32,26,22), Color8(52,46,38), Color8(100,85,60,180)),
		ct.call("Biohazard Wing",   Color8(38,40,30), Color8(42,44,34), Color8(60,62,45), Color8(30,30,22), Color8(48,50,38), Color8(90,90,50,180)),
		ct.call("Containment Zone", Color8(35,30,42), Color8(38,34,46), Color8(55,48,68), Color8(26,22,32), Color8(44,40,52), Color8(90,70,110,180)),
		ct.call("Outbreak Ward",    Color8(42,32,30), Color8(46,36,34), Color8(65,50,48), Color8(32,24,22), Color8(52,42,40), Color8(110,70,65,180)),
		ct.call("Core Facility",    Color8(25,32,48), Color8(28,36,52), Color8(40,55,80), Color8(20,24,38), Color8(35,42,58), Color8(60,100,150,180)),
		ct.call("Fungal Cavern",    Color8(30,38,28), Color8(34,42,32), Color8(48,58,42), Color8(22,28,20), Color8(40,48,36), Color8(70,100,55,180)),
		ct.call("Neural Lab",       Color8(40,30,38), Color8(44,34,42), Color8(60,48,58), Color8(30,22,28), Color8(50,40,48), Color8(100,70,90,180)),
		ct.call("Biofilm Depths",   Color8(32,38,42), Color8(36,42,46), Color8(50,60,65), Color8(24,28,32), Color8(42,48,52), Color8(75,95,110,180)),
		ct.call("Ground Zero",      Color8(38,25,25), Color8(42,28,28), Color8(58,38,38), Color8(28,18,18), Color8(48,32,32), Color8(100,55,55,180)),
	]

func _init_abilities() -> void:
	ability_defs.resize(Enums.AbilityType.COUNT)
	var ad := func(type: int, n: String, desc: String, cat: int, dmg: float,
			radius: float, dur: float, cd: float, slow: float,
			etype: String, utype: String, chapter: int, rp: int) -> AbilityDef:
		var a := AbilityDef.new()
		a.type = type; a.ability_name = n; a.description = desc
		a.dmg_category = cat; a.base_damage = dmg; a.base_radius = radius
		a.base_duration = dur; a.base_cooldown = cd; a.slow_percent = slow
		a.effect_type = etype; a.unlock_type = utype
		a.unlock_chapter = chapter; a.unlock_cost_rp = rp
		return a

	var A := Enums.AbilityType
	var D := Enums.DamageCategory

	ability_defs[A.ISO_ALCOHOL_WASH] = ad.call(A.ISO_ALCOHOL_WASH,
		"Iso Alcohol Wash", "Chemical AoE zone with slow",
		D.CHEMICAL, 1.5, 60.0, 10.0, 30.0, 0.10, "zone", "story", 1, 0)

	ability_defs[A.EMERGENCY_FREEZE] = ad.call(A.EMERGENCY_FREEZE,
		"Emergency Freeze", "Freeze all enemies in area",
		D.COLD, 0.0, 80.0, 3.0, 45.0, 0.0, "burst", "story", 1, 0)

	ability_defs[A.UV_FLASH] = ad.call(A.UV_FLASH,
		"UV Flash", "Light burst damage + sterilize",
		D.LIGHT, 40.0, 100.0, 0.0, 60.0, 0.0, "burst", "story", 3, 0)

	ability_defs[A.QUARANTINE_BARRIER] = ad.call(A.QUARANTINE_BARRIER,
		"Quarantine Barrier", "Temporary path blocker",
		D.NONE, 0.0, 0.0, 4.0, 90.0, 0.0, "path_block", "research", 5, 5)

	ability_defs[A.ADRENALINE_SURGE] = ad.call(A.ADRENALINE_SURGE,
		"Adrenaline Surge", "All towers +30% fire rate",
		D.NONE, 0.0, 0.0, 8.0, 120.0, 0.0, "global_buff", "research", 7, 5)

	ability_defs[A.EMERGENCY_POWER] = ad.call(A.EMERGENCY_POWER,
		"Emergency Power", "Refill battery + towers +10% dmg",
		D.NONE, 0.0, 0.0, 0.0, 90.0, 0.0, "utility", "research", 9, 5)
