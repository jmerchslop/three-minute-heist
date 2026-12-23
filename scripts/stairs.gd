extends Node2D

## Placeholder stairwell: navy pad, teal steps, amber UP or DOWN arrow.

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


func _draw() -> void:
	if draw_mode == "hidden":
		return
	var fade := 1.0 if draw_mode == "live" else HeistConfig.SCOUTED_OPACITY
	var base := HeistConfig.COLOR_STAIR_BASE
	base.a = fade
	var ink := HeistConfig.COLOR_STAIR_INK
	ink.a = fade
	var step := HeistConfig.COLOR_STAIR_STEP
	step.a = fade
	var amber := HeistConfig.COLOR_STAIR_ARROW
	amber.a = fade
	draw_rect(Rect2(-32.0, -32.0, 64.0, 64.0), base)
	draw_rect(Rect2(-32.0, -32.0, 64.0, 64.0), ink, false, 2.5)
	for i in 6:
		var y := -22.0 + float(i) * 8.0
		draw_line(Vector2(-22.0, y), Vector2(22.0, y), step, 2.0)
	var tip := Vector2(0.0, -10.0) if direction == "up" else Vector2(0.0, 10.0)
	var tail := Vector2(0.0, 8.0) if direction == "up" else Vector2(0.0, -8.0)
	draw_line(tail, tip, amber, 3.0)
	draw_line(tip, tip + Vector2(-6.0, 6.0 if direction == "up" else -6.0), amber, 3.0)
	draw_line(tip, tip + Vector2(6.0, 6.0 if direction == "up" else -6.0), amber, 3.0)
	var font := ThemeDB.fallback_font
	var label := "UP" if direction == "up" else "DOWN"
	draw_string(font, Vector2(-14.0, 28.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, amber)
