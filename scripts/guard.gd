extends CharacterBody2D

## Patrols a fixed waypoint loop and watches with a vision cone.

var waypoints: Array = []
var waypoint_index: int = 0
var pause_left: float = 0.0
var facing: Vector2 = Vector2.DOWN
var alarm_mode: bool = false
var frozen: bool = false
var watch_safe_pos: Vector2 = Vector2.ZERO
var current_pause_duration: float = HeistConfig.GUARD_WAYPOINT_PAUSE
var detection_tint: float = 0.0
var player_ref: Node2D = null
var patrol_speed: float = HeistConfig.GUARD_SPEED
var calm_cone: bool = false
var investigate_pos: Vector2 = Vector2.ZERO
var investigate_left: float = 0.0
var investigating: bool = false


func setup(patrol: Array, p_watch_safe: Vector2, p_patrol_speed: float = HeistConfig.GUARD_SPEED) -> void:
	waypoints = patrol
	watch_safe_pos = p_watch_safe
	patrol_speed = p_patrol_speed
	collision_layer = 4
	collision_mask = 1
	motion_mode = MOTION_MODE_FLOATING
	if get_child_count() == 0:
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = HeistConfig.GUARD_RADIUS
		shape.shape = circle
		add_child(shape)
	reset_guard()


func reset_guard() -> void:
	waypoint_index = 0
	pause_left = 0.0
	alarm_mode = false
	facing = Vector2.DOWN
	if waypoints.size() > 0:
		global_position = waypoints[0]["pos"]
	velocity = Vector2.ZERO
	investigating = false
	investigate_left = 0.0
	queue_redraw()


func set_alarm_mode(enabled: bool) -> void:
	alarm_mode = enabled


func set_detection_tint(value: float) -> void:
	detection_tint = value
	queue_redraw()


func current_speed() -> float:
	if alarm_mode:
		return patrol_speed * HeistConfig.GUARD_ALARM_SPEED_MULT
	return patrol_speed


func investigate(pos: Vector2) -> void:
	investigating = true
	investigate_pos = pos
	investigate_left = 0.0


func tick_patrol(delta: float) -> void:
	if frozen or waypoints.is_empty():
		velocity = Vector2.ZERO
		queue_redraw()
		return
	if investigating:
		_tick_investigate(delta)
		return

	if pause_left > 0.0:
		pause_left = maxf(0.0, pause_left - delta)
		var wp: Dictionary = waypoints[waypoint_index]
		if bool(wp.get("watch", false)):
			var to_safe := watch_safe_pos - global_position
			if to_safe.length() > 0.0:
				facing = to_safe.normalized()
		velocity = Vector2.ZERO
		move_and_slide()
		queue_redraw()
		return

	var target_index := (waypoint_index + 1) % waypoints.size()
	var target: Vector2 = waypoints[target_index]["pos"]
	var to_target := target - global_position
	var distance := to_target.length()
	var speed := current_speed()
	if distance <= maxf(2.0, speed * delta):
		global_position = target
		waypoint_index = target_index
		var arrived: Dictionary = waypoints[waypoint_index]
		current_pause_duration = float(arrived.get("pause", HeistConfig.GUARD_WAYPOINT_PAUSE))
		pause_left = current_pause_duration
		if bool(arrived.get("watch", false)):
			var look := watch_safe_pos - global_position
			if look.length() > 0.0:
				facing = look.normalized()
		velocity = Vector2.ZERO
	else:
		facing = to_target.normalized()
		velocity = facing * speed
	move_and_slide()
	queue_redraw()


func _tick_investigate(delta: float) -> void:
	var to_target := investigate_pos - global_position
	if investigate_left <= 0.0 and to_target.length() > 8.0:
		facing = to_target.normalized()
		velocity = facing * current_speed()
		move_and_slide()
		queue_redraw()
		return
	if investigate_left <= 0.0:
		investigate_left = HeistConfig.GUARD_INVESTIGATE_TIME
	investigate_left = maxf(0.0, investigate_left - delta)
	facing = Vector2.RIGHT.rotated((HeistConfig.GUARD_INVESTIGATE_TIME - investigate_left) * 2.4)
	velocity = Vector2.ZERO
	move_and_slide()
	queue_redraw()
	if investigate_left <= 0.0:
		investigating = false


func can_see(target: Node2D) -> bool:
	if target == null:
		return false
	var to_target := target.global_position - global_position
	var distance := to_target.length()
	if distance > HeistConfig.VISION_CONE_LENGTH:
		return false
	return Vision.can_see(
		self,
		facing,
		target.global_position,
		HeistConfig.VISION_CONE_DEGREES,
		HeistConfig.VISION_CONE_LENGTH
	)


func _has_line_of_sight(target_pos: Vector2) -> bool:
	var space := get_world_2d().direct_space_state
	if space == null:
		return false
	var query := PhysicsRayQueryParameters2D.create(global_position, target_pos)
	query.collision_mask = 1
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	return hit.is_empty()


func set_calm_cone(value: bool) -> void:
	if calm_cone == value:
		return
	calm_cone = value
	queue_redraw()


func cone_color() -> Color:
	var color := HeistConfig.COLOR_CONE_YELLOW
	if detection_tint > 0.66:
		color = HeistConfig.COLOR_CONE_RED
	elif detection_tint > 0.33:
		color = HeistConfig.COLOR_CONE_ORANGE
	if calm_cone:
		color.a *= HeistConfig.CONE_CALM_ALPHA
	return color


func sprite_texture() -> Texture2D:
	return ArtPack.GUARD


func _draw() -> void:
	_draw_cone()
	ArtPack.draw_centered(self, ArtPack.GUARD, ArtPack.SIZE_GUARD, facing.angle())


func _draw_cone() -> void:
	var length := HeistConfig.VISION_CONE_LENGTH
	var half_angle := deg_to_rad(HeistConfig.VISION_CONE_DEGREES * 0.5)
	var base_angle := facing.angle()
	var points := PackedVector2Array()
	points.append(Vector2.ZERO)
	var steps := 12
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var angle := base_angle - half_angle + (half_angle * 2.0) * t
		var tip := Vector2(cos(angle), sin(angle)) * length
		# Shorten the drawn cone when a wall is in the way so the player can read it.
		var blocked_length := _ray_length(tip)
		points.append(Vector2(cos(angle), sin(angle)) * blocked_length)
	draw_colored_polygon(points, cone_color())


func _ray_length(local_tip: Vector2) -> float:
	var space := get_world_2d().direct_space_state
	if space == null:
		return local_tip.length()
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + local_tip)
	query.collision_mask = 1
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return local_tip.length()
	return global_position.distance_to(hit.position)
