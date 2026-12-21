extends Area2D

## Getaway van and the green escape zone outside the entrance.

const HeistConfig = preload("res://scripts/heist_config.gd")


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	var zone := HeistConfig.VAN_ZONE
	position = zone.position + zone.size * 0.5
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = zone.size
	shape.shape = rect
	add_child(shape)
	queue_redraw()


func contains_point(point: Vector2) -> bool:
	return HeistConfig.VAN_ZONE.has_point(point)


func _draw() -> void:
	var zone := HeistConfig.VAN_ZONE
	var local_zone := Rect2(-zone.size * 0.5, zone.size)
	draw_rect(local_zone, Color(0.20, 0.55, 0.25, 0.25))
	draw_rect(local_zone, HeistConfig.COLOR_VAN_ZONE, false, 2.0)
	var van_rect := Rect2(-40, -22, 80, 44)
	draw_rect(van_rect, HeistConfig.COLOR_VAN)
	draw_rect(van_rect, Color(0.08, 0.28, 0.12), false, 2.0)
	draw_rect(Rect2(-28, -14, 22, 16), Color(0.55, 0.80, 0.90))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(-16, 8), "VAN", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.05, 0.15, 0.08))
