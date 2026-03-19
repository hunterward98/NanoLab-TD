extends Node

const SAVE_DIR := "user://nanolab/"
const PROGRESS_FILE := "progress.json"
const RESEARCH_FILE := "research.json"
const ABILITIES_FILE := "abilities.json"
const BESTIARY_FILE := "bestiary.json"
const ACHIEVEMENTS_FILE := "achievements.json"
const SETTINGS_FILE := "settings.json"

# Legacy paths for migration
const LEGACY_NANOLAB_PATH := "user://nanolab.json"
const LEGACY_LABDEFENSE_PATH := "user://labdefense.json"
const LEGACY_NANOLAB_SETTINGS := "user://nanolab_settings.json"
const LEGACY_LABDEFENSE_SETTINGS := "user://labdefense_settings.json"

var save: SaveData
var settings: GameSettings
var save_dirty: bool = false

func _ready() -> void:
	_ensure_save_dir()
	_migrate_old_saves()
	save = _load_all()
	settings = _load_settings()
	_apply_settings()

func _ensure_save_dir() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_absolute(SAVE_DIR)

# --- Public Save Methods ---

func save_game() -> void:
	save_progress()
	save_research()
	save_abilities()
	save_bestiary()
	save_achievements()
	save_dirty = false

func save_all() -> void:
	save_game()
	save_settings()

func save_progress() -> void:
	var data := {
		"version": SaveData.SAVE_VERSION,
		"rp_available": save.rp_available,
		"rp_total_earned": save.rp_total_earned,
		"level_stars": save.level_stars,
		"highest_level_unlocked": save.highest_level_unlocked,
		"tutorial_step": save.tutorial_step,
		"is_premium": save.is_premium,
		"analytics_consent": save.analytics_consent,
		"total_gold_earned": save.total_gold_earned,
		"total_enemies_killed": save.total_enemies_killed,
	}
	_write_json(SAVE_DIR + PROGRESS_FILE, data)

func save_research() -> void:
	var data := {
		"tower_unlocked": save.tower_unlocked,
		"tower_tier2": save.tower_tier2,
		"tower_path": save.tower_path,
		"battery_upgrades": save.battery_upgrades,
		"gold_upgrades": save.gold_upgrades,
		"range_upgrades": save.range_upgrades,
		"reward_upgrades": save.reward_upgrades,
	}
	_write_json(SAVE_DIR + RESEARCH_FILE, data)

func save_abilities() -> void:
	var data := {
		"ability_loadout": save.ability_loadout,
		"ability_unlocked": save.ability_unlocked,
		"ability_upgrades": save.ability_upgrades,
	}
	_write_json(SAVE_DIR + ABILITIES_FILE, data)

func save_bestiary() -> void:
	var data := {
		"enemies_seen": save.enemies_seen,
		"bosses_defeated": save.bosses_defeated,
		"boss_best_time": save.boss_best_time,
		"enemy_defeat_count": save.enemy_defeat_count,
	}
	_write_json(SAVE_DIR + BESTIARY_FILE, data)

func save_achievements() -> void:
	var data := {
		"achievements_unlocked": save.achievements_unlocked,
		"achievement_progress": save.achievement_progress,
	}
	_write_json(SAVE_DIR + ACHIEVEMENTS_FILE, data)

func save_settings() -> void:
	var data := {
		"master_volume": settings.master_volume,
		"bgm_volume": settings.bgm_volume,
		"sfx_volume": settings.sfx_volume,
		"ambient_volume": settings.ambient_volume,
		"text_scale": settings.text_scale,
		"screen_shake": settings.screen_shake,
		"show_fps": settings.show_fps,
		"default_game_speed": settings.default_game_speed,
		"auto_start_waves": settings.auto_start_waves,
		"camera_pan_sensitivity": settings.camera_pan_sensitivity,
		"camera_zoom_sensitivity": settings.camera_zoom_sensitivity,
		"camera_edge_pan": settings.camera_edge_pan,
		"language": settings.language,
	}
	_write_json(SAVE_DIR + SETTINGS_FILE, data)
	_apply_settings()

# --- File I/O with Backup ---

func _write_json(path: String, data: Dictionary) -> void:
	_backup_file(path)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()

func _backup_file(path: String) -> void:
	if FileAccess.file_exists(path):
		var dir := DirAccess.open(path.get_base_dir())
		if dir:
			var filename := path.get_file()
			dir.copy(filename, filename + ".bak")

func _read_json(path: String) -> Dictionary:
	var data := _try_read_json_file(path)
	if not data.is_empty():
		return data
	# Fallback to backup
	var bak_path := path + ".bak"
	return _try_read_json_file(bak_path)

func _try_read_json_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		return {}
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		file.close()
		return {}
	file.close()
	if json.data is Dictionary:
		return json.data
	return {}

# --- Load ---

