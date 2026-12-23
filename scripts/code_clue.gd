extends Node2D

## Amber code-clue note. Hidden until scouted, then remembered in the fog.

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


func _draw() -> void:
	if draw_mode == "hidden":
		return
	var fade := 1.0 if draw_mode == "live" else HeistConfig.SCOUTED_OPACITY
	var amber := HeistConfig.COLOR_CLUE
	amber.a = fade
	var glow := 0.35 + 0.25 * absf(sin(pulse * 4.0))
	draw_circle(Vector2.ZERO, 14.0, Color(amber.r, amber.g, amber.b, glow * fade))
	draw_rect(Rect2(-8.0, -10.0, 16.0, 20.0), amber)
	draw_rect(Rect2(-8.0, -10.0, 16.0, 20.0), Color(0.08, 0.06, 0.02, fade), false, 1.5)
	draw_line(Vector2(-4.0, -4.0), Vector2(4.0, -4.0), Color(0.2, 0.12, 0.04, fade), 1.5)
	draw_line(Vector2(-4.0, 0.0), Vector2(4.0, 0.0), Color(0.2, 0.12, 0.04, fade), 1.5)
	if read:
		draw_line(Vector2(-5.0, 4.0), Vector2(-1.0, 8.0), Color(0.2, 0.7, 0.3, fade), 2.0)
		draw_line(Vector2(-1.0, 8.0), Vector2(6.0, 1.0), Color(0.2, 0.7, 0.3, fade), 2.0)
