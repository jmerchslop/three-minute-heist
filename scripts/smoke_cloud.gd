extends Node2D

## Translucent smoke that blocks guard and camera vision.

var radius: float = HeistConfig.SMOKE_RADIUS
var life_left: float = HeistConfig.SMOKE_DURATION
var fade_left: float = HeistConfig.SMOKE_FADE_TIME
var fade_in_left: float = HeistConfig.SMOKE_FADE_IN_TIME
var blocking: bool = true


func setup(pos: Vector2) -> void:
	global_position = pos
	add_to_group("smoke_clouds")
	queue_redraw()


func tick_cloud(delta: float) -> void:
	if fade_in_left > 0.0:
		fade_in_left = maxf(0.0, fade_in_left - delta)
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
	var alpha := 1.0
	if fade_in_left > 0.0:
		alpha = 1.0 - (fade_in_left / HeistConfig.SMOKE_FADE_IN_TIME)
	if not blocking:
		alpha = fade_left / HeistConfig.SMOKE_FADE_TIME
	ArtPack.draw_centered(self, ArtPack.SMOKE_CLOUD, ArtPack.SIZE_SMOKE, 0.0, Color(1.0, 1.0, 1.0, alpha))
