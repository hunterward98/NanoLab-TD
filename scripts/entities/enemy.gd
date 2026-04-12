extends Node2D

## Enemy entity — matches C++ ECS components: EnemyComp, Health, PathFollower, StatusEffects, etc.

var enemy_type: int = Enums.EnemyType.RHINOVIRUS
var path_index: int = 0
var waypoint_index: int = 1
var distance_traveled: float = 0.0

# Health
var current_hp: float = 0.0
var max_hp: float = 0.0
var armor: float = 0.0
var shield: float = 0.0
var shield_max: float = 0.0

# Status effects (Dictionary for flexibility)
var status: Dictionary = {}

# Ability state
var ability_timer: float = 0.0
var ability_timer2: float = 0.0
var mutated: bool = false
var shielded: bool = false
var last_hp_milestone: float = 0.0
var distance_milestone: float = 0.0
var phase: int = 0
var vulnerable: bool = false
var vulnerable_timer: float = 0.0

# Shadow
var shadow_hop_phase: float = 0.0
var shadow_scale: float = 1.0

# Sprite
var _sprite: AnimatedSprite2D = null

func setup(type: int, p_path_index: int, start_pos: Vector2) -> void:
	enemy_type = type
	path_index = p_path_index
	waypoint_index = 1
	distance_traveled = 0.0
	position = start_pos

	var edef: EnemyDef = GameData.get_enemy_def(type)
	current_hp = edef.hp
	max_hp = edef.hp
	armor = edef.armor
	shield = 0.0
	shield_max = 0.0
	last_hp_milestone = edef.hp

	# Biofilm Colony starts with shield
	if type == Enums.EnemyType.BIOFILM_COLONY:
		shield = 400.0
		shield_max = 400.0

	_clear_status()
	_setup_sprite()

func _clear_status() -> void:
	status = {
		"slow_percent": 0.0, "slow_timer": 0.0,
		"dot_damage": 0.0, "dot_timer": 0.0, "dot_category": Enums.DamageCategory.NONE,
		"mark_bonus": 0.0, "mark_timer": 0.0,
		"sterilized": false, "sterilize_timer": 0.0,
		"catalyzed": false, "catalyze_timer": 0.0,
		"frozen": false, "freeze_timer": 0.0,
		"silenced": false, "silence_timer": 0.0,
		"armor_reduction": 0.0, "armor_reduce_timer": 0.0,
	}

func _setup_sprite() -> void:
	if _sprite:
		_sprite.queue_free()
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = SpriteLoader.get_enemy_frames(enemy_type)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2(0.5, 0.5)
	add_child(_sprite)
	if _sprite.sprite_frames.has_animation("move"):
		_sprite.play("move")

func play_death_animation() -> void:
	if _sprite and _sprite.sprite_frames.has_animation("death"):
		_sprite.play("death")

func _draw() -> void:
	var size := GameState.ENEMY_VISUAL_SIZE

	# Health bar (only when damaged)
	if current_hp < max_hp and current_hp > 0:
		var bar_w := size
		var bar_h := 3.0
		var bar_y := -size / 2.0 - 5.0
		draw_rect(Rect2(-bar_w / 2.0, bar_y, bar_w, bar_h), Color(0.2, 0.2, 0.2))
		var hp_frac := current_hp / max_hp
		draw_rect(Rect2(-bar_w / 2.0, bar_y, bar_w * hp_frac, bar_h), Color(0.1, 0.8, 0.1))

	# Status indicators
	var ix := -size / 2.0
	var si_sz := 4.0
	if status.get("slow_percent", 0.0) > 0:
		draw_rect(Rect2(ix, -size / 2.0 - 10, si_sz, si_sz), Color(0.31, 0.47, 1.0))
		ix += 6
	if status.get("dot_damage", 0.0) > 0:
		draw_rect(Rect2(ix, -size / 2.0 - 10, si_sz, si_sz), Color(0.78, 0.2, 0.2))
		ix += 6
	if status.get("sterilized", false):
		draw_rect(Rect2(ix, -size / 2.0 - 10, si_sz, si_sz), Color(0.78, 0.78, 1.0))
		ix += 6
	if status.get("frozen", false):
		draw_rect(Rect2(ix, -size / 2.0 - 10, si_sz, si_sz), Color(0.39, 0.86, 1.0))
		ix += 6
	if status.get("mark_bonus", 0.0) > 0:
		draw_rect(Rect2(ix, -size / 2.0 - 10, si_sz, si_sz), Color(1.0, 0.59, 0.78))
		ix += 6
	if status.get("catalyzed", false):
		draw_rect(Rect2(ix, -size / 2.0 - 10, si_sz, si_sz), Color(0.78, 0.39, 0.90))
		ix += 6
	if status.get("silenced", false):
		draw_rect(Rect2(ix, -size / 2.0 - 10, si_sz, si_sz), Color(0.5, 0.5, 0.5))

	# Shield bar (below health bar)
	if shield > 0 and shield_max > 0:
		var bar_w := size
		var bar_h := 2.0
		var bar_y := -size / 2.0 - 2.0
		draw_rect(Rect2(-bar_w / 2.0, bar_y, bar_w, bar_h), Color(0.2, 0.2, 0.2))
		var shield_frac := shield / shield_max
		draw_rect(Rect2(-bar_w / 2.0, bar_y, bar_w * shield_frac, bar_h), Color(0.39, 0.78, 1.0))

func _process(_dt: float) -> void:
	queue_redraw()
