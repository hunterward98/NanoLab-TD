class_name GameCamera
extends Camera2D

## Camera2D subclass providing zoom/pan controls for the game area.
## Supports scroll-wheel zoom, WASD/edge pan, middle-mouse drag, and mobile gestures.

# --- Constants ---
const ZOOM_MIN := 1.0
const ZOOM_MAX := 2.5
const ZOOM_STEP := 0.25
const ZOOM_LERP_SPEED := 10.0

const PAN_SPEED_BASE := 400.0
const EDGE_PAN_MARGIN := 20.0
const EDGE_PAN_SPEED := 300.0

const AUTO_FOLLOW_DELAY := 3.0
const AUTO_FOLLOW_LERP := 2.0

# Game area bounds (world coordinates)
const GAME_AREA_X := GameState.GAME_OFFSET_X
const GAME_AREA_Y := GameState.GAME_OFFSET_Y
const GAME_AREA_W: float = GameState.GRID_COLS * GameState.CELL_SIZE  # 1040
const GAME_AREA_H: float = GameState.GRID_ROWS * GameState.CELL_SIZE  # 680
const GAME_CENTER_X: float = GAME_AREA_X + GAME_AREA_W / 2.0  # 520
const GAME_CENTER_Y: float = GAME_AREA_Y + GAME_AREA_H / 2.0  # 380

# Viewport dimensions (game area only, excluding panel)
const VIEW_W := 1040.0
const VIEW_H := 720.0

# --- State ---
var _target_zoom: float = 1.0
var _current_zoom: float = 1.0

var _middle_drag_active: bool = false
var _middle_drag_start: Vector2 = Vector2.ZERO

var _manual_input_timer: float = 0.0
var _auto_follow_enabled: bool = false

var _pan_sensitivity: float = 1.0
var _zoom_sensitivity: float = 1.0

# Touch state for mobile
var _touch_points: Dictionary = {}  # touch_index -> position
var _pinch_start_dist: float = 0.0
var _pinch_start_zoom: float = 1.0
var _touch_drag_active: bool = false
var _touch_drag_start: Vector2 = Vector2.ZERO

# Reference to GameState for tower-selection checks
var gs: GameState


func _ready() -> void:
	_apply_default_position()
	_load_sensitivity()


func _apply_default_position() -> void:
	position = Vector2(GAME_CENTER_X, GAME_CENTER_Y)
	_target_zoom = ZOOM_MIN
	_current_zoom = ZOOM_MIN
	zoom = Vector2(ZOOM_MIN, ZOOM_MIN)


func _load_sensitivity() -> void:
	if SaveManager and SaveManager.settings:
		_pan_sensitivity = SaveManager.settings.camera_pan_sensitivity
		_zoom_sensitivity = SaveManager.settings.camera_zoom_sensitivity


func _process(dt: float) -> void:
	_handle_keyboard_pan(dt)
	_handle_edge_pan(dt)
	_update_zoom_lerp(dt)
	_update_auto_follow(dt)
	_clamp_position()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_handle_mouse_button(event)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event)
	elif event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_touch_drag(event)
	elif event.is_action_pressed("camera_reset"):
		reset_camera()


# ================================================================
# Mouse Controls
# ================================================================
func _handle_mouse_button(event: InputEventMouseButton) -> void:
	match event.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			if event.pressed:
				_zoom_by(ZOOM_STEP * _zoom_sensitivity)
		MOUSE_BUTTON_WHEEL_DOWN:
			if event.pressed:
				_zoom_by(-ZOOM_STEP * _zoom_sensitivity)
		MOUSE_BUTTON_MIDDLE:
			if event.pressed:
				_middle_drag_active = true
				_middle_drag_start = event.position
			else:
				_middle_drag_active = false


func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if not _middle_drag_active:
		return
	var drag_delta: Vector2 = -event.relative / _current_zoom * _pan_sensitivity
	position += drag_delta
	_mark_manual_input()


# ================================================================
# Keyboard Pan (WASD + arrow keys via input actions)
# ================================================================
func _handle_keyboard_pan(dt: float) -> void:
	var pan_dir := Vector2.ZERO
	if Input.is_action_pressed("camera_pan_left"):
		pan_dir.x -= 1.0
	if Input.is_action_pressed("camera_pan_right"):
		pan_dir.x += 1.0
	if Input.is_action_pressed("camera_pan_up"):
		pan_dir.y -= 1.0
	if Input.is_action_pressed("camera_pan_down"):
		pan_dir.y += 1.0
	if pan_dir != Vector2.ZERO:
		pan_dir = pan_dir.normalized()
		var speed: float = PAN_SPEED_BASE * _pan_sensitivity / _current_zoom
		position += pan_dir * speed * dt
		_mark_manual_input()


# ================================================================
# Edge Pan (cursor near viewport edges)
# ================================================================
func _handle_edge_pan(dt: float) -> void:
	if _middle_drag_active:
		return
	var mpos := get_viewport().get_mouse_position()
	var vp_size := get_viewport_rect().size
	var pan_dir := Vector2.ZERO

	if mpos.x < EDGE_PAN_MARGIN and mpos.x >= 0:
		pan_dir.x -= 1.0
	elif mpos.x > vp_size.x - EDGE_PAN_MARGIN and mpos.x <= vp_size.x:
		pan_dir.x += 1.0
	if mpos.y < EDGE_PAN_MARGIN and mpos.y >= 0:
		pan_dir.y -= 1.0
	elif mpos.y > vp_size.y - EDGE_PAN_MARGIN and mpos.y <= vp_size.y:
		pan_dir.y += 1.0

	if pan_dir != Vector2.ZERO:
		# Only edge-pan when zoomed in
		if _current_zoom <= ZOOM_MIN + 0.01:
			return
		pan_dir = pan_dir.normalized()
		var speed: float = EDGE_PAN_SPEED * _pan_sensitivity / _current_zoom
		position += pan_dir * speed * dt
		_mark_manual_input()


