class_name LevelDBGen

# Router for generated levels 61-100 (Chapters 7-10)
# Delegates to per-chapter files to stay under 500-line limit.

const Ch7 := preload("res://scripts/data/level_db_ch7.gd")
const Ch8 := preload("res://scripts/data/level_db_ch8.gd")
const Ch9 := preload("res://scripts/data/level_db_ch9.gd")
const Ch10 := preload("res://scripts/data/level_db_ch10.gd")

static func get_level(level_num: int) -> LevelDef:
	if level_num >= 61 and level_num <= 70:
		return Ch7.get_level(level_num)
	elif level_num >= 71 and level_num <= 80:
		return Ch8.get_level(level_num)
	elif level_num >= 81 and level_num <= 90:
		return Ch9.get_level(level_num)
	elif level_num >= 91 and level_num <= 100:
		return Ch10.get_level(level_num)
	else:
		push_warning("Unknown generated level: %d" % level_num)
		return LevelDef.new()
