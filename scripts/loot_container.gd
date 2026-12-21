extends Node2D

## A drawer or safe the player can crack by holding E nearby.

const HeistConfig = preload("res://scripts/heist_config.gd")

enum Kind { DRAWER, DECOY, HIGH_TIER, WIRED }

var container_id := ""
var kind: Kind = Kind.DRAWER
var cash := 0
var slots := 1
var hold_time := 0.6
var wired := false
var opened := false
var crack_progress := 0.0


func setup(p_id: String, p_kind: Kind, p_pos: Vector2) -> void:
	container_id = p_id
	kind = p_kind
	position = p_pos
	match kind:
		Kind.DRAWER:
			cash = HeistConfig.DRAWER_CASH
			slots = HeistConfig.DRAWER_SLOTS
			hold_time = HeistConfig.DRAWER_HOLD
			wired = false
		Kind.DECOY:
			cash = HeistConfig.DECOY_CASH
			slots = HeistConfig.DECOY_SLOTS
			hold_time = HeistConfig.DECOY_HOLD
			wired = false
		Kind.HIGH_TIER:
			cash = HeistConfig.HIGH_TIER_CASH
			slots = HeistConfig.HIGH_TIER_SLOTS
			hold_time = HeistConfig.HIGH_TIER_HOLD
			wired = false
		Kind.WIRED:
			cash = HeistConfig.WIRED_CASH
			slots = HeistConfig.WIRED_SLOTS
			hold_time = HeistConfig.WIRED_HOLD
			wired = true
	queue_redraw()


func reset_container() -> void:
	opened = false
	crack_progress = 0.0
	queue_redraw()


func is_safe_look() -> bool:
	return kind != Kind.DRAWER


func _draw() -> void:
	if kind == Kind.DRAWER:
		_draw_drawer()
	else:
		_draw_safe()
	if crack_progress > 0.0 and not opened:
		_draw_progress_ring()


func _draw_drawer() -> void:
	var color := HeistConfig.COLOR_DRAWER_OPEN if opened else HeistConfig.COLOR_DRAWER
	var rect := Rect2(-16, -10, 32, 20)
	draw_rect(rect, color)
	draw_rect(rect, Color(0.15, 0.10, 0.06), false, 2.0)
	if opened:
		draw_line(Vector2(-16, -10), Vector2(16, -18), Color(0.75, 0.62, 0.40), 2.0)
	else:
		draw_circle(Vector2(0, 0), 2.0, Color(0.85, 0.75, 0.35))


func _draw_safe() -> void:
	var color := HeistConfig.COLOR_SAFE_OPEN if opened else HeistConfig.COLOR_SAFE
	var rect := Rect2(-16, -16, 32, 32)
	draw_rect(rect, color)
	draw_rect(rect, Color(0.18, 0.20, 0.24), false, 2.0)
	draw_circle(Vector2(0, 0), 6.0, Color(0.25, 0.27, 0.30))
	draw_circle(Vector2(0, 0), 3.0, Color(0.75, 0.78, 0.82))
	if opened:
		draw_line(Vector2(-16, -16), Vector2(18, -24), Color(0.80, 0.82, 0.86), 2.0)
	if wired:
		draw_circle(Vector2(12, -12), 3.0, HeistConfig.COLOR_CABLE)


func _draw_progress_ring() -> void:
	var ratio := clampf(crack_progress / hold_time, 0.0, 1.0)
	draw_arc(Vector2.ZERO, 24.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 24, Color(0.95, 0.95, 0.4), 3.0)
