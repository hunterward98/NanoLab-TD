extends Node

## Manages achievement state, progress tracking, and unlock logic.

const _AchievementDef := preload("res://scripts/data/achievement_def.gd")
const _AchievementData := preload("res://scripts/data/achievement_data.gd")

signal achievement_unlocked(id: String)

var defs: Array = []  # Array of AchievementDef
var _id_to_index: Dictionary = {}  # String -> int


func _ready() -> void:
	defs = _AchievementData.get_all()
	for i in defs.size():
		_id_to_index[defs[i].id] = i


# --- Public API ---

func is_unlocked(id: String) -> bool:
	var idx: int = _id_to_index.get(id, -1)
	if idx < 0 or idx >= SaveManager.save.achievements_unlocked.size():
		return false
	return SaveManager.save.achievements_unlocked[idx]


func get_progress(id: String) -> int:
	var idx: int = _id_to_index.get(id, -1)
	if idx < 0 or idx >= SaveManager.save.achievement_progress.size():
		return 0
	return SaveManager.save.achievement_progress[idx]


func get_def(id: String) -> Resource:
	var idx: int = _id_to_index.get(id, -1)
	if idx < 0 or idx >= defs.size():
		return null
	return defs[idx]


func get_def_by_index(idx: int) -> Resource:
	if idx < 0 or idx >= defs.size():
		return null
	return defs[idx]


func get_count() -> int:
	return defs.size()


func get_unlocked_count() -> int:
	var count: int = 0
	for unlocked in SaveManager.save.achievements_unlocked:
		if unlocked:
			count += 1
	return count


# --- Grant / Progress ---

func grant_achievement(id: String) -> void:
	var idx: int = _id_to_index.get(id, -1)
	if idx < 0:
		return
	if SaveManager.save.achievements_unlocked[idx]:
		return
	SaveManager.save.achievements_unlocked[idx] = true
	var d: Resource = defs[idx]
	if d.rp_reward > 0:
		SaveManager.save.rp_available += d.rp_reward
		SaveManager.save.rp_total_earned += d.rp_reward
	SaveManager.save_achievements()
	if d.rp_reward > 0:
		SaveManager.save_progress()
	achievement_unlocked.emit(id)


func set_progress(id: String, value: int) -> void:
	var idx: int = _id_to_index.get(id, -1)
	if idx < 0:
		return
	if SaveManager.save.achievements_unlocked[idx]:
		return
	SaveManager.save.achievement_progress[idx] = value
	if value >= defs[idx].target_value:
		grant_achievement(id)


func increment_progress(id: String, amount: int = 1) -> void:
	var idx: int = _id_to_index.get(id, -1)
	if idx < 0:
		return
	if SaveManager.save.achievements_unlocked[idx]:
		return
	var new_val: int = SaveManager.save.achievement_progress[idx] + amount
	set_progress(id, new_val)


# --- Check Methods (called from game systems) ---

func check_level_complete(level_num: int, lives: int, max_lives: int,
		towers_placed: int, used_abilities: bool, game_speed: int) -> void:
	_check_first_blood()
	_check_chapter_clear(level_num)
	_check_chapter_all_stars()
	_check_the_end(level_num)
	_check_untouchable(lives, max_lives)
	_check_tower_minimalist(towers_placed)
	_check_speed_demon(game_speed)
	_check_no_abilities(level_num, used_abilities)


func check_enemy_killed(total_kills: int) -> void:
	set_progress("exterminator_1", total_kills)
	set_progress("exterminator_2", total_kills)
	set_progress("exterminator_3", total_kills)


func check_stars(total_stars: int) -> void:
	set_progress("star_collector_1", total_stars)
	set_progress("star_collector_2", total_stars)
	set_progress("star_collector_3", total_stars)


func check_gold_earned(total_gold: int) -> void:
	set_progress("gold_hoarder", total_gold)


func check_research_count(count: int) -> void:
	set_progress("research_pioneer", count)
	set_progress("research_veteran", count)
	_check_full_research(count)


func check_bestiary() -> void:
	_check_pathogen_expert()
	_check_all_bosses()


func check_tower_placed() -> void:
	_check_tower_scholar()


func check_ability_used() -> void:
	_check_ability_master()


func check_overkill(damage: float) -> void:
	if damage >= 10000.0:
		grant_achievement("overkill")


func check_pyromaniac(heat_tower_count: int) -> void:
	if heat_tower_count >= 10:
		grant_achievement("pyromaniac")


func check_blackout(is_boss_wave: bool) -> void:
	if is_boss_wave:
		grant_achievement("blackout")


# --- Internal Checks ---

func _check_first_blood() -> void:
	grant_achievement("first_blood")


func _check_chapter_clear(level_num: int) -> void:
	var chapter: int = GameData.get_level_chapter(level_num)
	var ch_data: Dictionary = GameData.chapters[chapter]
	var first: int = ch_data.first_level
	var last: int = ch_data.last_level
	for lv in range(first, last + 1):
		var idx: int = lv - 1
		if idx >= SaveManager.save.level_stars.size():
			return
		if SaveManager.save.level_stars[idx] <= 0:
			return
	var ach_id: String = "ch%d_clear" % (chapter + 1)
	grant_achievement(ach_id)


func _check_chapter_all_stars() -> void:
	for ch in 10:
		if ch >= GameData.chapters.size():
			break
		var ch_data: Dictionary = GameData.chapters[ch]
		var all_three: bool = true
		for lv in range(ch_data.first_level, ch_data.last_level + 1):
			var idx: int = lv - 1
			if idx >= SaveManager.save.level_stars.size():
				all_three = false
				break
			if SaveManager.save.level_stars[idx] < 3:
				all_three = false
				break
		if all_three:
			grant_achievement("ch%d_all_stars" % (ch + 1))


func _check_the_end(level_num: int) -> void:
	if level_num >= 100:
		grant_achievement("the_end")


func _check_untouchable(lives: int, max_lives: int) -> void:
	if lives >= max_lives:
		grant_achievement("untouchable")


func _check_tower_minimalist(towers_placed: int) -> void:
	if towers_placed <= 5:
		grant_achievement("tower_minimalist")


func _check_speed_demon(game_speed: int) -> void:
	if game_speed >= 3:
		grant_achievement("speed_demon")


func _check_no_abilities(level_num: int, used_abilities: bool) -> void:
	if not used_abilities and level_num >= 41:
		grant_achievement("no_abilities")


func _check_tower_scholar() -> void:
	for i in Enums.TowerType.COUNT:
		if not SaveManager.save.tower_unlocked[i]:
			return
	grant_achievement("tower_scholar")


func _check_ability_master() -> void:
	for i in Enums.AbilityType.COUNT:
		if not SaveManager.save.ability_unlocked[i]:
			return
	grant_achievement("ability_master")


func _check_full_research(count: int) -> void:
	if count >= GameData.research_nodes.size():
		grant_achievement("full_research")


func _check_pathogen_expert() -> void:
	for seen in SaveManager.save.enemies_seen:
		if not seen:
			return
	grant_achievement("pathogen_expert")


func _check_all_bosses() -> void:
	for defeated in SaveManager.save.bosses_defeated:
		if not defeated:
			return
	grant_achievement("all_bosses")
