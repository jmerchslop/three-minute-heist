extends Node2D

## Translucent smoke that blocks guard and camera vision.

var radius: float = HeistConfig.SMOKE_RADIUS
var life_left: float = HeistConfig.SMOKE_DURATION
var fade_left: float = HeistConfig.SMOKE_FADE_TIME
var blocking: bool = true


func setup(pos: Vector2) -> void:
	global_position = pos
	add_to_group("smoke_clouds")
	queue_redraw()


func tick_cloud(delta: float) -> void:
	if blocking:
		life_left = maxf(0.0, life_left - delta)
		if life_left <= 0.0:
			blocking = false
	else:
		fade_left = maxf(0.0, fade_left - delta)
		if fade_left <= 0.0:
			queue_free()
			return
	queue_redraw()


func blocks_vision() -> bool:
	return blocking


func covers_point(point: Vector2) -> bool:
	return global_position.distance_to(point) <= radius


func intersects_segment(a: Vector2, b: Vector2) -> bool:
	var ab := b - a
	var length_sq := ab.length_squared()
	if length_sq <= 0.0001:
		return covers_point(a)
	var t := clampf((global_position - a).dot(ab) / length_sq, 0.0, 1.0)
	var closest := a + ab * t
	return closest.distance_to(global_position) <= radius


func _draw() -> void:
	var alpha := 0.38
	if not blocking:
		alpha = 0.38 * (fade_left / HeistConfig.SMOKE_FADE_TIME)
	draw_circle(Vector2.ZERO, radius, Color(0.55, 0.57, 0.60, alpha))
	draw_circle(Vector2.ZERO, radius * 0.72, Color(0.70, 0.72, 0.74, alpha * 0.7))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 40, Color(0.40, 0.42, 0.45, alpha + 0.15), 3.0)
