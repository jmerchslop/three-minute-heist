extends Area2D

## Green getaway zone outside the entrance.

func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	monitoring = true
	monitorable = true
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = HeistConfig.VAN_ZONE_SIZE
	shape.shape = box
	add_child(shape)
	global_position = HeistConfig.VAN_CENTER
	queue_redraw()


func contains_point(point: Vector2) -> bool:
	return HeistConfig.VAN_ZONE_RECT.has_point(point)


func player_inside(player: Node2D) -> bool:
	if player == null:
		return false
	if contains_point(player.global_position):
		return true
	for body in get_overlapping_bodies():
		if body == player:
			return true
	return false


func _draw() -> void:
	var size := HeistConfig.VAN_ZONE_SIZE
	var rect := Rect2(-size.x * 0.5, -size.y * 0.5, size.x, size.y)
	draw_rect(rect, Color(0.18, 0.55, 0.24, 0.35))
	draw_rect(rect, HeistConfig.COLOR_VAN_ZONE, false, 3.0)
	draw_rect(Rect2(-28.0, -16.0, 56.0, 32.0), HeistConfig.COLOR_VAN)
	draw_rect(Rect2(-28.0, -16.0, 56.0, 32.0), Color(0.08, 0.28, 0.10), false, 2.0)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(-16.0, 5.0), "VAN", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.05, 0.15, 0.06))
