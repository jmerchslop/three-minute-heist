extends Node2D

## Draws the building, walls, and loot clues. Walls are solid StaticBody2D nodes.

var wall_rects: Array[Rect2] = []
var lens_active: bool = false
var lens_time: float = 0.0


func _ready() -> void:
	wall_rects = _build_wall_rects()
	_spawn_walls()
	queue_redraw()


func get_wall_rects() -> Array[Rect2]:
	return wall_rects


func set_lens_active(active: bool) -> void:
	lens_active = active
	queue_redraw()


func tick_lens(delta: float) -> void:
	if not lens_active:
		return
	lens_time += delta
	queue_redraw()


func lens_targets() -> Array[Vector2]:
	return [
		HeistConfig.HIGH_TIER_WATCH_POS,
		HeistConfig.HIGH_TIER_DUST_POS,
		HeistConfig.MAIN_SAFE_POS,
	]


func _build_wall_rects() -> Array[Rect2]:
	var t := HeistConfig.WALL_THICKNESS
	var left := HeistConfig.BUILDING_LEFT
	var top := HeistConfig.BUILDING_TOP
	var right := HeistConfig.BUILDING_RIGHT
	var bottom := HeistConfig.BUILDING_BOTTOM
	var door := HeistConfig.DOOR_WIDTH
	var rects: Array[Rect2] = []

	# Outer walls. Bottom wall has a gap for the entrance.
	rects.append(Rect2(left, top, right - left, t))
	rects.append(Rect2(left, top, t, bottom - top))
	rects.append(Rect2(right - t, top, t, bottom - top))
	var entrance_left := HeistConfig.VAN_CENTER.x - HeistConfig.VAN_ZONE_SIZE.x * 0.5
	var entrance_right := HeistConfig.VAN_CENTER.x + HeistConfig.VAN_ZONE_SIZE.x * 0.5
	rects.append(Rect2(left, bottom - t, entrance_left - left, t))
	rects.append(Rect2(entrance_right, bottom - t, right - entrance_right, t))

	# Keep the player on screen.
	rects.append(Rect2(-t, -t, HeistConfig.VIEW_WIDTH + t * 2.0, t))
	rects.append(Rect2(-t, HeistConfig.VIEW_HEIGHT, HeistConfig.VIEW_WIDTH + t * 2.0, t))
	rects.append(Rect2(-t, 0.0, t, HeistConfig.VIEW_HEIGHT))
	rects.append(Rect2(HeistConfig.VIEW_WIDTH, 0.0, t, HeistConfig.VIEW_HEIGHT))

	# Interior horizontal walls with doorways.
	_add_horizontal_with_doors(rects, 232.0, [240.0, 640.0, 1040.0], door, t, left, right)
	_add_horizontal_with_doors(rects, 416.0, [240.0, 540.0, 740.0, 1040.0], door, t, left, right)

	# Interior vertical walls with doorways.
	_add_vertical_with_doors(rects, 440.0, [140.0, 324.0], door, t, top, 416.0)
	_add_vertical_with_doors(rects, 840.0, [140.0, 324.0], door, t, top, 416.0)
	# Bottom divider stops short of the entrance so the foyer stays open.
	rects.append(Rect2(640.0 - t * 0.5, 416.0, t, 104.0))

	return rects


func _add_horizontal_with_doors(
	rects: Array[Rect2],
	y: float,
	door_centers: Array,
	door_width: float,
	thickness: float,
	x0: float,
	x1: float
) -> void:
	var cursor := x0
	var sorted_doors: Array = door_centers.duplicate()
	sorted_doors.sort()
	for center in sorted_doors:
		var door_left: float = float(center) - door_width * 0.5
		var door_right: float = float(center) + door_width * 0.5
		if door_left > cursor:
			rects.append(Rect2(cursor, y, door_left - cursor, thickness))
		cursor = door_right
	if cursor < x1:
		rects.append(Rect2(cursor, y, x1 - cursor, thickness))


func _add_vertical_with_doors(
	rects: Array[Rect2],
	x: float,
	door_centers: Array,
	door_width: float,
	thickness: float,
	y0: float,
	y1: float
) -> void:
	var cursor := y0
	var sorted_doors: Array = door_centers.duplicate()
	sorted_doors.sort()
	var wall_x := x - thickness * 0.5
	for center in sorted_doors:
		var door_top: float = float(center) - door_width * 0.5
		var door_bottom: float = float(center) + door_width * 0.5
		if door_top > cursor:
			rects.append(Rect2(wall_x, cursor, thickness, door_top - cursor))
		cursor = door_bottom
	if cursor < y1:
		rects.append(Rect2(wall_x, cursor, thickness, y1 - cursor))


