extends Control
## Analytics consent screen — shown on first launch.
## User must explicitly opt in or out before proceeding.

signal consent_given(accepted: bool)

const BG_COLOR := Color8(15, 18, 25)
const TEXT_COLOR := Color8(200, 210, 230)
const HEADING_COLOR := Color8(220, 230, 255)
const ACCENT_COLOR := Color8(80, 150, 255)
const PANEL_WIDTH := 600
const PANEL_HEIGHT := 420

var _accept_btn: Button
var _decline_btn: Button
var _privacy_btn: Button


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	_build_background()
	var panel := _build_panel()
	_build_heading(panel)
	_build_description(panel)
	_build_bullet_list(panel)
	_build_privacy_link(panel)
	_build_buttons(panel)


func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = BG_COLOR
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)


func _build_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var px: float = (1280.0 - PANEL_WIDTH) / 2.0
	var py: float = (720.0 - PANEL_HEIGHT) / 2.0
	panel.position = Vector2(px, py)
	panel.size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color8(25, 30, 42)
	sb.border_color = Color8(60, 70, 90)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)
	return panel


func _build_heading(parent: PanelContainer) -> void:
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	parent.add_child(vbox)

	var heading := Label.new()
	heading.text = tr("UI_ANALYTICS_CONSENT")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 22)
	heading.add_theme_color_override("font_color", HEADING_COLOR)
	vbox.add_child(heading)

	# Store vbox on parent for other methods
	parent.set_meta("vbox", vbox)


func _build_description(parent: PanelContainer) -> void:
	var vbox: VBoxContainer = parent.get_meta("vbox")
	var desc := Label.new()
	desc.text = tr("UI_ANALYTICS_CONSENT_DESC")
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", TEXT_COLOR)
	vbox.add_child(desc)


func _build_bullet_list(parent: PanelContainer) -> void:
	var vbox: VBoxContainer = parent.get_meta("vbox")
	var bullets := Label.new()
	var items: PackedStringArray = PackedStringArray([
		"  - " + tr("UI_CONSENT_ITEM_LEVELS"),
		"  - " + tr("UI_CONSENT_ITEM_TOWERS"),
		"  - " + tr("UI_CONSENT_ITEM_SESSION"),
		"  - " + tr("UI_CONSENT_ITEM_DEVICE"),
		"  - " + tr("UI_CONSENT_ITEM_CRASHES"),
	])
	bullets.text = "\n".join(items)
	bullets.add_theme_font_size_override("font_size", 13)
	bullets.add_theme_color_override("font_color", Color8(160, 170, 190))
	vbox.add_child(bullets)

	var note := Label.new()
	note.text = tr("UI_CONSENT_NO_PERSONAL")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 13)
	note.add_theme_color_override("font_color", ACCENT_COLOR)
	vbox.add_child(note)


func _build_privacy_link(parent: PanelContainer) -> void:
	var vbox: VBoxContainer = parent.get_meta("vbox")
	_privacy_btn = Button.new()
	_privacy_btn.text = tr("UI_VIEW_PRIVACY_POLICY")
	_privacy_btn.flat = true
	_privacy_btn.add_theme_font_size_override("font_size", 12)
	_privacy_btn.add_theme_color_override("font_color", ACCENT_COLOR)
	_privacy_btn.pressed.connect(_on_privacy_pressed)
	vbox.add_child(_privacy_btn)


func _build_buttons(parent: PanelContainer) -> void:
	var vbox: VBoxContainer = parent.get_meta("vbox")

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	vbox.add_child(spacer)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox)

	_decline_btn = _make_button(tr("UI_DECLINE"), Color8(80, 40, 40))
	_decline_btn.pressed.connect(_on_decline)
	hbox.add_child(_decline_btn)

	_accept_btn = _make_button(tr("UI_ACCEPT"), Color8(40, 80, 50))
	_accept_btn.pressed.connect(_on_accept)
	hbox.add_child(_accept_btn)


func _make_button(text: String, bg_color: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(160, 40)
	btn.add_theme_font_size_override("font_size", 16)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(8)
	btn.add_theme_stylebox_override("normal", sb)
	var hover := sb.duplicate()
	hover.bg_color = bg_color.lightened(0.15)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	return btn


func _on_accept() -> void:
	SaveManager.settings.analytics_consent = true
	SaveManager.save_settings()
	consent_given.emit(true)
	queue_free()


func _on_decline() -> void:
	SaveManager.settings.analytics_consent = false
	SaveManager.save_settings()
	consent_given.emit(false)
	queue_free()


func _on_privacy_pressed() -> void:
	OS.shell_open("[PRIVACY_POLICY_URL]")
