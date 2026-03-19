extends CanvasLayer

## Achievement popup — slides in from top-right when an achievement is earned.
## Queues multiple popups if earned simultaneously.

const POPUP_DURATION := 3.0
const SLIDE_SPEED := 300.0
const POPUP_WIDTH := 280
const POPUP_HEIGHT := 60
const POPUP_MARGIN := 10

var _queue: Array[String] = []  # achievement ids waiting to display
var _panel: PanelContainer
var _title_label: Label
var _rp_label: Label
var _timer: float = 0.0
var _state: int = 0  # 0=hidden, 1=sliding_in, 2=showing, 3=sliding_out
var _panel_x: float = 0.0
var _target_x: float = 0.0


func _ready() -> void:
	layer = 90
	_build_ui()
	AchievementManager.achievement_unlocked.connect(_on_achievement_unlocked)


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(POPUP_WIDTH, POPUP_HEIGHT)
	_panel.size = Vector2(POPUP_WIDTH, POPUP_HEIGHT)
	_panel.position = Vector2(1280, POPUP_MARGIN)
	_panel_x = 1280.0
	_style_panel()

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	_panel.add_child(vbox)

	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 14)
	_title_label.add_theme_color_override("font_color", Color8(255, 220, 80))
	vbox.add_child(_title_label)

	_rp_label = Label.new()
	_rp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rp_label.add_theme_font_size_override("font_size", 12)
	_rp_label.add_theme_color_override("font_color", Color8(100, 200, 255))
	vbox.add_child(_rp_label)

	add_child(_panel)


func _style_panel() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(30, 35, 50, 230)
	sb.border_color = Color8(255, 220, 80)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(8)
	_panel.add_theme_stylebox_override("panel", sb)


func _on_achievement_unlocked(id: String) -> void:
	_queue.append(id)
	if _state == 0:
		_show_next()


func _show_next() -> void:
	if _queue.is_empty():
		_state = 0
		return
	var id: String = _queue.pop_front()
	var d: Resource = AchievementManager.get_def(id)
	if not d:
		_show_next()
		return
	_title_label.text = tr(d.title_key)
	if d.rp_reward > 0:
		_rp_label.text = "+%d RP" % d.rp_reward
		_rp_label.visible = true
	else:
		_rp_label.visible = false
	_target_x = 1280.0 - POPUP_WIDTH - POPUP_MARGIN
	_panel_x = 1280.0
	_state = 1
	_timer = 0.0


func _process(dt: float) -> void:
	if _state == 0:
		return
	if _state == 1:  # sliding in
		_panel_x = move_toward(_panel_x, _target_x, SLIDE_SPEED * dt)
		if absf(_panel_x - _target_x) < 1.0:
			_panel_x = _target_x
			_state = 2
			_timer = 0.0
	elif _state == 2:  # showing
		_timer += dt
		if _timer >= POPUP_DURATION:
			_state = 3
	elif _state == 3:  # sliding out
		_panel_x = move_toward(_panel_x, 1280.0, SLIDE_SPEED * dt)
		if _panel_x >= 1280.0:
			_show_next()
	_panel.position.x = _panel_x
