extends CharacterBody2D

## Patrols a fixed waypoint loop and watches with a wall-blocked vision cone.

const HeistConfig = preload("res://scripts/heist_config.gd")

var waypoints: Array[Vector2] = []
var pause_times: Array[float] = []
var face_targets: Array[Vector2] = []
var waypoint_index := 0
var pause_left := 0.0
var facing := Vector2.RIGHT
var alarm_mode := false
var detection_tint := 0.0
var is_watch_guard := false
var watch_pause := 0.0
var watch_safe_pos := Vector2.ZERO


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	motion_mode = MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(HeistConfig.GUARD_RADIUS * 2.0, HeistConfig.GUARD_RADIUS * 2.0)
	shape.shape = rect
	add_child(shape)


func setup(p_waypoints: Array[Vector2], p_pause_times: Array[float], p_face_targets: Array[Vector2], watch_guard: bool, watch_safe: Vector2) -> void:
	waypoints = p_waypoints
	pause_times = p_pause_times
	face_targets = p_face_targets
	is_watch_guard = watch_guard
	watch_safe_pos = watch_safe
	watch_pause = HeistConfig.GUARD_WATCH_PAUSE if watch_guard else 0.0
	reset_guard()


func reset_guard() -> void:
	waypoint_index = 0
	pause_left = 0.0
	alarm_mode = false
	detection_tint = 0.0
	if waypoints.size() > 0:
		global_position = waypoints[0]
		if waypoints.size() > 1:
			facing = (waypoints[1] - waypoints[0]).normalized()
	queue_redraw()


func current_speed() -> float:
	return HeistConfig.GUARD_ALARM_SPEED if alarm_mode else HeistConfig.GUARD_SPEED


func tick_patrol(delta: float) -> void:
	if waypoints.is_empty():
		return

	if pause_left > 0.0:
		pause_left = maxf(0.0, pause_left - delta)
		_apply_pause_facing()
		velocity = Vector2.ZERO
		move_and_slide()
		queue_redraw()
		return

	var target: Vector2 = waypoints[waypoint_index]
	var to_target := target - global_position
	if to_target.length() <= 4.0:
		global_position = target
		pause_left = pause_times[waypoint_index]
		_apply_pause_facing()
		waypoint_index = (waypoint_index + 1) % waypoints.size()
		velocity = Vector2.ZERO
		move_and_slide()
		queue_redraw()
		return

	facing = to_target.normalized()
	velocity = facing * current_speed()
	move_and_slide()
	queue_redraw()


func _apply_pause_facing() -> void:
	if waypoint_index < 0:
		return
	# After arriving we already advanced the index, so look at the waypoint we just reached.
	var reached := (waypoint_index - 1 + waypoints.size()) % waypoints.size()
	if reached < face_targets.size() and face_targets[reached] != Vector2.ZERO:
		var look := face_targets[reached] - global_position
		if look.length() > 0.1:
			facing = look.normalized()


func can_see_point(point: Vector2) -> bool:
	var to_point := point - global_position
	var distance := to_point.length()
	if distance > HeistConfig.VISION_CONE_LENGTH or distance < 0.001:
		return distance < 0.001
	var half_angle := deg_to_rad(HeistConfig.VISION_CONE_DEGREES * 0.5)
	var angle := absf(facing.angle_to(to_point))
	if angle > half_angle:
		return false
	return _has_line_of_sight(point)


func _has_line_of_sight(point: Vector2) -> bool:
	var space := get_world_2d().direct_space_state
	if space == null:
		return false
	var query := PhysicsRayQueryParameters2D.create(global_position, point)
	query.collision_mask = 1
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	return hit.is_empty()


func set_detection_tint(value: float) -> void:
	detection_tint = clampf(value, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	_draw_cone()
	var body := Rect2(-HeistConfig.GUARD_RADIUS, -HeistConfig.GUARD_RADIUS, HeistConfig.GUARD_RADIUS * 2.0, HeistConfig.GUARD_RADIUS * 2.0)
	draw_rect(body, HeistConfig.COLOR_GUARD)
	draw_rect(body, Color(0.20, 0.02, 0.03), false, 2.0)
	var notch := facing.normalized() * (HeistConfig.GUARD_RADIUS + 6.0)
	draw_line(Vector2.ZERO, notch, Color(0.95, 0.75, 0.55), 3.0)


func _draw_cone() -> void:
	var color := HeistConfig.COLOR_CONE_YELLOW
	if detection_tint > 0.66:
		color = HeistConfig.COLOR_CONE_RED
	elif detection_tint > 0.33:
		color = HeistConfig.COLOR_CONE_ORANGE
	var half := deg_to_rad(HeistConfig.VISION_CONE_DEGREES * 0.5)
	var base := facing.angle()
	var points := PackedVector2Array()
	points.append(Vector2.ZERO)
	var steps := 14
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var angle := base - half + (half * 2.0) * t
		points.append(Vector2.from_angle(angle) * HeistConfig.VISION_CONE_LENGTH)
	draw_colored_polygon(points, color)
