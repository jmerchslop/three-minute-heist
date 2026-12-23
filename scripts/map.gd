extends Node2D

## Draws the current job layout, walls, and loot clues. Walls are solid StaticBody2D nodes.

var wall_rects: Array[Rect2] = []
var lens_active: bool = false
var lens_time: float = 0.0
var layout: Dictionary = {}
var cable_mode: String = "hidden"
var junction_mode: String = "hidden"
var dust_mode: String = "hidden"


func _ready() -> void:
	load_layout(Layouts.corner_bank())


func set_clue_modes(p_cable: String, p_junction: String, p_dust: String) -> void:
	cable_mode = p_cable
	junction_mode = p_junction
	dust_mode = p_dust
	queue_redraw()


func load_layout(p_layout: Dictionary) -> void:
	layout = p_layout
	cable_mode = "hidden"
	junction_mode = "hidden"
	dust_mode = "hidden"
	_clear_walls()
	wall_rects = layout["walls"]
	_spawn_walls()
	queue_redraw()


func get_wall_rects() -> Array[Rect2]:
	return wall_rects


func layout_id() -> String:
	return str(layout.get("id", ""))


func set_lens_active(active: bool) -> void:
	lens_active = active
	queue_redraw()


func tick_lens(delta: float) -> void:
	if not lens_active:
		return
	lens_time += delta
	queue_redraw()


func lens_targets() -> Array[Vector2]:
	if layout.is_empty():
		return [
			HeistConfig.HIGH_TIER_WATCH_POS,
			HeistConfig.HIGH_TIER_DUST_POS,
			HeistConfig.MAIN_SAFE_POS,
		]
	return [
		layout["high_watch"],
		layout["high_dust"],
		layout["main_safe"],
	]


func _clear_walls() -> void:
	for child in get_children():
		if str(child.name).begins_with("Wall"):
			child.queue_free()
			remove_child(child)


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

	_draw_restricted_zones()
	_draw_cable_trail()
	_draw_gold_dust()
	_draw_junction_box()
	# Lens rings are drawn above the fog by Main.

	for rect in wall_rects:
		if rect.position.x < 0.0 or rect.position.y < 0.0:
			continue
		if rect.end.x > HeistConfig.VIEW_WIDTH or rect.end.y > HeistConfig.VIEW_HEIGHT:
			continue
		draw_rect(rect, HeistConfig.COLOR_WALL)
		draw_rect(rect, HeistConfig.COLOR_BLUEPRINT_WALL, false, 2.0)


func restricted_zones() -> Array:
	return layout.get("restricted", [])


func is_restricted(point: Vector2) -> bool:
	for zone in restricted_zones():
		var rect: Rect2 = zone
		if rect.has_point(point):
			return true
	return false


func _draw_restricted_zones() -> void:
	var font := ThemeDB.fallback_font
	for zone in restricted_zones():
		var rect: Rect2 = zone
		draw_rect(rect, HeistConfig.COLOR_RESTRICTED_FILL)
		_draw_hatch(rect)
		draw_rect(rect, HeistConfig.COLOR_RESTRICTED_EDGE, false, 2.0)
		draw_string(font, rect.position + Vector2(10.0, 22.0), "RESTRICTED", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, HeistConfig.COLOR_RESTRICTED_EDGE)


func _draw_hatch(rect: Rect2) -> void:
	var step := 14.0
	var x := rect.position.x - rect.size.y
	while x < rect.end.x:
		var start := Vector2(x, rect.position.y)
		var end := Vector2(x + rect.size.y, rect.end.y)
		start.x = clampf(start.x, rect.position.x, rect.end.x)
		end.x = clampf(end.x, rect.position.x, rect.end.x)
		if start.x != end.x or start.y != end.y:
			draw_line(start, end, HeistConfig.COLOR_RESTRICTED_HATCH, 1.5)
		x += step


func _draw_cable_trail() -> void:
	if cable_mode == "hidden":
		return
	var path: Array = layout.get("cable", HeistConfig.CABLE_PATH)
	var cable := HeistConfig.COLOR_CABLE
	var dash := HeistConfig.COLOR_CABLE_DASH
	if cable_mode == "memory":
		cable.a = HeistConfig.SCOUTED_OPACITY
		dash.a = HeistConfig.SCOUTED_OPACITY
	for i in range(path.size() - 1):
		var a: Vector2 = path[i]
		var b: Vector2 = path[i + 1]
		draw_line(a, b, cable, 4.0)
		_draw_dashes(a, b, dash)


func _draw_dashes(a: Vector2, b: Vector2, dash_color: Color = HeistConfig.COLOR_CABLE_DASH) -> void:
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
		draw_line(start, end, dash_color, 2.0)
		traveled += step


func _draw_junction_box() -> void:
	if junction_mode == "hidden":
		return
	var p: Vector2 = layout.get("junction", HeistConfig.JUNCTION_BOX_POS)
	var fill := HeistConfig.COLOR_JUNCTION
	var edge := Color(0.9, 0.8, 0.2)
	if junction_mode == "memory":
		fill.a = HeistConfig.SCOUTED_OPACITY
		edge.a = HeistConfig.SCOUTED_OPACITY
	draw_rect(Rect2(p.x - 8.0, p.y - 8.0, 16.0, 16.0), fill)
	draw_rect(Rect2(p.x - 8.0, p.y - 8.0, 16.0, 16.0), edge, false, 2.0)


func _draw_gold_dust() -> void:
	if dust_mode == "hidden":
		return
	var origin: Vector2 = layout.get("gold_dust", HeistConfig.GOLD_DUST_POS)
	var gold := HeistConfig.COLOR_GOLD
	var scuff := HeistConfig.COLOR_SCUFF
	if dust_mode == "memory":
		gold.a = HeistConfig.SCOUTED_OPACITY
		scuff.a = HeistConfig.SCOUTED_OPACITY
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
		draw_circle(origin + fleck, 2.2, gold)
	draw_line(origin + Vector2(-14.0, 10.0), origin + Vector2(-2.0, 14.0), scuff, 2.0)
	draw_line(origin + Vector2(0.0, 12.0), origin + Vector2(14.0, 9.0), scuff, 2.0)
	draw_line(origin + Vector2(-8.0, 16.0), origin + Vector2(6.0, 18.0), scuff, 2.0)


func _draw_lens_rings() -> void:
	if not lens_active:
		return
	var pulse := 0.28 + 0.22 * absf(sin(lens_time * 2.2))
	var color := HeistConfig.COLOR_LENS_RING
	color.a = pulse
	for target in lens_targets():
		draw_arc(target, HeistConfig.LENS_RING_RADIUS, 0.0, TAU, 36, color, 2.0)
