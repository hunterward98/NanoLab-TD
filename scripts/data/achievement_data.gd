class_name AchievementData
## Static achievement definitions — 44 achievements.

const _AchievementDef := preload("res://scripts/data/achievement_def.gd")

static func get_all() -> Array:
	var defs: Array = []
	_add_progression(defs)
	_add_research(defs)
	_add_gameplay(defs)
	_add_collection(defs)
	_add_bonus(defs)
	_add_incremental(defs)
	return defs


static func _ad(id: String, title: String, desc: String,
		rp: int, cat: int, target: int = 1) -> Resource:
	return _AchievementDef.create(id, title, desc, rp, cat, target)


static func _add_progression(defs: Array) -> void:
	var C := Enums.AchievementCategory.PROGRESSION
	defs.append(_ad("first_blood", "ACH_FIRST_BLOOD_TITLE", "ACH_FIRST_BLOOD_DESC", 2, C))
	# Chapter clears (10)
	for i in 10:
		var n: int = i + 1
		var sid: String = "ch%d_clear" % n
		var t_key: String = "ACH_CH%d_CLEAR_TITLE" % n
		var d_key: String = "ACH_CH%d_CLEAR_DESC" % n
		defs.append(_ad(sid, t_key, d_key, 0, C))
	# All stars per chapter (10)
	for i in 10:
		var n: int = i + 1
		var sid: String = "ch%d_all_stars" % n
		var t_key: String = "ACH_CH%d_ALL_STARS_TITLE" % n
		var d_key: String = "ACH_CH%d_ALL_STARS_DESC" % n
		defs.append(_ad(sid, t_key, d_key, 3, C))
	# The End
	defs.append(_ad("the_end", "ACH_THE_END_TITLE", "ACH_THE_END_DESC", 0, C))


static func _add_research(defs: Array) -> void:
	var C := Enums.AchievementCategory.RESEARCH
	defs.append(_ad("tower_scholar", "ACH_TOWER_SCHOLAR_TITLE", "ACH_TOWER_SCHOLAR_DESC", 5, C))
	defs.append(_ad("ability_master", "ACH_ABILITY_MASTER_TITLE", "ACH_ABILITY_MASTER_DESC", 5, C))
	defs.append(_ad("full_research", "ACH_FULL_RESEARCH_TITLE", "ACH_FULL_RESEARCH_DESC", 10, C))


static func _add_gameplay(defs: Array) -> void:
	var C := Enums.AchievementCategory.GAMEPLAY
	defs.append(_ad("speed_demon", "ACH_SPEED_DEMON_TITLE", "ACH_SPEED_DEMON_DESC", 5, C))
	defs.append(_ad("no_abilities", "ACH_NO_ABILITIES_TITLE", "ACH_NO_ABILITIES_DESC", 5, C))
	defs.append(_ad("tower_minimalist", "ACH_TOWER_MINIMALIST_TITLE", "ACH_TOWER_MINIMALIST_DESC", 5, C))
	defs.append(_ad("untouchable", "ACH_UNTOUCHABLE_TITLE", "ACH_UNTOUCHABLE_DESC", 5, C))
	defs.append(_ad("combo_master", "ACH_COMBO_MASTER_TITLE", "ACH_COMBO_MASTER_DESC", 5, C))


static func _add_collection(defs: Array) -> void:
	var C := Enums.AchievementCategory.COLLECTION
	defs.append(_ad("pathogen_expert", "ACH_PATHOGEN_EXPERT_TITLE", "ACH_PATHOGEN_EXPERT_DESC", 5, C))
	defs.append(_ad("all_bosses", "ACH_ALL_BOSSES_TITLE", "ACH_ALL_BOSSES_DESC", 10, C))


static func _add_bonus(defs: Array) -> void:
	var C := Enums.AchievementCategory.BONUS
	defs.append(_ad("overkill", "ACH_OVERKILL_TITLE", "ACH_OVERKILL_DESC", 0, C))
	defs.append(_ad("pyromaniac", "ACH_PYROMANIAC_TITLE", "ACH_PYROMANIAC_DESC", 0, C))
	defs.append(_ad("blackout", "ACH_BLACKOUT_TITLE", "ACH_BLACKOUT_DESC", 0, C))


static func _add_incremental(defs: Array) -> void:
	var C := Enums.AchievementCategory.INCREMENTAL
	defs.append(_ad("exterminator_1", "ACH_EXTERMINATOR_1_TITLE", "ACH_EXTERMINATOR_1_DESC", 0, C, 500))
	defs.append(_ad("exterminator_2", "ACH_EXTERMINATOR_2_TITLE", "ACH_EXTERMINATOR_2_DESC", 0, C, 2500))
	defs.append(_ad("exterminator_3", "ACH_EXTERMINATOR_3_TITLE", "ACH_EXTERMINATOR_3_DESC", 0, C, 10000))
	defs.append(_ad("star_collector_1", "ACH_STAR_COLLECTOR_1_TITLE", "ACH_STAR_COLLECTOR_1_DESC", 0, C, 50))
	defs.append(_ad("star_collector_2", "ACH_STAR_COLLECTOR_2_TITLE", "ACH_STAR_COLLECTOR_2_DESC", 0, C, 150))
	defs.append(_ad("star_collector_3", "ACH_STAR_COLLECTOR_3_TITLE", "ACH_STAR_COLLECTOR_3_DESC", 0, C, 250))
	defs.append(_ad("gold_hoarder", "ACH_GOLD_HOARDER_TITLE", "ACH_GOLD_HOARDER_DESC", 0, C, 50000))
	defs.append(_ad("research_pioneer", "ACH_RESEARCH_PIONEER_TITLE", "ACH_RESEARCH_PIONEER_DESC", 0, C, 25))
	defs.append(_ad("research_veteran", "ACH_RESEARCH_VETERAN_TITLE", "ACH_RESEARCH_VETERAN_DESC", 0, C, 75))
