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
	if player == null or not visible:
		return false
	if contains_point(player.global_position):
		return true
	for body in get_overlapping_bodies():
		if body == player:
			return true
	return false


func sprite_texture() -> Texture2D:
	return ArtPack.GETAWAY_VAN


func _draw() -> void:
	var size := HeistConfig.VAN_ZONE_SIZE
	var rect := Rect2(-size.x * 0.5, -size.y * 0.5, size.x, size.y)
	draw_rect(rect, Color(0.18, 0.55, 0.24, 0.18))
	draw_rect(rect, HeistConfig.COLOR_VAN_ZONE, false, 3.0)
	ArtPack.draw_centered(self, ArtPack.GETAWAY_VAN, ArtPack.SIZE_VAN, ArtPack.VAN_ANGLE)
