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
var nav: GuardNav = null
var path: PackedVector2Array = PackedVector2Array()
var path_goal: Vector2 = Vector2.ZERO
var path_index: int = 0
var stuck_time: float = 0.0
var stuck_rebuilt: bool = false
var last_move_pos: Vector2 = Vector2.ZERO
var base_indices: Array[int] = []
var base_cursor: int = 0
var watch_index: int = -1
var anchor_cursor: int = 0
var side_trip: String = ""
var skip_watch_walk: bool = false
var suspicious: bool = false
var suspicion_return: bool = false
var show_question: bool = false
var last_seen: Vector2 = Vector2.ZERO
var sight_time: float = 0.0
var saw_player: bool = false
var suspicion_cooldown: float = 0.0
var look_duration: float = HeistConfig.GUARD_INVESTIGATE_TIME
var return_stop: Vector2 = Vector2.ZERO
var anchor_ready: bool = false


func setup(patrol: Array, p_watch_safe: Vector2, p_patrol_speed: float = HeistConfig.GUARD_SPEED) -> void:
	waypoints = patrol
	watch_safe_pos = p_watch_safe
	patrol_speed = p_patrol_speed
	_rebuild_base_loop()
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
	base_cursor = 0
	side_trip = ""
	suspicious = false
	suspicion_return = false
	show_question = false
	sight_time = 0.0
	saw_player = false
	suspicion_cooldown = 0.0
	clear_path()
	stuck_time = 0.0
	stuck_rebuilt = false
	last_move_pos = global_position
	_nudge_out_of_walls()
	queue_redraw()


func _nudge_out_of_walls() -> void:
	if nav == null or nav.pending:
		return
	if nav.body_overlaps_wall(global_position):
		global_position = nav.closest_fit(global_position)


func set_alarm_mode(enabled: bool) -> void:
	alarm_mode = enabled


func set_detection_tint(value: float) -> void:
	detection_tint = value
	queue_redraw()


func current_speed() -> float:
	if suspicious and not investigating:
		return patrol_speed * 1.15
	if alarm_mode:
		return patrol_speed * HeistConfig.GUARD_ALARM_SPEED_MULT
	return patrol_speed


func investigate(pos: Vector2) -> void:
	investigating = true
	investigate_pos = pos
	investigate_left = 0.0
	look_duration = HeistConfig.GUARD_INVESTIGATE_TIME
	suspicious = false
	show_question = false
	clear_path()
	stuck_time = 0.0
	stuck_rebuilt = false


func begin_suspicion(pos: Vector2) -> void:
	if investigating and not suspicious:
		return
	suspicious = true
	suspicion_return = false
	show_question = true
	investigating = true
	investigate_pos = pos
	last_seen = pos
	investigate_left = 0.0
	look_duration = 2.5
	pause_left = 0.0
	clear_path()
	stuck_time = 0.0
	stuck_rebuilt = false
	queue_redraw()


func update_last_seen(pos: Vector2) -> void:
	last_seen = pos
	if suspicious and not suspicion_return:
		investigate_pos = pos
		investigate_left = 0.0
		clear_path()


func clear_suspicion() -> void:
	suspicious = false
	suspicion_return = false
	show_question = false
	if investigating and look_duration < HeistConfig.GUARD_INVESTIGATE_TIME:
		investigating = false
		investigate_left = 0.0
	suspicion_cooldown = 3.0
	queue_redraw()


func choose_anchor() -> void:
	anchor_cursor = 0
	skip_watch_walk = false
	anchor_ready = nav != null
	if watch_index < 0 or base_indices.is_empty():
		return
	var watch_pos: Vector2 = waypoints[watch_index]["pos"]
	var best := 0
	var best_len := INF
	for i in base_indices.size():
		var stop: Vector2 = waypoints[base_indices[i]]["pos"]
		var length := stop.distance_to(watch_pos)
		if nav != null:
			var path: PackedVector2Array = nav.path_between(stop, watch_pos)
			if path.size() > 0:
				length = stop.distance_to(path[0])
				for p in range(1, path.size()):
					length += path[p - 1].distance_to(path[p])
				length += path[path.size() - 1].distance_to(watch_pos)
		if length < best_len:
			best_len = length
			best = i
	anchor_cursor = best
	skip_watch_walk = watch_pos.distance_to(waypoints[base_indices[anchor_cursor]]["pos"]) <= 24.0


func _rebuild_base_loop() -> void:
	base_indices.clear()
	watch_index = -1
	for i in waypoints.size():
		if bool(waypoints[i].get("watch", false)):
			watch_index = i
		else:
			base_indices.append(i)
	base_cursor = 0
	choose_anchor()


func set_nav(next_nav: GuardNav) -> void:
	nav = next_nav
	clear_path()
	_nudge_out_of_walls()


