extends Node2D

## Stairwell drawn with the Pack 2 up or down sprite.

var direction: String = "up"
var draw_mode: String = "hidden"
var scouted: bool = false


func setup(p_dir: String, pos: Vector2) -> void:
	direction = p_dir
	global_position = pos
	scouted = false
	draw_mode = "hidden"
	queue_redraw()


func set_draw_mode(mode: String) -> void:
	draw_mode = mode
	visible = mode != "hidden"
	queue_redraw()


func sprite_texture() -> Texture2D:
	return ArtPack.STAIRS_UP if direction == "up" else ArtPack.STAIRS_DOWN


func _draw() -> void:
	if draw_mode == "hidden":
		return
	var fade := 1.0 if draw_mode == "live" else HeistConfig.SCOUTED_OPACITY
	ArtPack.draw_centered(self, sprite_texture(), ArtPack.SIZE_STAIRS, 0.0, Color(1, 1, 1, fade))
