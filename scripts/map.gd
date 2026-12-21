extends Node2D

## Builds the hand-made building: floor, solid walls, doorways, and loot clues.

const HeistConfig = preload("res://scripts/heist_config.gd")

var wall_rects: Array[Rect2] = []
var cable_points: PackedVector2Array = PackedVector2Array()
var gold_dust_center: Vector2 = HeistConfig.GOLD_DUST_POS
var watch_post_pos: Vector2 = HeistConfig.WATCH_POST_POS
var junction_pos: Vector2 = HeistConfig.JUNCTION_BOX_POS
var wired_safe_pos: Vector2 = HeistConfig.WIRED_SAFE_POS


func _ready() -> void:
	_build_cable()
	_build_walls()
	queue_redraw()


func _build_cable() -> void:
	cable_points = PackedVector2Array([
		HeistConfig.JUNCTION_BOX_POS,
		Vector2(545.0, 175.0),
		HeistConfig.WIRED_SAFE_POS,
	])


func _build_walls() -> void:
	var t := HeistConfig.WALL_THICKNESS
	var it := HeistConfig.INTERIOR_WALL_THICKNESS
	var left := HeistConfig.BLDG_LEFT
	var top := HeistConfig.BLDG_TOP
	var right := HeistConfig.BLDG_RIGHT
	var bottom := HeistConfig.BLDG_BOTTOM
	var x1 := HeistConfig.SPLIT_X1
	var x2 := HeistConfig.SPLIT_X2
	var y1 := HeistConfig.SPLIT_Y1
	var y2 := HeistConfig.SPLIT_Y2
	var door := HeistConfig.DOOR_WIDTH

	# Outer walls. South wall has the entrance gap.
	_add_wall(Rect2(left, top, right - left, t))
	_add_wall(Rect2(left, top, t, bottom - top))
	_add_wall(Rect2(right - t, top, t, bottom - top))
	_add_wall(Rect2(left, bottom - t, HeistConfig.ENTRANCE_LEFT - left, t))
	_add_wall(Rect2(HeistConfig.ENTRANCE_RIGHT, bottom - t, right - HeistConfig.ENTRANCE_RIGHT, t))

	# Vertical split between left rooms and middle rooms, with two doorways.
	_add_split_vertical(x1, top + t, y2, it, [155.0, 348.0], door)
	# Vertical split between middle rooms and right rooms, with two doorways.
	_add_split_vertical(x2, top + t, y2, it, [155.0, 348.0], door)
	# Horizontal split between top rooms and middle rooms, with three doorways.
	_add_split_horizontal(y1, left + t, right - t, it, [318.0, 640.0, 942.0], door)
	# Horizontal split between middle rooms and the lobby, with three doorways.
	_add_split_horizontal(y2, left + t, right - t, it, [318.0, 640.0, 942.0], door)


func _add_split_vertical(x: float, y0: float, y1: float, thickness: float, door_centers: Array, door: float) -> void:
	var cursor := y0
	var half := door * 0.5
	var sorted := door_centers.duplicate()
	sorted.sort()
	for center in sorted:
		var door_top: float = float(center) - half
		if door_top > cursor:
			_add_wall(Rect2(x - thickness * 0.5, cursor, thickness, door_top - cursor))
		cursor = float(center) + half
	if y1 > cursor:
		_add_wall(Rect2(x - thickness * 0.5, cursor, thickness, y1 - cursor))


func _add_split_horizontal(y: float, x0: float, x1: float, thickness: float, door_centers: Array, door: float) -> void:
	var cursor := x0
	var half := door * 0.5
	var sorted := door_centers.duplicate()
	sorted.sort()
	for center in sorted:
		var door_left: float = float(center) - half
		if door_left > cursor:
			_add_wall(Rect2(cursor, y - thickness * 0.5, door_left - cursor, thickness))
		cursor = float(center) + half
	if x1 > cursor:
		_add_wall(Rect2(cursor, y - thickness * 0.5, x1 - cursor, thickness))


func _add_wall(rect: Rect2) -> void:
	wall_rects.append(rect)
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = rect.position + rect.size * 0.5
	var shape := CollisionShape2D.new()
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = rect.size
	shape.shape = rect_shape
	body.add_child(shape)
	add_child(body)


func cable_ends_at_wired_safe() -> bool:
	if cable_points.is_empty():
		return false
	return cable_points[cable_points.size() - 1].distance_to(wired_safe_pos) <= 1.0


func gold_dust_in_front_of(safe_pos: Vector2) -> bool:
	return gold_dust_center.distance_to(safe_pos) <= 50.0 and gold_dust_center.y > safe_pos.y


func _draw() -> void:
	# Outside ground and building floor.
	draw_rect(Rect2(0, 0, HeistConfig.WINDOW_WIDTH, HeistConfig.WINDOW_HEIGHT), HeistConfig.COLOR_OUTSIDE)
	var floor_rect := Rect2(
		HeistConfig.BLDG_LEFT + HeistConfig.WALL_THICKNESS,
		HeistConfig.BLDG_TOP + HeistConfig.WALL_THICKNESS,
		HeistConfig.BLDG_RIGHT - HeistConfig.BLDG_LEFT - HeistConfig.WALL_THICKNESS * 2.0,
		HeistConfig.BLDG_BOTTOM - HeistConfig.BLDG_TOP - HeistConfig.WALL_THICKNESS * 2.0
	)
	draw_rect(floor_rect, HeistConfig.COLOR_FLOOR)

	_draw_clues()

	for rect in wall_rects:
		draw_rect(rect, HeistConfig.COLOR_WALL)
		draw_rect(rect, HeistConfig.COLOR_WALL_EDGE, false, 2.0)


func _draw_clues() -> void:
	# Junction box.
	var jb := Rect2(junction_pos - Vector2(10, 8), Vector2(20, 16))
	draw_rect(jb, Color(0.25, 0.25, 0.28))
	draw_rect(jb, Color(0.9, 0.8, 0.2), false, 2.0)

	# Yellow cable with black dashes, ending at the wired safe.
	if cable_points.size() >= 2:
		draw_polyline(cable_points, HeistConfig.COLOR_CABLE, 3.0)
		_draw_cable_dashes()

	# Gold flecks and scuff marks in front of the gold-clue high-tier safe.
	var flecks := [
		Vector2(-10, -4), Vector2(-4, 3), Vector2(3, -2), Vector2(9, 4),
		Vector2(-7, 8), Vector2(6, 9), Vector2(0, 1), Vector2(12, -1),
	]
	for offset in flecks:
		draw_circle(gold_dust_center + offset, 2.2, HeistConfig.COLOR_GOLD)
	draw_line(gold_dust_center + Vector2(-14, 12), gold_dust_center + Vector2(-2, 16), HeistConfig.COLOR_SCUFF, 2.0)
	draw_line(gold_dust_center + Vector2(2, 13), gold_dust_center + Vector2(16, 11), HeistConfig.COLOR_SCUFF, 2.0)
	draw_line(gold_dust_center + Vector2(-8, 18), gold_dust_center + Vector2(8, 20), HeistConfig.COLOR_SCUFF, 2.0)


func _draw_cable_dashes() -> void:
	for i in range(cable_points.size() - 1):
		var a: Vector2 = cable_points[i]
		var b: Vector2 = cable_points[i + 1]
		var length := a.distance_to(b)
		var dir := (b - a).normalized()
		var traveled := 0.0
		while traveled < length:
			var dash_end := minf(traveled + 8.0, length)
			draw_line(a + dir * traveled, a + dir * dash_end, HeistConfig.COLOR_CABLE_DASH, 3.0)
			traveled += 16.0