func _load_all() -> SaveData:
	var sd := SaveData.create_default()
	_load_progress_into(sd)
	_load_research_into(sd)
	_load_abilities_into(sd)
	_load_bestiary_into(sd)
	_load_achievements_into(sd)
	return sd

func _load_progress_into(sd: SaveData) -> void:
	var data := _read_json(SAVE_DIR + PROGRESS_FILE)
	if data.is_empty():
		return
	sd.rp_available = int(data.get("rp_available", 0))
	sd.rp_total_earned = int(data.get("rp_total_earned", 0))
	var stars: Array = data.get("level_stars", [])
	for i in mini(stars.size(), SaveData.MAX_LEVELS):
		sd.level_stars[i] = int(stars[i])
	sd.highest_level_unlocked = int(data.get("highest_level_unlocked", 1))
	sd.tutorial_step = int(data.get("tutorial_step", 0))
	sd.is_premium = bool(data.get("is_premium", false))
	sd.analytics_consent = bool(data.get("analytics_consent", false))
	sd.total_gold_earned = int(data.get("total_gold_earned", 0))
	sd.total_enemies_killed = int(data.get("total_enemies_killed", 0))

func _load_research_into(sd: SaveData) -> void:
	var data := _read_json(SAVE_DIR + RESEARCH_FILE)
	if data.is_empty():
		return
	_apply_tower_arrays(sd, data)
	sd.battery_upgrades = int(data.get("battery_upgrades", 0))
	sd.gold_upgrades = int(data.get("gold_upgrades", 0))
	sd.range_upgrades = int(data.get("range_upgrades", 0))
	sd.reward_upgrades = int(data.get("reward_upgrades", 0))

func _apply_tower_arrays(sd: SaveData, data: Dictionary) -> void:
	var unlocked: Array = data.get("tower_unlocked", [])
	for i in mini(unlocked.size(), SaveData.MAX_TOWERS):
		sd.tower_unlocked[i] = unlocked[i]
	var t2: Array = data.get("tower_tier2", [])
	for i in mini(t2.size(), SaveData.MAX_TOWERS):
		sd.tower_tier2[i] = t2[i]
	var paths: Array = data.get("tower_path", [])
	for i in mini(paths.size(), SaveData.MAX_TOWERS):
		var p: Array = paths[i]
		for j in mini(p.size(), 3):
			sd.tower_path[i][j] = p[j]

func _load_abilities_into(sd: SaveData) -> void:
	var data := _read_json(SAVE_DIR + ABILITIES_FILE)
	if data.is_empty():
		return
	var ab_loadout: Array = data.get("ability_loadout", [])
	sd.ability_loadout.clear()
	for v in ab_loadout:
		sd.ability_loadout.append(int(v))
	var ab_unlocked: Array = data.get("ability_unlocked", [])
	for i in mini(ab_unlocked.size(), SaveData.MAX_ABILITIES):
		sd.ability_unlocked[i] = ab_unlocked[i]
	var ab_upgrades: Array = data.get("ability_upgrades", [])
	for i in mini(ab_upgrades.size(), SaveData.MAX_ABILITIES):
		sd.ability_upgrades[i] = int(ab_upgrades[i])

func _load_bestiary_into(sd: SaveData) -> void:
	var data := _read_json(SAVE_DIR + BESTIARY_FILE)
	if data.is_empty():
		return
	var seen: Array = data.get("enemies_seen", [])
	for i in mini(seen.size(), SaveData.MAX_ENEMIES):
		sd.enemies_seen[i] = seen[i]
	var defeated: Array = data.get("bosses_defeated", [])
	for i in mini(defeated.size(), SaveData.MAX_BOSSES):
		sd.bosses_defeated[i] = defeated[i]
	var times: Array = data.get("boss_best_time", [])
	for i in mini(times.size(), SaveData.MAX_BOSSES):
		sd.boss_best_time[i] = float(times[i])
	var counts: Array = data.get("enemy_defeat_count", [])
	for i in mini(counts.size(), SaveData.MAX_ENEMIES):
		sd.enemy_defeat_count[i] = int(counts[i])

func _load_achievements_into(sd: SaveData) -> void:
	var data := _read_json(SAVE_DIR + ACHIEVEMENTS_FILE)
	if data.is_empty():
		return
	var unlocked: Array = data.get("achievements_unlocked", [])
	for i in mini(unlocked.size(), SaveData.MAX_ACHIEVEMENTS):
		sd.achievements_unlocked[i] = bool(unlocked[i])
	var progress: Array = data.get("achievement_progress", [])
	for i in mini(progress.size(), SaveData.MAX_ACHIEVEMENTS):
		sd.achievement_progress[i] = int(progress[i])

