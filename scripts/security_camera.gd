extends Node2D

## Wall camera that sweeps a vision cone back and forth.

var center_dir: Vector2 = Vector2.DOWN
var facing: Vector2 = Vector2.DOWN
var watch_pos: Vector2 = Vector2.ZERO
var sweep_offset: float = 0.0
var sweep_dir: float = 1.0
var pause_left: float = 0.0
var disabled_left: float = 0.0
var alarm_mode: bool = false
var detecting: bool = false
var frozen: bool = false
var calm_cone: bool = false
var scouted: bool = false
var show_cone: bool = true
var muted: bool = false
var breaker_off: bool = false


func setup(pos: Vector2, p_center_dir: Vector2, p_watch_pos: Vector2) -> void:
	global_position = pos
	center_dir = p_center_dir.normalized()
	watch_pos = p_watch_pos
	reset_camera()


func reset_camera() -> void:
	sweep_offset = -HeistConfig.CAMERA_SWEEP_DEGREES
	sweep_dir = 1.0
	pause_left = HeistConfig.CAMERA_END_PAUSE
	disabled_left = 0.0
	alarm_mode = false
	detecting = false
	scouted = false
	show_cone = true
	muted = false
	breaker_off = false
	_update_facing()
	queue_redraw()


func set_alarm_mode(enabled: bool) -> void:
	alarm_mode = enabled
	queue_redraw()


func set_detecting(value: bool) -> void:
	detecting = value
	queue_redraw()


func disable_for(seconds: float) -> void:
	disabled_left = seconds
	detecting = false
	queue_redraw()


func is_disabled() -> bool:
	return breaker_off or disabled_left > 0.0


func set_breaker_off(value: bool) -> void:
	breaker_off = value
	if breaker_off:
		detecting = false
	queue_redraw()


func tick_camera(delta: float) -> void:
	if breaker_off:
		detecting = false
		queue_redraw()
		return
	if disabled_left > 0.0:
		disabled_left = maxf(0.0, disabled_left - delta)
		queue_redraw()
		return
	if frozen:
		queue_redraw()
		return

	var speed_mult := HeistConfig.CAMERA_ALARM_SPEED_MULT if alarm_mode else 1.0
	if pause_left > 0.0:
		pause_left = maxf(0.0, pause_left - delta * speed_mult)
		_update_facing()
		queue_redraw()
		return

	var sweep_speed := (HeistConfig.CAMERA_SWEEP_DEGREES * 2.0) / HeistConfig.CAMERA_SWEEP_TIME
	sweep_offset += sweep_dir * sweep_speed * speed_mult * delta
	if sweep_offset >= HeistConfig.CAMERA_SWEEP_DEGREES:
		sweep_offset = HeistConfig.CAMERA_SWEEP_DEGREES
		sweep_dir = -1.0
		pause_left = HeistConfig.CAMERA_END_PAUSE
	elif sweep_offset <= -HeistConfig.CAMERA_SWEEP_DEGREES:
		sweep_offset = -HeistConfig.CAMERA_SWEEP_DEGREES
		sweep_dir = 1.0
		pause_left = HeistConfig.CAMERA_END_PAUSE
	_update_facing()
	queue_redraw()


func can_see(target: Node2D) -> bool:
	if target == null or is_disabled():
		return false
	return Vision.can_see(
		self,
		facing,
		target.global_position,
		HeistConfig.CAMERA_CONE_DEGREES,
		HeistConfig.CAMERA_CONE_LENGTH
	)


func _update_facing() -> void:
	facing = center_dir.rotated(deg_to_rad(sweep_offset))


func sprite_texture() -> Texture2D:
	return ArtPack.CAMERA


func _draw() -> void:
	if show_cone and not is_disabled():
		_draw_cone()
	var tint := Color.WHITE
	if is_disabled():
		tint = Color(0.45, 0.45, 0.45)
	if muted:
		tint.a = HeistConfig.SCOUTED_OPACITY
		tint = tint.lerp(Color(0.55, 0.62, 0.72, tint.a), 0.35)
	ArtPack.draw_centered(self, ArtPack.CAMERA, ArtPack.SIZE_CAMERA, facing.angle(), tint)
	if is_disabled():
		var light := Color(0.55, 0.12, 0.12, HeistConfig.SCOUTED_OPACITY if muted else 1.0)
		draw_circle(facing.normalized() * 10.0, 3.0, light)


func _draw_cone() -> void:
	var length := HeistConfig.CAMERA_CONE_LENGTH
	var half_angle := deg_to_rad(HeistConfig.CAMERA_CONE_DEGREES * 0.5)
	var base_angle := facing.angle()
	var points := PackedVector2Array()
	points.append(Vector2.ZERO)
	var steps := 10
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var angle := base_angle - half_angle + (half_angle * 2.0) * t
		var tip := Vector2(cos(angle), sin(angle)) * length
		points.append(Vector2(cos(angle), sin(angle)) * _ray_length(tip))
	draw_colored_polygon(points, _cone_color())


func set_calm_cone(value: bool) -> void:
	if calm_cone == value:
		return
	calm_cone = value
	queue_redraw()


func _cone_color() -> Color:
	var color := HeistConfig.COLOR_CAMERA_CONE
	if alarm_mode:
		color = HeistConfig.COLOR_CAMERA_ALARM
	elif detecting:
		color = HeistConfig.COLOR_CAMERA_DETECT
	if calm_cone:
		color.a *= HeistConfig.CONE_CALM_ALPHA
	return color


func _ray_length(local_tip: Vector2) -> float:
	var space := get_world_2d().direct_space_state
	if space == null:
		return local_tip.length()
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + local_tip)
	query.collision_mask = 1
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return local_tip.length()
	return global_position.distance_to(hit.position)
