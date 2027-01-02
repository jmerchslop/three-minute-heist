class_name Vision
extends RefCounted

## Shared sight check for guards and cameras, including walls and smoke.


static func can_see(
	watcher: Node2D,
	facing: Vector2,
	target_pos: Vector2,
	cone_degrees: float,
	cone_length: float
) -> bool:
	if watcher == null:
		return false
	var to_target := target_pos - watcher.global_position
	var distance := to_target.length()
	if distance > cone_length:
		return false
	if distance > 0.001:
		var half_angle := deg_to_rad(cone_degrees * 0.5)
		if absf(facing.angle_to(to_target)) > half_angle:
			return false
	if _smoke_blocks(watcher, target_pos):
		return false
	return has_line_of_sight(watcher, target_pos)


static func has_line_of_sight(watcher: Node2D, target_pos: Vector2) -> bool:
	var space := watcher.get_world_2d().direct_space_state
	if space == null:
		return false
	var query := PhysicsRayQueryParameters2D.create(watcher.global_position, target_pos)
	query.collision_mask = 1
	if watcher is CollisionObject2D:
		query.exclude = [watcher.get_rid()]
	var hit := space.intersect_ray(query)
	return hit.is_empty()


static func _smoke_blocks(watcher: Node2D, target_pos: Vector2) -> bool:
	var tree := watcher.get_tree()
	if tree == null:
		return false
	for cloud in tree.get_nodes_in_group("smoke_clouds"):
		if cloud == null or not cloud.has_method("blocks_vision"):
			continue
		if not cloud.blocks_vision():
			continue
		if cloud.covers_point(target_pos):
			return true
		if cloud.intersects_segment(watcher.global_position, target_pos):
			return true
	return false
