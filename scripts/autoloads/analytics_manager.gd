extends Node
## Event tracking wrapper. Stubs for Firebase Analytics.
## Logs to console in debug builds and to a local JSON file for dev debugging.

const LOG_FILE := "user://nanolab/analytics_log.json"
const MAX_LOG_ENTRIES := 500

## Whether analytics is enabled (respects user consent).
var enabled: bool = false
## Session tracking
var _session_start_time: float = 0.0
var _log_entries: Array[Dictionary] = []

func _ready() -> void:
	if SaveManager.save:
		enabled = SaveManager.save.analytics_consent
	_session_start_time = Time.get_unix_time_from_system()
	if enabled:
		session_start()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and enabled:
		var duration: float = Time.get_unix_time_from_system() - _session_start_time
		session_end(duration)
		_flush_log()

## Core logging method. Sends to Firebase in production, logs locally in debug.
func log_event(event_name: String, params: Dictionary = {}) -> void:
	if not enabled:
		return
	var entry := {
		"event": event_name,
		"params": params,
		"timestamp": Time.get_unix_time_from_system(),
	}
	if OS.is_debug_build():
		print("[Analytics] %s: %s" % [event_name, str(params)])
	_log_entries.append(entry)
	if _log_entries.size() >= MAX_LOG_ENTRIES:
		_flush_log()
	# TODO: Send to Firebase Analytics SDK

# --- Common Event Helpers ---

func level_start(level_num: int, chapter: int) -> void:
	log_event("level_start", {"level": level_num, "chapter": chapter})

func level_complete(level_num: int, stars: int, time_sec: float, towers_placed: int) -> void:
	log_event("level_complete", {
		"level": level_num, "stars": stars,
		"time": time_sec, "towers_placed": towers_placed,
	})

func level_failed(level_num: int, wave_reached: int, lives_remaining: int) -> void:
	log_event("level_failed", {
		"level": level_num, "wave_reached": wave_reached,
		"lives_remaining": lives_remaining,
	})

func tower_placed(tower_type: int, tier: int, grid_pos: Vector2i) -> void:
	log_event("tower_placed", {
		"tower_type": tower_type, "tier": tier,
		"grid_x": grid_pos.x, "grid_y": grid_pos.y,
	})

func tower_sold(tower_type: int, tier: int) -> void:
	log_event("tower_sold", {"tower_type": tower_type, "tier": tier})

func tower_upgraded(tower_type: int, from_tier: int, to_tier: int) -> void:
	log_event("tower_upgraded", {
		"tower_type": tower_type, "from_tier": from_tier, "to_tier": to_tier,
	})

func ability_used(ability_type: int) -> void:
	log_event("ability_used", {"ability_type": ability_type})

func research_unlocked(node_id: int, rp_spent: int) -> void:
	log_event("research_unlocked", {"node_id": node_id, "rp_spent": rp_spent})

func iap_initiated(product_id: String) -> void:
	log_event("iap_initiated", {"product_id": product_id})

func iap_completed(product_id: String, success: bool) -> void:
	log_event("iap_completed", {"product_id": product_id, "success": success})

func session_start() -> void:
	log_event("session_start", {})

func session_end(duration: float) -> void:
	log_event("session_end", {"duration_sec": duration})

## Update consent state from settings.
func set_consent(consent: bool) -> void:
	enabled = consent
	if SaveManager.save:
		SaveManager.save.analytics_consent = consent
	if enabled and _session_start_time > 0.0:
		session_start()

# --- Local Log File ---

func _flush_log() -> void:
	if _log_entries.is_empty():
		return
	var existing := _read_existing_log()
	existing.append_array(_log_entries)
	# Keep only the most recent entries to avoid unbounded growth
	if existing.size() > MAX_LOG_ENTRIES:
		existing = existing.slice(existing.size() - MAX_LOG_ENTRIES)
	var file := FileAccess.open(LOG_FILE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(existing, "\t"))
		file.close()
	_log_entries.clear()

func _read_existing_log() -> Array:
	if not FileAccess.file_exists(LOG_FILE):
		return []
	var file := FileAccess.open(LOG_FILE, FileAccess.READ)
	if not file:
		return []
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		file.close()
		return []
	file.close()
	if json.data is Array:
		return json.data
	return []
