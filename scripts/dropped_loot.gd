extends Node2D

## A dropped greed-carry bundle the player can pick back up.

var item: Dictionary = {}
var scouted: bool = false
var draw_mode: String = "hidden"
var pulse_time: float = 0.0


func setup(p_pos: Vector2, p_item: Dictionary) -> void:
	global_position = p_pos
	item = p_item.duplicate()
	scouted = false
	draw_mode = "hidden"
	queue_redraw()


func tick_drop(delta: float) -> void:
	pulse_time += delta
	if draw_mode == "live":
		queue_redraw()


func set_draw_mode(mode: String) -> void:
	draw_mode = mode
	visible = mode != "hidden"
	queue_redraw()


func _draw() -> void:
	if draw_mode == "hidden":
		return
	var fade := 1.0 if draw_mode == "live" else HeistConfig.SCOUTED_OPACITY
	var gold := HeistConfig.COLOR_OVERLOAD
	gold.a = fade
	var outline := Color(0.12, 0.08, 0.02, fade)
	draw_rect(Rect2(-8.0, -8.0, 16.0, 16.0), gold)
	draw_rect(Rect2(-8.0, -8.0, 16.0, 16.0), outline, false, 1.5)
	if draw_mode == "live":
		var pulse := 0.45 + 0.40 * absf(sin(pulse_time * 5.0))
		draw_arc(Vector2.ZERO, 14.0, 0.0, TAU, 24, Color(0.98, 0.84, 0.22, pulse), 2.0)
