extends Node2D

## Ground effect zone — matches C++ ZoneComp

var damage_per_sec: float = 0.0
var zone_radius: float = 35.0
var duration: float = 3.0
var dmg_cat: int = Enums.DamageCategory.NONE
var zone_color: Color = Color(1, 1, 1, 0.3)
var catalyze: bool = false
var armor_shred: float = 0.0

func setup(dmg: float, radius: float, dur: float, cat: int, col: Color) -> void:
	damage_per_sec = dmg
	zone_radius = radius
	duration = dur
	dmg_cat = cat
	zone_color = col

func _draw() -> void:
	var alpha := clampf(duration / 3.0, 0.1, 1.0) * zone_color.a
	var col := Color(zone_color, alpha)
	draw_circle(Vector2.ZERO, zone_radius, col)

func _process(_dt: float) -> void:
	queue_redraw()