func clear_path() -> void:
	path = PackedVector2Array()
	path_goal = Vector2.ZERO
	path_index = 0


func tick_patrol(delta: float) -> void:
	if suspicion_cooldown > 0.0:
		suspicion_cooldown = maxf(0.0, suspicion_cooldown - delta)
	if nav != null and not frozen:
		nav.ensure_built()
		_nudge_out_of_walls()
		if watch_index >= 0 and not anchor_ready:
			choose_anchor()
	if frozen or waypoints.is_empty():
		velocity = Vector2.ZERO
		stuck_time = 0.0
		queue_redraw()
		return
	if investigating:
		_tick_investigate(delta)
		return
	if side_trip != "":
		_tick_side_trip(delta)
		return

	if pause_left > 0.0:
		pause_left = maxf(0.0, pause_left - delta)
		var wp: Dictionary = waypoints[waypoint_index]
		if bool(wp.get("watch", false)):
			var to_safe := watch_safe_pos - global_position
			if to_safe.length() > 0.0:
				facing = to_safe.normalized()
		velocity = Vector2.ZERO
		stuck_time = 0.0
		last_move_pos = global_position
		move_and_slide()
		queue_redraw()
		if pause_left <= 0.0:
			_finish_base_pause()
		return

	var target_index := _next_base_waypoint()
	var target: Vector2 = waypoints[target_index]["pos"]
	if _has_arrived(target, current_speed() * delta):
		_arrive_at_waypoint(target_index)
	else:
		_walk_toward(target, delta)
		_check_stuck(delta, true)
	move_and_slide()
	queue_redraw()


func _tick_investigate(delta: float) -> void:
	if suspicious and suspicion_return:
		_tick_return(delta)
		return
	var stand := _stand_point(investigate_pos)
	var arrive := 8.0 if _can_stand(investigate_pos) else 12.0
	if investigate_left <= 0.0 and global_position.distance_to(stand) > arrive:
		_walk_toward(investigate_pos, delta)
		_check_stuck(delta, false)
		move_and_slide()
		queue_redraw()
		return
	if investigate_left <= 0.0:
		investigate_left = look_duration
		clear_path()
		stuck_time = 0.0
		stuck_rebuilt = false
	investigate_left = maxf(0.0, investigate_left - delta)
	facing = Vector2.RIGHT.rotated((look_duration - investigate_left) * 2.4)
	velocity = Vector2.ZERO
	move_and_slide()
	queue_redraw()
	if investigate_left <= 0.0:
		if suspicious:
			show_question = false
			suspicion_return = true
			return_stop = _nearest_base_stop()
			clear_path()
		else:
			investigating = false


func _tick_return(delta: float) -> void:
	if _has_arrived(return_stop, current_speed() * delta):
		_resume_from_nearest()
		move_and_slide()
		queue_redraw()
		return
	_walk_toward(return_stop, delta)
	_check_stuck(delta, false)
	move_and_slide()
	queue_redraw()


func _tick_side_trip(delta: float) -> void:
	if pause_left > 0.0:
		pause_left = maxf(0.0, pause_left - delta)
		var to_safe := watch_safe_pos - global_position
		if to_safe.length() > 0.0:
			facing = to_safe.normalized()
		velocity = Vector2.ZERO
		move_and_slide()
		queue_redraw()
		if pause_left <= 0.0:
			waypoint_index = base_indices[anchor_cursor]
			side_trip = "returning" if not skip_watch_walk else ""
			if skip_watch_walk:
				base_cursor = anchor_cursor
		return
	var goal: Vector2 = waypoints[watch_index]["pos"]
	if side_trip == "returning":
		goal = waypoints[base_indices[anchor_cursor]]["pos"]
	if _has_arrived(goal, current_speed() * delta):
		if side_trip == "to_watch":
			if _can_stand(goal):
				global_position = goal
			waypoint_index = watch_index
			pause_left = HeistConfig.GUARD_WATCH_PAUSE
			side_trip = "watching"
			var look := watch_safe_pos - global_position
			if look.length() > 0.0:
				facing = look.normalized()
			clear_path()
		else:
			side_trip = ""
			base_cursor = anchor_cursor
			waypoint_index = base_indices[anchor_cursor]
			clear_path()
		velocity = Vector2.ZERO
		move_and_slide()
		queue_redraw()
		return
	_walk_toward(goal, delta)
	_check_stuck(delta, false)
	move_and_slide()
	queue_redraw()


func _finish_base_pause() -> void:
	if watch_index < 0 or base_cursor != anchor_cursor or side_trip != "":
		return
	if skip_watch_walk:
		waypoint_index = watch_index
		pause_left = HeistConfig.GUARD_WATCH_PAUSE
		side_trip = "watching"
		var look := watch_safe_pos - global_position
		if look.length() > 0.0:
			facing = look.normalized()
	else:
		side_trip = "to_watch"
		clear_path()