func _load_settings() -> GameSettings:
	var data := _read_json(SAVE_DIR + SETTINGS_FILE)
	if data.is_empty():
		return GameSettings.new()
	var s := GameSettings.new()
	s.master_volume = clampf(data.get("master_volume", 1.0), 0.0, 1.0)
	s.bgm_volume = clampf(data.get("bgm_volume", 0.8), 0.0, 1.0)
	s.sfx_volume = clampf(data.get("sfx_volume", 1.0), 0.0, 1.0)
	s.ambient_volume = clampf(data.get("ambient_volume", 0.6), 0.0, 1.0)
	s.text_scale = clampf(data.get("text_scale", 1.0), 1.0, 2.0)
	s.screen_shake = bool(data.get("screen_shake", false))
	s.show_fps = bool(data.get("show_fps", false))
	s.default_game_speed = clampi(int(data.get("default_game_speed", 1)), 1, 3)
	s.auto_start_waves = bool(data.get("auto_start_waves", false))
	s.camera_pan_sensitivity = clampf(data.get("camera_pan_sensitivity", 1.0), 0.25, 3.0)
	s.camera_zoom_sensitivity = clampf(data.get("camera_zoom_sensitivity", 1.0), 0.25, 3.0)
	s.camera_edge_pan = bool(data.get("camera_edge_pan", true))
	s.language = str(data.get("language", "en"))
	return s

# --- Migration ---

func _migrate_old_saves() -> void:
	# First rename labdefense -> nanolab if needed
	_rename_legacy_files()
	# Then migrate single-file nanolab.json -> multi-file
	if FileAccess.file_exists(LEGACY_NANOLAB_PATH):
		_migrate_single_file_save()
	if FileAccess.file_exists(LEGACY_NANOLAB_SETTINGS):
		_migrate_single_file_settings()

func _rename_legacy_files() -> void:
	var dir := DirAccess.open("user://")
	if not dir:
		return
	if dir.file_exists("labdefense.json") and not dir.file_exists("nanolab.json"):
		dir.rename("labdefense.json", "nanolab.json")
	if dir.file_exists("labdefense_settings.json") and not dir.file_exists("nanolab_settings.json"):
		dir.rename("labdefense_settings.json", "nanolab_settings.json")

func _migrate_single_file_save() -> void:
	var data := _try_read_json_file(LEGACY_NANOLAB_PATH)
	if data.is_empty():
		return
	var ver: int = int(data.get("version", 0))
	if ver < 2 or ver > SaveData.SAVE_VERSION:
		return
	# Write progress
	_write_json(SAVE_DIR + PROGRESS_FILE, {
		"version": SaveData.SAVE_VERSION,
		"rp_available": data.get("rp_available", 0),
		"rp_total_earned": data.get("rp_total_earned", 0),
		"level_stars": data.get("level_stars", []),
		"highest_level_unlocked": data.get("highest_level_unlocked", 1),
		"tutorial_step": data.get("tutorial_step", 0),
	})
	# Write research
	_write_json(SAVE_DIR + RESEARCH_FILE, {
		"tower_unlocked": data.get("tower_unlocked", []),
		"tower_tier2": data.get("tower_tier2", []),
		"tower_path": data.get("tower_path", []),
		"battery_upgrades": data.get("battery_upgrades", 0),
		"gold_upgrades": data.get("gold_upgrades", 0),
		"range_upgrades": data.get("range_upgrades", 0),
		"reward_upgrades": data.get("reward_upgrades", 0),
	})
	# Write abilities
	_write_json(SAVE_DIR + ABILITIES_FILE, {
		"ability_loadout": data.get("ability_loadout", []),
		"ability_unlocked": data.get("ability_unlocked", []),
		"ability_upgrades": data.get("ability_upgrades", []),
	})
	# Bestiary is new — no data to migrate, skip writing empty file
	# Delete old file
	var dir := DirAccess.open("user://")
	if dir:
		dir.remove("nanolab.json")

func _migrate_single_file_settings() -> void:
	var data := _try_read_json_file(LEGACY_NANOLAB_SETTINGS)
	if data.is_empty():
		return
	_write_json(SAVE_DIR + SETTINGS_FILE, data)
	var dir := DirAccess.open("user://")
	if dir:
		dir.remove("nanolab_settings.json")

# --- Audio ---

func _apply_settings() -> void:
	_apply_audio_settings()
	if settings.language in ["en", "es"]:
		TranslationServer.set_locale(settings.language)

func _apply_audio_settings() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(settings.master_volume))
	var bgm_idx := AudioServer.get_bus_index("BGM")
	if bgm_idx >= 0:
		AudioServer.set_bus_volume_db(bgm_idx, linear_to_db(settings.bgm_volume))
	var sfx_idx := AudioServer.get_bus_index("SFX")
	if sfx_idx >= 0:
		AudioServer.set_bus_volume_db(sfx_idx, linear_to_db(settings.sfx_volume))
	var ambient_idx := AudioServer.get_bus_index("Ambient")
	if ambient_idx >= 0:
		AudioServer.set_bus_volume_db(ambient_idx, linear_to_db(settings.ambient_volume))
