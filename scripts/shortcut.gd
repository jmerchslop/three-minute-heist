extends Node2D

## One fixed criminal shortcut or sabotage point on a job map.

var kind: String = ""
var label: String = ""
var hold_time: float = 1.0
var used: bool = false
var progress: float = 0.0
var scouted: bool = false
var draw_mode: String = "hidden"
var linked_pos: Vector2 = Vector2.ZERO
var door_size: Vector2 = HeistConfig.LATCH_SIZE
var body: StaticBody2D
var shape: CollisionShape2D


func setup_latch(pos: Vector2) -> void:
	kind = "latch"
	label = "EXIT"
	hold_time = HeistConfig.LATCH_HOLD_TIME
	door_size = HeistConfig.LATCH_SIZE
	global_position = pos
	_spawn_door()
	reset_shortcut()


func setup_breaker(pos: Vector2) -> void:
	kind = "breaker"
	label = ""
	hold_time = HeistConfig.BREAKER_HOLD_TIME
	global_position = pos
	reset_shortcut()


func setup_vent(pos: Vector2, p_label: String, p_linked: Vector2) -> void:
	kind = "vent"
	label = p_label
	hold_time = HeistConfig.VENT_HOLD_TIME
	linked_pos = p_linked
	global_position = pos
	reset_shortcut()


func reset_shortcut() -> void:
	used = false
	progress = 0.0
	scouted = false
	draw_mode = "hidden"
	_set_door_blocking(kind == "latch")
	queue_redraw()


func set_draw_mode(mode: String) -> void:
	draw_mode = mode
	visible = mode != "hidden" or (kind == "latch" and not used)
	queue_redraw()


func mark_used() -> void:
	used = true
	progress = 0.0
	if kind == "latch":
		_set_door_blocking(false)
	queue_redraw()


func is_blocking() -> bool:
	return kind == "latch" and not used


func sprite_texture() -> Texture2D:
	if kind == "latch":
		return ArtPack.LATCH_OPEN if used else ArtPack.LATCH_CLOSED
	if kind == "breaker":
		return ArtPack.BREAKER_USED if used else ArtPack.BREAKER
	if kind == "vent":
		return ArtPack.VENT
	return null


func _spawn_door() -> void:
	body = StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	shape = CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = door_size
	shape.shape = box
	body.add_child(shape)


func _set_door_blocking(blocking: bool) -> void:
	if shape != null:
		shape.disabled = not blocking


func _draw() -> void:
	if kind == "latch" and not used and draw_mode == "hidden":
		_draw_closed_wall()
		return
	if draw_mode == "hidden":
		return
	var fade := 1.0 if draw_mode == "live" else HeistConfig.SCOUTED_OPACITY
	var size := ArtPack.SIZE_LATCH
	if kind == "breaker":
		size = ArtPack.SIZE_BREAKER
	elif kind == "vent":
		size = ArtPack.SIZE_VENT
	ArtPack.draw_centered(self, sprite_texture(), size, 0.0, Color(1, 1, 1, fade))
	if kind == "vent":
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(-18.0, 34.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.78, 0.88, 0.96, fade))
	if progress > 0.0 and not used:
		var ratio := clampf(progress / hold_time, 0.0, 1.0)
		draw_arc(Vector2.ZERO, 28.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 28, Color(0.95, 0.82, 0.25, fade), 3.0)


func _draw_closed_wall() -> void:
	draw_rect(Rect2(-door_size.x * 0.5, -door_size.y * 0.5, door_size.x, door_size.y), HeistConfig.COLOR_WALL)
	draw_rect(Rect2(-door_size.x * 0.5, -door_size.y * 0.5, door_size.x, door_size.y), HeistConfig.COLOR_BLUEPRINT_WALL, false, 2.0)