func _next_base_waypoint() -> int:
	if base_indices.is_empty():
		return waypoint_index
	var next_cursor := (base_cursor + 1) % base_indices.size()
	return base_indices[next_cursor]


func _nearest_base_stop() -> Vector2:
	var best: Vector2 = waypoints[base_indices[0]]["pos"]
	var best_d := INF
	for index in base_indices:
		var pos: Vector2 = waypoints[index]["pos"]
		var dist := global_position.distance_to(pos)
		if dist < best_d:
			best_d = dist
			best = pos
	return best


func _resume_from_nearest() -> void:
	var best := 0
	var best_d := INF
	for i in base_indices.size():
		var dist := global_position.distance_to(waypoints[base_indices[i]]["pos"])
		if dist < best_d:
			best_d = dist
			best = i
	base_cursor = best
	waypoint_index = base_indices[best]
	suspicious = false
	suspicion_return = false
	show_question = false
	investigating = false
	suspicion_cooldown = 3.0
	side_trip = ""
	clear_path()


func _arrive_at_waypoint(target_index: int) -> void:
	var target: Vector2 = waypoints[target_index]["pos"]
	if _can_stand(target):
		global_position = target
	waypoint_index = target_index
	for i in base_indices.size():
		if base_indices[i] == target_index:
			base_cursor = i
	var arrived: Dictionary = waypoints[waypoint_index]
	current_pause_duration = float(arrived.get("pause", HeistConfig.GUARD_WAYPOINT_PAUSE))
	pause_left = current_pause_duration
	if bool(arrived.get("watch", false)):
		var look := watch_safe_pos - global_position
		if look.length() > 0.0:
			facing = look.normalized()
	velocity = Vector2.ZERO
	clear_path()
	stuck_time = 0.0
	stuck_rebuilt = false


func _has_arrived(target: Vector2, step: float) -> bool:
	if _can_stand(target):
		return global_position.distance_to(target) <= maxf(2.0, step)
	var stand := _stand_point(target)
	if global_position.distance_to(stand) <= maxf(2.0, step):
		return true
	return path_index >= path.size() and path.size() > 0 and global_position.distance_to(stand) <= 12.0


func _walk_toward(goal: Vector2, delta: float) -> void:
	var stand := _stand_point(goal)
	var next := stand
	if nav != null and not nav.segment_clear(global_position, stand):
		_ensure_path(stand)
		next = _next_path_point(stand)
	var to_next := next - global_position
	if to_next.length() <= 0.001:
		velocity = Vector2.ZERO
		return
	facing = to_next.normalized()
	velocity = facing * current_speed()


func _ensure_path(stand: Vector2) -> void:
	if nav == null:
		return
	if path.size() > 0 and path_goal.distance_to(stand) <= 1.0:
		return
	path = nav.path_between(global_position, stand)
	path_goal = stand
	path_index = 0
	_skip_reached_points()


func _next_path_point(stand: Vector2) -> Vector2:
	if path.is_empty():
		return stand
	_skip_reached_points()
	var farthest := path_index
	for i in range(path_index, path.size()):
		if nav != null and nav.segment_clear(global_position, path[i]):
			farthest = i
		else:
			break
	path_index = farthest
	if path_index < path.size():
		return path[path_index]
	return stand


func _skip_reached_points() -> void:
	while path_index < path.size() and global_position.distance_to(path[path_index]) <= 6.0:
		path_index += 1


func _check_stuck(delta: float, patrol: bool) -> void:
	if global_position.distance_to(last_move_pos) > 1.0:
		stuck_time = 0.0
		stuck_rebuilt = false
		last_move_pos = global_position
		return
	stuck_time += delta
	if stuck_time < 2.0:
		return
	if not stuck_rebuilt:
		clear_path()
		stuck_rebuilt = true
		stuck_time = 0.0
		return
	stuck_time = 0.0
	stuck_rebuilt = false
	clear_path()
	if patrol and not base_indices.is_empty():
		base_cursor = (base_cursor + 1) % base_indices.size()
		waypoint_index = base_indices[base_cursor]
	elif side_trip != "":
		side_trip = ""
		waypoint_index = base_indices[anchor_cursor] if not base_indices.is_empty() else waypoint_index
	elif investigating:
		investigating = false
		investigate_left = 0.0
		if suspicious:
			clear_suspicion()


func _stand_point(goal: Vector2) -> Vector2:
	if nav == null or nav.body_fits(goal):
		return goal
	return nav.closest_fit(goal)


func _can_stand(goal: Vector2) -> bool:
	return nav == null or nav.body_fits(goal)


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
	if show_question:
		var font := ThemeDB.fallback_font
		draw_string(font, Vector2(-5.0, -26.0), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.86, 0.2))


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
