class_name LootContainer
extends Node2D

## A drawer or safe the player can crack by holding E nearby.

enum Kind { DRAWER, DECOY, HIGH_TIER, MAIN_WIRED }

var kind: Kind = Kind.DRAWER
var cash_value: int = 0
var slot_cost: int = 1
var hold_time: float = 0.6
var wired: bool = false
var opened: bool = false
var crack_progress: float = 0.0
var display_name: String = "Drawer"
var show_sprite: bool = true


func setup(p_kind: Kind, p_pos: Vector2, payout_mult: float = 1.0, hold_mult: float = 1.0) -> void:
	kind = p_kind
	position = p_pos
	match kind:
		Kind.DRAWER:
			cash_value = HeistConfig.DRAWER_CASH
			slot_cost = HeistConfig.DRAWER_SLOTS
			hold_time = HeistConfig.DRAWER_HOLD
			wired = false
			display_name = "Drawer"
		Kind.DECOY:
			cash_value = HeistConfig.DECOY_CASH
			slot_cost = HeistConfig.DECOY_SLOTS
			hold_time = HeistConfig.DECOY_HOLD
			wired = false
			display_name = "Safe"
		Kind.HIGH_TIER:
			cash_value = HeistConfig.HIGH_TIER_CASH
			slot_cost = HeistConfig.HIGH_TIER_SLOTS
			hold_time = HeistConfig.HIGH_TIER_HOLD
			wired = false
			display_name = "Safe"
		Kind.MAIN_WIRED:
			cash_value = HeistConfig.MAIN_SAFE_CASH
			slot_cost = HeistConfig.MAIN_SAFE_SLOTS
			hold_time = HeistConfig.MAIN_SAFE_HOLD
			wired = true
			display_name = "Safe"
	cash_value = HeistConfig.round_payout(cash_value, payout_mult)
	hold_time *= hold_mult
	queue_redraw()


func reset_container() -> void:
	opened = false
	crack_progress = 0.0
	queue_redraw()


func is_safe_looking() -> bool:
	return kind != Kind.DRAWER


func sprite_texture() -> Texture2D:
	if kind == Kind.DRAWER:
		return ArtPack.DRAWER_OPEN if opened else ArtPack.DRAWER_CLOSED
	if kind == Kind.MAIN_WIRED:
		return ArtPack.MAIN_SAFE_OPEN if opened else ArtPack.MAIN_SAFE_CLOSED
	return ArtPack.SAFE_OPEN if opened else ArtPack.SAFE_CLOSED


func sprite_size() -> Vector2:
	if kind == Kind.DRAWER:
		return ArtPack.SIZE_DRAWER
	if kind == Kind.MAIN_WIRED:
		return ArtPack.SIZE_MAIN_SAFE
	return ArtPack.SIZE_SAFE


func set_show_sprite(value: bool) -> void:
	if show_sprite == value:
		return
	show_sprite = value
	queue_redraw()


func _draw() -> void:
	if show_sprite:
		ArtPack.draw_centered(self, sprite_texture(), sprite_size())
	elif kind == Kind.DRAWER:
		_draw_drawer_outline()
	else:
		_draw_safe_outline()
	if crack_progress > 0.0 and not opened:
		_draw_progress_ring()


func _draw_drawer_outline() -> void:
	draw_rect(Rect2(-16.0, -10.0, 32.0, 20.0), HeistConfig.COLOR_BLUEPRINT_WALL, false, 2.0)
	if opened:
		draw_line(Vector2(-16.0, -10.0), Vector2(16.0, -18.0), HeistConfig.COLOR_BLUEPRINT_OUTLINE, 2.0)


func _draw_safe_outline() -> void:
	draw_rect(Rect2(-16.0, -16.0, 32.0, 32.0), HeistConfig.COLOR_BLUEPRINT_WALL, false, 2.0)
	if opened:
		draw_line(Vector2(-16.0, -16.0), Vector2(18.0, -26.0), HeistConfig.COLOR_BLUEPRINT_OUTLINE, 2.0)


func _draw_drawer() -> void:
	var color := HeistConfig.COLOR_DRAWER_OPEN if opened else HeistConfig.COLOR_DRAWER
	draw_rect(Rect2(-16.0, -10.0, 32.0, 20.0), color)
	draw_rect(Rect2(-16.0, -10.0, 32.0, 20.0), Color(0.15, 0.08, 0.04), false, 2.0)
	if opened:
		draw_line(Vector2(-16.0, -10.0), Vector2(16.0, -18.0), Color(0.2, 0.12, 0.06), 2.0)
	else:
		draw_circle(Vector2(0.0, 0.0), 2.0, Color(0.85, 0.75, 0.4))


func _draw_safe() -> void:
	var color := HeistConfig.COLOR_SAFE_OPEN if opened else HeistConfig.COLOR_SAFE
	draw_rect(Rect2(-16.0, -16.0, 32.0, 32.0), color)
	draw_rect(Rect2(-16.0, -16.0, 32.0, 32.0), Color(0.18, 0.20, 0.24), false, 2.0)
	draw_circle(Vector2(0.0, 0.0), 6.0, Color(0.25, 0.27, 0.30))
	draw_circle(Vector2(0.0, 0.0), 6.0, Color(0.12, 0.13, 0.15), false, 1.5)
	if opened:
		draw_line(Vector2(-16.0, -16.0), Vector2(18.0, -26.0), Color(0.15, 0.16, 0.18), 2.0)


func _draw_progress_ring() -> void:
	var ratio := clampf(crack_progress / hold_time, 0.0, 1.0)
	var points := 28
	var radius := 24.0
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, points, Color(0.1, 0.1, 0.1, 0.5), 3.0)
	draw_arc(Vector2.ZERO, radius, -PI * 0.5, -PI * 0.5 + TAU * ratio, points, Color(0.95, 0.9, 0.3), 3.0)
