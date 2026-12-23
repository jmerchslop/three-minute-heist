extends Node2D

## Pack 2 code-clue note. Hidden until scouted, then remembered in the fog.

var digit_index: int = 0
var read: bool = false
var scouted: bool = false
var draw_mode: String = "hidden"
var pulse: float = 0.0


func setup(pos: Vector2, p_digit: int) -> void:
	global_position = pos
	digit_index = p_digit
	read = false
	scouted = false
	draw_mode = "hidden"
	queue_redraw()


func set_draw_mode(mode: String) -> void:
	draw_mode = mode
	visible = mode != "hidden"
	queue_redraw()


func tick_clue(delta: float) -> void:
	pulse += delta
	if draw_mode == "live":
		queue_redraw()


func sprite_texture() -> Texture2D:
	return ArtPack.CODE_CLUE_FOUND if read else ArtPack.CODE_CLUE


func _draw() -> void:
	if draw_mode == "hidden":
		return
	var fade := 1.0 if draw_mode == "live" else HeistConfig.SCOUTED_OPACITY
	ArtPack.draw_centered(self, sprite_texture(), ArtPack.SIZE_CODE_CLUE, 0.0, Color(1, 1, 1, fade))
