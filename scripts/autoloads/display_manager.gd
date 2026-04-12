extends Node

## Manages window mode (windowed/fullscreen/borderless) and integer scaling.
## Provides a resize debounce flag for OS-driven resize events.

const BASE_W := 640
const BASE_H := 360

# Resize debounce
var is_resizing: bool = false
var _resize_timer: Timer


func _ready() -> void:
	_resize_timer = Timer.new()
	_resize_timer.one_shot = true
	_resize_timer.wait_time = 0.15
	_resize_timer.timeout.connect(_on_resize_settled)
	add_child(_resize_timer)

	get_tree().root.size_changed.connect(_on_size_changed)

	# Apply saved settings on startup (deferred so SaveManager is ready)
	call_deferred("_apply_saved_settings")


func _apply_saved_settings() -> void:
	var s: GameSettings = SaveManager.settings
	# Auto-detect best integer scale on first launch (default is 1)
	if s.window_scale <= 1:
		s.window_scale = _detect_best_scale()
		SaveManager.save_settings()
	set_window_mode(s.window_mode)
	if s.window_mode == 0:
		set_window_scale(s.window_scale)


func set_window_mode(mode: int) -> void:
	match mode:
		0:  # Windowed
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
		1:  # Fullscreen
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		2:  # Borderless fullscreen
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
			var screen_size := DisplayServer.screen_get_size()
			DisplayServer.window_set_size(screen_size)
			DisplayServer.window_set_position(Vector2i.ZERO)


func set_window_scale(multiplier: int) -> void:
	multiplier = clampi(multiplier, 1, 3)
	var target_w := BASE_W * multiplier
	var target_h := BASE_H * multiplier

	# Clamp to screen size
	var screen_size := DisplayServer.screen_get_size()
	if target_w > screen_size.x or target_h > screen_size.y:
		multiplier = mini(screen_size.x / BASE_W, screen_size.y / BASE_H)
		multiplier = maxi(multiplier, 1)
		target_w = BASE_W * multiplier
		target_h = BASE_H * multiplier

	DisplayServer.window_set_size(Vector2i(target_w, target_h))
	_center_window()


func _center_window() -> void:
	var screen_size := DisplayServer.screen_get_size()
	var win_size := DisplayServer.window_get_size()
	var pos := Vector2i(
		(screen_size.x - win_size.x) / 2,
		(screen_size.y - win_size.y) / 2
	)
	DisplayServer.window_set_position(pos)


func _detect_best_scale() -> int:
	var screen_size := DisplayServer.screen_get_size()
	var max_x := screen_size.x / BASE_W
	var max_y := screen_size.y / BASE_H
	var best := mini(max_x, max_y)
	return clampi(best, 1, 3)


func _on_size_changed() -> void:
	is_resizing = true
	_resize_timer.start()


func _on_resize_settled() -> void:
	is_resizing = false
