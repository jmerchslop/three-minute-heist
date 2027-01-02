extends CanvasLayer

## Builds the player vision polygon and draws the blueprint fog hole.

var polygon: PackedVector2Array = PackedVector2Array()
var fog_rect: ColorRect
var shader_mat: ShaderMaterial


func _ready() -> void:
	layer = 6
	fog_rect = ColorRect.new()
	fog_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fog_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shader_mat = ShaderMaterial.new()
	shader_mat.shader = load("res://shaders/fog_hole.gdshader")
	fog_rect.material = shader_mat
	add_child(fog_rect)


func rebuild(player: Node2D, walls: Array) -> void:
	polygon = PackedVector2Array()
	if player == null:
		return
	var origin := player.global_position
	var space := player.get_world_2d().direct_space_state
	var angles: Array[float] = []
	var step := deg_to_rad(HeistConfig.VISION_RAY_STEP_DEG)
	var a := 0.0
	while a < TAU:
		angles.append(fposmod(a, TAU))
		a += step
	for rect in walls:
		var r: Rect2 = rect
		if r.position.x < 0.0 or r.position.y < 0.0:
			continue
		if r.end.x > HeistConfig.VIEW_WIDTH or r.end.y > HeistConfig.VIEW_HEIGHT:
			continue
		for corner in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			if origin.distance_to(corner) > HeistConfig.VISION_RADIUS + 8.0:
				continue
			var base: float = (corner - origin).angle()
			angles.append(fposmod(base - 0.002, TAU))
			angles.append(fposmod(base, TAU))
			angles.append(fposmod(base + 0.002, TAU))
	angles = _dedupe_angles(angles)
	var hits: Array = []
	for ang in angles:
		var dir := Vector2(cos(ang), sin(ang))
		var dest := origin + dir * HeistConfig.VISION_RADIUS
		var hit_pos := dest
		if space != null:
			var query := PhysicsRayQueryParameters2D.create(origin, dest)
			query.collision_mask = 1
			var hit := space.intersect_ray(query)
			if not hit.is_empty():
				hit_pos = hit.position
		hits.append({"angle": ang, "pos": hit_pos})
	hits.sort_custom(func(x, y): return float(x["angle"]) < float(y["angle"]))
	for hit in hits:
		polygon.append(hit["pos"])
	_apply_shader()


func is_in_sight(point: Vector2, origin: Vector2) -> bool:
	if origin.distance_to(point) > HeistConfig.VISION_RADIUS + 1.0:
		return false
	if polygon.size() < 3:
		return origin.distance_to(point) <= HeistConfig.VISION_RADIUS
	return Geometry2D.is_point_in_polygon(point, polygon)


func _dedupe_angles(angles: Array[float]) -> Array[float]:
	var wrapped_angles: Array[float] = []
	for ang in angles:
		wrapped_angles.append(fposmod(ang, TAU))
	wrapped_angles.sort()
	var kept: Array[float] = []
	for wrapped in wrapped_angles:
		if kept.is_empty() or absf(wrapped - kept[kept.size() - 1]) > HeistConfig.VISION_ANGLE_EPSILON:
			kept.append(wrapped)
	if kept.size() >= 2:
		var wrap_gap := (kept[0] + TAU) - kept[kept.size() - 1]
		if wrap_gap <= HeistConfig.VISION_ANGLE_EPSILON:
			kept.remove_at(kept.size() - 1)
	return kept


func _apply_shader() -> void:
	if shader_mat == null:
		return
	var count := polygon.size()
	if count > HeistConfig.MAX_POLY_POINTS:
		push_error("Vision polygon has %d points, over MAX_POLY_POINTS %d" % [count, HeistConfig.MAX_POLY_POINTS])
		count = HeistConfig.MAX_POLY_POINTS
	var packed: Array = []
	for i in count:
		packed.append(polygon[i])
	while packed.size() < HeistConfig.MAX_POLY_POINTS:
		packed.append(Vector2.ZERO)
	shader_mat.set_shader_parameter("poly", packed)
	shader_mat.set_shader_parameter("poly_count", count)
	shader_mat.set_shader_parameter("fog_color", HeistConfig.COLOR_FOG)
	shader_mat.set_shader_parameter("fade_px", HeistConfig.FOG_EDGE_FADE)
