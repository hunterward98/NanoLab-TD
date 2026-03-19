class_name SaveData
extends Resource

const SAVE_VERSION := 4
const MAX_LEVELS := 60
const MAX_TOWERS := 20
const MAX_ABILITIES := 6
const MAX_ENEMIES := 52  # Enums.EnemyType.COUNT
const MAX_BOSSES := 10
const MAX_ACHIEVEMENTS := 44

# --- Progress ---
@export var version: int = SAVE_VERSION
@export var rp_available: int = 0
@export var rp_total_earned: int = 0
@export var level_stars: Array[int] = []  # length MAX_LEVELS, 0=locked, 1-3=stars
@export var highest_level_unlocked: int = 1
@export var tutorial_step: int = 0

# --- Research ---
@export var tower_unlocked: Array[bool] = []  # length MAX_TOWERS
@export var tower_tier2: Array[bool] = []
@export var tower_path: Array = []  # Array of Array[bool] (3 per tower)
@export var battery_upgrades: int = 0
@export var gold_upgrades: int = 0
@export var range_upgrades: int = 0
@export var reward_upgrades: int = 0

# --- Abilities ---
@export var ability_loadout: Array[int] = []  # equipped ability types (max 3)
@export var ability_unlocked: Array[bool] = []  # which abilities are unlocked
@export var ability_upgrades: Array[int] = []  # upgrade levels per ability

# --- Bestiary ---
@export var enemies_seen: Array[bool] = []  # length MAX_ENEMIES
@export var bosses_defeated: Array[bool] = []  # length MAX_BOSSES
@export var boss_best_time: Array[float] = []  # best completion time per boss
@export var enemy_defeat_count: Array[int] = []  # kill count per enemy type

# --- Achievements ---
@export var achievements_unlocked: Array[bool] = []  # length MAX_ACHIEVEMENTS
@export var achievement_progress: Array[int] = []  # for incremental tracking

# --- Store / Analytics ---
@export var is_premium: bool = false
@export var analytics_consent: bool = false  # user must explicitly opt in
@export var total_gold_earned: int = 0  # for achievement tracking
@export var total_enemies_killed: int = 0  # for achievement tracking

static func create_default() -> SaveData:
	var sd := SaveData.new()
	_init_progress(sd)
	_init_research(sd)
	_init_abilities(sd)
	_init_bestiary(sd)
	_init_achievements(sd)
	return sd

static func _init_progress(sd: SaveData) -> void:
	sd.level_stars.resize(MAX_LEVELS)
	sd.level_stars.fill(0)

static func _init_research(sd: SaveData) -> void:
	sd.tower_unlocked.resize(MAX_TOWERS)
	sd.tower_unlocked.fill(false)
	sd.tower_tier2.resize(MAX_TOWERS)
	sd.tower_tier2.fill(false)
	sd.tower_path.resize(MAX_TOWERS)
	for i in MAX_TOWERS:
		sd.tower_path[i] = [false, false, false]
	# Towers 1-4 unlocked from start
	sd.tower_unlocked[Enums.TowerType.HALOGEN_LAMP] = true
	sd.tower_unlocked[Enums.TowerType.DISINFECTANT_SPRAYER] = true
	sd.tower_unlocked[Enums.TowerType.CENTRIFUGE] = true
	sd.tower_unlocked[Enums.TowerType.MICROSCOPE_LASER] = true

static func _init_abilities(sd: SaveData) -> void:
	sd.ability_unlocked.resize(MAX_ABILITIES)
	sd.ability_unlocked.fill(false)
	sd.ability_upgrades.resize(MAX_ABILITIES)
	sd.ability_upgrades.fill(0)
	sd.ability_loadout = []

static func _init_bestiary(sd: SaveData) -> void:
	sd.enemies_seen.resize(MAX_ENEMIES)
	sd.enemies_seen.fill(false)
	sd.bosses_defeated.resize(MAX_BOSSES)
	sd.bosses_defeated.fill(false)
	sd.boss_best_time.resize(MAX_BOSSES)
	sd.boss_best_time.fill(0.0)
	sd.enemy_defeat_count.resize(MAX_ENEMIES)
	sd.enemy_defeat_count.fill(0)

static func _init_achievements(sd: SaveData) -> void:
	sd.achievements_unlocked.resize(MAX_ACHIEVEMENTS)
	sd.achievements_unlocked.fill(false)
	sd.achievement_progress.resize(MAX_ACHIEVEMENTS)
	sd.achievement_progress.fill(0)

func apply_gold_bonus(base_gold: int) -> int:
	return base_gold + gold_upgrades * 50

func apply_battery_bonus(base_battery: float) -> float:
	return base_battery + battery_upgrades * 100.0

func apply_range_bonus(base_range: float) -> float:
	return base_range * (1.0 + range_upgrades * 0.05)

func apply_reward_bonus(base_reward: float) -> float:
	return base_reward * (1.0 + reward_upgrades * 0.10)

func is_tower_available(type: int) -> bool:
	if type < 0 or type >= MAX_TOWERS:
		return false
	return tower_unlocked[type]

func is_upgrade_researched(type: int, tier: int) -> bool:
	if type < 0 or type >= MAX_TOWERS:
		return false
	if tier == Enums.UPGRADE_BASE:
		return true
	if tier == Enums.UPGRADE_TIER2:
		return tower_tier2[type]
	if tier >= Enums.UPGRADE_PATH_A and tier <= Enums.UPGRADE_PATH_C:
		return tower_path[type][tier - Enums.UPGRADE_PATH_A]
	return false

func is_ability_unlocked(type: int) -> bool:
	if type < 0 or type >= MAX_ABILITIES:
		return false
	return ability_unlocked[type]

func unlock_ability(type: int) -> void:
	if type >= 0 and type < MAX_ABILITIES:
		ability_unlocked[type] = true

func set_ability_loadout(types: Array[int]) -> void:
	ability_loadout.clear()
	for t in types:
		if t >= 0 and t < MAX_ABILITIES and ability_loadout.size() < 3:
			ability_loadout.append(t)

func mark_enemy_seen(type: int) -> void:
	if type >= 0 and type < MAX_ENEMIES:
		enemies_seen[type] = true

func increment_enemy_defeat(type: int) -> void:
	if type >= 0 and type < MAX_ENEMIES:
		enemy_defeat_count[type] += 1

func mark_boss_defeated(boss_index: int, time: float) -> void:
	if boss_index < 0 or boss_index >= MAX_BOSSES:
		return
	bosses_defeated[boss_index] = true
	if boss_best_time[boss_index] <= 0.0 or time < boss_best_time[boss_index]:
		boss_best_time[boss_index] = time

static func calc_rp_reward(stars: int) -> int:
	return stars