func _spawn_walls() -> void:
	for i in wall_rects.size():
		var rect: Rect2 = wall_rects[i]
		var body := StaticBody2D.new()
		body.name = "Wall%d" % i
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = rect.position + rect.size * 0.5
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		body.add_child(shape)
		add_child(body)


func _draw() -> void:
	draw_rect(Rect2(0.0, 0.0, HeistConfig.VIEW_WIDTH, HeistConfig.VIEW_HEIGHT), HeistConfig.COLOR_OUTSIDE)
	var floor_rect := Rect2(
		HeistConfig.BUILDING_LEFT,
		HeistConfig.BUILDING_TOP,
		HeistConfig.BUILDING_RIGHT - HeistConfig.BUILDING_LEFT,
		HeistConfig.BUILDING_BOTTOM - HeistConfig.BUILDING_TOP
	)
	draw_rect(floor_rect, HeistConfig.COLOR_FLOOR)

	_draw_cable_trail()
	_draw_gold_dust()
	_draw_junction_box()
	_draw_lens_rings()

	for rect in wall_rects:
		# Skip the off-screen bounds so the picture stays clean.
		if rect.position.x < 0.0 or rect.position.y < 0.0:
			continue
		if rect.end.x > HeistConfig.VIEW_WIDTH or rect.end.y > HeistConfig.VIEW_HEIGHT:
			continue
		draw_rect(rect, HeistConfig.COLOR_WALL)
		draw_rect(rect, HeistConfig.COLOR_WALL_OUTLINE, false, 3.0)


func _draw_cable_trail() -> void:
	var path: Array[Vector2] = HeistConfig.CABLE_PATH
	for i in range(path.size() - 1):
		var a: Vector2 = path[i]
		var b: Vector2 = path[i + 1]
		draw_line(a, b, HeistConfig.COLOR_CABLE, 4.0)
		_draw_dashes(a, b)


func _draw_dashes(a: Vector2, b: Vector2) -> void:
	var delta := b - a
	var length := delta.length()
	if length <= 0.0:
		return
	var dir := delta / length
	var step := 14.0
	var dash := 7.0
	var traveled := 0.0
	while traveled < length:
		var start := a + dir * traveled
		var end := a + dir * minf(traveled + dash, length)
		draw_line(start, end, HeistConfig.COLOR_CABLE_DASH, 2.0)
		traveled += step


func _draw_junction_box() -> void:
	var p := HeistConfig.JUNCTION_BOX_POS
	draw_rect(Rect2(p.x - 8.0, p.y - 8.0, 16.0, 16.0), HeistConfig.COLOR_JUNCTION)
	draw_rect(Rect2(p.x - 8.0, p.y - 8.0, 16.0, 16.0), Color(0.9, 0.8, 0.2), false, 2.0)


func _draw_gold_dust() -> void:
	var origin := HeistConfig.GOLD_DUST_POS
	var flecks := [
		Vector2(-10.0, -4.0),
		Vector2(-4.0, 3.0),
		Vector2(2.0, -6.0),
		Vector2(8.0, 2.0),
		Vector2(12.0, -2.0),
		Vector2(-1.0, 8.0),
		Vector2(6.0, 7.0),
	]
	for fleck in flecks:
		draw_circle(origin + fleck, 2.2, HeistConfig.COLOR_GOLD)
	draw_line(origin + Vector2(-14.0, 10.0), origin + Vector2(-2.0, 14.0), HeistConfig.COLOR_SCUFF, 2.0)
	draw_line(origin + Vector2(0.0, 12.0), origin + Vector2(14.0, 9.0), HeistConfig.COLOR_SCUFF, 2.0)
	draw_line(origin + Vector2(-8.0, 16.0), origin + Vector2(6.0, 18.0), HeistConfig.COLOR_SCUFF, 2.0)


func _draw_lens_rings() -> void:
	if not lens_active:
		return
	var pulse := 0.28 + 0.22 * absf(sin(lens_time * 2.2))
	var color := HeistConfig.COLOR_LENS_RING
	color.a = pulse
	for target in lens_targets():
		draw_arc(target, HeistConfig.LENS_RING_RADIUS, 0.0, TAU, 36, color, 2.0)
