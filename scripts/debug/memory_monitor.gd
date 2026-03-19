extends RefCounted

## Periodic RAM usage monitoring with configurable thresholds.
## Emits warnings when memory exceeds limits and tracks stats
## for the debug overlay.

## Memory thresholds in bytes
const MOBILE_THRESHOLD: int = 180 * 1024 * 1024   # 180 MB
const DESKTOP_THRESHOLD: int = 512 * 1024 * 1024   # 512 MB

## Poll interval
const POLL_INTERVAL: float = 5.0

var _timer: float = 0.0
var _last_usage_bytes: int = 0
var _peak_usage_bytes: int = 0
var _threshold_bytes: int = 0
var _over_threshold: bool = false

func _init() -> void:
	_threshold_bytes = _detect_threshold()
	_sample()

static func _detect_threshold() -> int:
	if OS.has_feature("mobile") or OS.has_feature("ios") \
			or OS.has_feature("android"):
		return MOBILE_THRESHOLD
	return DESKTOP_THRESHOLD

## Call each frame with delta. Returns true if a new sample was taken.
func update(dt: float) -> bool:
	_timer += dt
	if _timer < POLL_INTERVAL:
		return false
	_timer = 0.0
	_sample()
	return true

func _sample() -> void:
	_last_usage_bytes = OS.get_static_memory_usage()
	if _last_usage_bytes > _peak_usage_bytes:
		_peak_usage_bytes = _last_usage_bytes
	_over_threshold = _last_usage_bytes > _threshold_bytes

## Current memory usage in megabytes.
func get_usage_mb() -> float:
	return _last_usage_bytes / (1024.0 * 1024.0)

## Peak memory usage in megabytes.
func get_peak_mb() -> float:
	return _peak_usage_bytes / (1024.0 * 1024.0)

## Whether current usage exceeds the platform threshold.
func is_over_threshold() -> bool:
	return _over_threshold

## Threshold in megabytes.
func get_threshold_mb() -> float:
	return _threshold_bytes / (1024.0 * 1024.0)

## Formatted string for debug overlay display.
func get_display_text() -> String:
	var warn := " [!]" if _over_threshold else ""
	return "RAM: %.0f/%.0f MB (peak %.0f)%s" % [
		get_usage_mb(), get_threshold_mb(), get_peak_mb(), warn]
