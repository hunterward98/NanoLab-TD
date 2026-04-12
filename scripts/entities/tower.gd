extends Node2D

## Tower entity — matches C++ TowerComp + TowerBuffState

var tower_type: int = Enums.TowerType.HALOGEN_LAMP
var tier: int = 0
var grid_x: int = 0
var grid_y: int = 0
var attack_timer: float = 0.0
var current_target: Node2D = null
var direction_angle: float = 0.0
var active: bool = true
var disable_timer: float = 0.0  ## Set by TOXIC_DEATH, counts down to re-enable

# Buff state
var fire_rate_mult: float = 1.0
var damage_mult: float = 1.0
var buff_timer: float = 0.0
var drain_reduction: float = 0.0
var drain_reduce_timer: float = 0.0
var fire_rate_debuff: float = 0.0
var fire_rate_debuff_timer: float = 0.0
var range_debuff: float = 0.0  ## Flat range reduction from enemy auras
var range_debuff_timer: float = 0.0

# Capacitor Bank
var ability_cooldown: float = 0.0
var ability_active: bool = false
var ability_timer: float = 0.0

# Sprite
var _sprite: AnimatedSprite2D = null
var _rotation_sprite: Sprite2D = null  ## For DIRECTIONAL towers with pre-rendered rotations
var _last_rotation_dir: String = ""  ## Track current rotation to avoid redundant texture swaps

func _ready() -> void:
	_setup_sprite()

func on_upgrade() -> void:
	attack_timer = 0.0
	current_target = null
	_setup_sprite()

func _setup_sprite() -> void:
	if _sprite:
		_sprite.queue_free()
		_sprite = null
	if _rotation_sprite:
		_rotation_sprite.queue_free()
		_rotation_sprite = null
	_last_rotation_dir = ""

	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = SpriteLoader.get_tower_frames(tower_type, tier)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2(0.5, 0.5)
	add_child(_sprite)
	if _sprite.sprite_frames.has_animation("idle"):
		_sprite.play("idle")

	# Set up rotation sprite for DIRECTIONAL towers
	var tdef: TowerDef = GameData.get_tower_tier_def(tower_type, tier)
	if tdef.mechanic == Enums.TowerMechanic.DIRECTIONAL:
		_setup_rotation_sprite()


func _setup_rotation_sprite() -> void:
	"""Create a hidden rotation sprite for directional towers."""
	var tex: Texture2D = SpriteLoader.get_tower_rotation_texture(
		tower_type, tier, "south")
	if tex == null:
		return  # No rotation sprites available, fall back to line indicator
	_rotation_sprite = Sprite2D.new()
	_rotation_sprite.texture = tex
	_rotation_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rotation_sprite.scale = Vector2(0.5, 0.5)
	_rotation_sprite.visible = false
	add_child(_rotation_sprite)

func play_attack_animation() -> void:
	if _sprite and _sprite.sprite_frames.has_animation("attack"):
		_sprite.play("attack")
		# Return to idle after attack finishes
		if not _sprite.animation_finished.is_connected(_on_attack_finished):
			_sprite.animation_finished.connect(_on_attack_finished, CONNECT_ONE_SHOT)

func _on_attack_finished() -> void:
	if _sprite and _sprite.sprite_frames.has_animation("idle"):
		_sprite.play("idle")

func _draw() -> void:
	var tdef: TowerDef = GameData.get_tower_tier_def(tower_type, tier)
	var size := GameState.TOWER_VISUAL_SIZE

	# Dim sprite when inactive
	if _sprite:
		_sprite.modulate.a = 0.4 if not active else 1.0

	# Direction indicator for DIRECTIONAL towers
	if tdef.mechanic == Enums.TowerMechanic.DIRECTIONAL:
		if _rotation_sprite:
			# Use pre-rendered rotation sprite instead of line
			var tex: Texture2D = SpriteLoader.get_nearest_rotation_texture(
				tower_type, tier, direction_angle)
			if tex and tex != _rotation_sprite.texture:
				_rotation_sprite.texture = tex
			if tex:
				_rotation_sprite.visible = active
				_sprite.visible = false
			else:
				_rotation_sprite.visible = false
				_sprite.visible = true
				# Fallback: draw direction line
				var dir := Vector2(cos(direction_angle), sin(direction_angle))
				draw_line(Vector2.ZERO, dir * (size * 0.6), Color.WHITE, 2.0)
		else:
			# No rotation sprites, use line indicator
			var dir := Vector2(cos(direction_angle), sin(direction_angle))
			draw_line(Vector2.ZERO, dir * (size * 0.6), Color.WHITE, 2.0)

	# Inactive X overlay
	if not active:
		draw_line(Vector2(-size / 4.0, -size / 4.0), Vector2(size / 4.0, size / 4.0), Color(1, 0.2, 0.2), 2.0)
		draw_line(Vector2(size / 4.0, -size / 4.0), Vector2(-size / 4.0, size / 4.0), Color(1, 0.2, 0.2), 2.0)

func _process(_dt: float) -> void:
	queue_redraw()