# ================================================================
# Touch Controls (mobile)
# ================================================================
func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		_touch_points[event.index] = event.position
		if _touch_points.size() == 2:
			_start_pinch()
		elif _touch_points.size() == 1 and _can_touch_pan():
			_touch_drag_active = true
			_touch_drag_start = event.position
	else:
		_touch_points.erase(event.index)
		if _touch_points.size() < 2:
			_pinch_start_dist = 0.0
		if _touch_points.size() == 0:
			_touch_drag_active = false
		# Double-tap reset (check for double_tap flag if available)
		if event.double_tap:
			reset_camera()


func _handle_touch_drag(event: InputEventScreenDrag) -> void:
	_touch_points[event.index] = event.position
	if _touch_points.size() == 2:
		_update_pinch()
	elif _touch_points.size() == 1 and _touch_drag_active:
		var drag_delta: Vector2 = -event.relative / _current_zoom * _pan_sensitivity
		position += drag_delta
		_mark_manual_input()


func _start_pinch() -> void:
	var keys: Array = _touch_points.keys()
	var p1: Vector2 = _touch_points[keys[0]]
	var p2: Vector2 = _touch_points[keys[1]]
	_pinch_start_dist = p1.distance_to(p2)
	_pinch_start_zoom = _target_zoom


func _update_pinch() -> void:
	if _pinch_start_dist < 1.0:
		return
	var keys: Array = _touch_points.keys()
	var p1: Vector2 = _touch_points[keys[0]]
	var p2: Vector2 = _touch_points[keys[1]]
	var dist: float = p1.distance_to(p2)
	var scale_factor: float = dist / _pinch_start_dist
	_target_zoom = clampf(_pinch_start_zoom * scale_factor, ZOOM_MIN, ZOOM_MAX)
	_mark_manual_input()


func _can_touch_pan() -> bool:
	if gs and gs.has_tower_selected:
		return false
	return true


# ================================================================
# Zoom
# ================================================================
func _zoom_by(amount: float) -> void:
	_target_zoom = clampf(_target_zoom + amount, ZOOM_MIN, ZOOM_MAX)
	_mark_manual_input()


func _update_zoom_lerp(dt: float) -> void:
	if absf(_current_zoom - _target_zoom) < 0.001:
		_current_zoom = _target_zoom
	else:
		_current_zoom = lerpf(_current_zoom, _target_zoom, ZOOM_LERP_SPEED * dt)
	zoom = Vector2(_current_zoom, _current_zoom)


# ================================================================
# Auto-follow (lerp toward action center when zoomed in)
# ================================================================
func _mark_manual_input() -> void:
	_manual_input_timer = AUTO_FOLLOW_DELAY
	_auto_follow_enabled = false


func _update_auto_follow(dt: float) -> void:
	if _manual_input_timer > 0.0:
		_manual_input_timer -= dt
		if _manual_input_timer <= 0.0:
			_auto_follow_enabled = true
		return

	if not _auto_follow_enabled:
		return
	if _current_zoom <= ZOOM_MIN + 0.01:
		return

	var action_center := _compute_action_center()
	if action_center == Vector2.ZERO:
		return

	position = position.lerp(action_center, AUTO_FOLLOW_LERP * dt)


func _compute_action_center() -> Vector2:
	if not gs:
		return Vector2.ZERO
	var enemies := gs.get_enemies()
	if enemies.is_empty():
		return Vector2.ZERO
	var center := Vector2.ZERO
	for enemy in enemies:
		center += enemy.position
	center /= float(enemies.size())
	return center


# ================================================================
# Camera Limits
# ================================================================
func _clamp_position() -> void:
	# Calculate the visible area half-size in world coordinates
	var half_view := Vector2(VIEW_W, VIEW_H) / (2.0 * _current_zoom)

	# The camera center must stay so the viewport shows only game area
	var min_x: float = GAME_AREA_X + half_view.x
	var max_x: float = GAME_AREA_X + GAME_AREA_W - half_view.x
	var min_y: float = GAME_AREA_Y + half_view.y
	var max_y: float = GAME_AREA_Y + GAME_AREA_H - half_view.y

	# When not zoomed in enough, center on the game area
	if min_x > max_x:
		position.x = GAME_CENTER_X
	else:
		position.x = clampf(position.x, min_x, max_x)

	if min_y > max_y:
		position.y = GAME_CENTER_Y
	else:
		position.y = clampf(position.y, min_y, max_y)


# ================================================================
# Reset
# ================================================================
func reset_camera() -> void:
	_target_zoom = ZOOM_MIN
	position = Vector2(GAME_CENTER_X, GAME_CENTER_Y)
	_manual_input_timer = 0.0
	_auto_follow_enabled = false


# ================================================================
# Coordinate Helpers
# ================================================================

## Convert screen position to world position (accounts for camera transform).
func screen_to_world(screen_pos: Vector2) -> Vector2:
	var canvas_transform := get_viewport().get_canvas_transform()
	return canvas_transform.affine_inverse() * screen_pos
