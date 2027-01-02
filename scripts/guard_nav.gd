class_name GuardNav
extends RefCounted

## Shared AStarGrid2D for one floor. Guards use it to walk around walls.

const CELL := 16.0
const MARGIN := 2.0
const CLEARANCE := HeistConfig.GUARD_RADIUS + MARGIN

var grid: AStarGrid2D
var blockers: Array[Rect2] = []
var cols: int = 80
var rows: int = 45
var pending: bool = false
var pending_walls: Array = []
var pending_latch: Variant = null


func request_rebuild(wall_rects: Array, latch_rect: Variant = null) -> void:
	pending_walls = wall_rects.duplicate()
	pending_latch = latch_rect
	pending = true


func ensure_built() -> void:
	if pending or grid == null:
		pending = false
		build(pending_walls, pending_latch)


func build(wall_rects: Array, latch_rect: Variant = null) -> void:
	blockers.clear()
	for rect in wall_rects:
		blockers.append(rect)
	if latch_rect is Rect2:
		blockers.append(latch_rect)

	cols = int(HeistConfig.VIEW_WIDTH / CELL)
	rows = int(HeistConfig.VIEW_HEIGHT / CELL)
	grid = AStarGrid2D.new()
	grid.region = Rect2i(0, 0, cols, rows)
	grid.cell_size = Vector2(CELL, CELL)
	grid.offset = Vector2(CELL * 0.5, CELL * 0.5)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for y in rows:
		for x in cols:
			var id := Vector2i(x, y)
			grid.set_point_solid(id, not body_fits(grid.get_point_position(id)))


func body_fits(pos: Vector2, radius: float = CLEARANCE) -> bool:
	for rect in blockers:
		if _circle_hits_rect(pos, radius, rect):
			return false
	return true


func body_overlaps_wall(pos: Vector2) -> bool:
	ensure_built()
	return not body_fits(pos, HeistConfig.GUARD_RADIUS)


func segment_clear(from_pos: Vector2, to_pos: Vector2) -> bool:
	ensure_built()
	var distance := from_pos.distance_to(to_pos)
	if distance <= 0.001:
		return body_fits(from_pos)
	var steps := maxi(1, int(ceil(distance / 4.0)))
	for i in range(steps + 1):
		var point := from_pos.lerp(to_pos, float(i) / float(steps))
		if not body_fits(point):
			return false
	return true


func closest_fit(target: Vector2) -> Vector2:
	ensure_built()
	if body_fits(target):
		return target
	var best := target
	var best_d := INF
	var found := false
	for radius in range(4, 97, 4):
		for step in 16:
			var angle := TAU * float(step) / 16.0
			var candidate := target + Vector2(cos(angle), sin(angle)) * float(radius)
			if not body_fits(candidate):
				continue
			var dist := candidate.distance_to(target)
			if dist < best_d:
				best_d = dist
				best = candidate
				found = true
		if found:
			return best
	var cell := nearest_open_cell(target)
	if cell.x >= 0:
		return grid.get_point_position(cell)
	return target


func path_between(from_pos: Vector2, to_pos: Vector2) -> PackedVector2Array:
	ensure_built()
	var result := PackedVector2Array()
	if grid == null:
		return result
	var start := nearest_open_cell(from_pos)
	var goal := nearest_open_cell(to_pos)
	if start.x < 0 or goal.x < 0:
		return result
	var raw: PackedVector2Array = grid.get_point_path(start, goal)
	for point in raw:
		if body_fits(point):
			result.append(point)
	if result.is_empty() or result[result.size() - 1].distance_to(to_pos) > 1.0:
		if body_fits(to_pos):
			result.append(to_pos)
	return _clean_path(from_pos, result)


func nearest_open_cell(pos: Vector2) -> Vector2i:
	ensure_built()
	if grid == null:
		return Vector2i(-1, -1)
	var start := _cell_of(pos)
	if _cell_open(start):
		return start
	for radius in range(1, 12):
		for y in range(start.y - radius, start.y + radius + 1):
			for x in range(start.x - radius, start.x + radius + 1):
				var id := Vector2i(x, y)
				if _cell_open(id):
					return id
	return Vector2i(-1, -1)


func _clean_path(from_pos: Vector2, raw: PackedVector2Array) -> PackedVector2Array:
	var cleaned := PackedVector2Array()
	var prev := from_pos
	for point in raw:
		if cleaned.size() > 0 and prev.distance_to(point) < 1.0:
			continue
		if cleaned.size() > 0 and not segment_clear(prev, point):
			var mid := closest_fit((prev + point) * 0.5)
			if body_fits(mid) and segment_clear(prev, mid) and segment_clear(mid, point):
				cleaned.append(mid)
				prev = mid
			else:
				continue
		cleaned.append(point)
		prev = point
	return cleaned


func _cell_of(pos: Vector2) -> Vector2i:
	var x := clampi(int(floor(pos.x / CELL)), 0, cols - 1)
	var y := clampi(int(floor(pos.y / CELL)), 0, rows - 1)
	return Vector2i(x, y)


func _cell_open(id: Vector2i) -> bool:
	if grid == null:
		return false
	if id.x < 0 or id.y < 0 or id.x >= cols or id.y >= rows:
		return false
	return not grid.is_point_solid(id)


func _circle_hits_rect(center: Vector2, radius: float, rect: Rect2) -> bool:
	var closest := Vector2(
		clampf(center.x, rect.position.x, rect.end.x),
		clampf(center.y, rect.position.y, rect.end.y)
	)
	return center.distance_to(closest) < radius
