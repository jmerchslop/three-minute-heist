extends Node2D

## Draws the current job layout, walls, and loot clues. Walls are solid StaticBody2D nodes.

var wall_rects: Array[Rect2] = []
var lens_active: bool = false
var lens_time: float = 0.0
var layout: Dictionary = {}
var cable_mode: String = "hidden"
var junction_mode: String = "hidden"
var dust_mode: String = "hidden"
var code_hatch_preview: bool = false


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


func floor_texture() -> Texture2D:
	return ArtPack.floor_for_layout(layout_id())


func _draw() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	ArtPack.draw_tiled(self, floor_texture(), Rect2(0.0, 0.0, HeistConfig.VIEW_WIDTH, HeistConfig.VIEW_HEIGHT))

	_draw_restricted_zones()
	_draw_cable_trail()
	_draw_gold_dust()
	_draw_junction_box()
	# Walls are drawn later by WallLayer so they sit above containers.
	# Lens rings are drawn above the fog by Main.


func draw_walls_on(item: CanvasItem) -> void:
	item.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	for rect in wall_rects:
		if rect.position.x < 0.0 or rect.position.y < 0.0:
			continue
		if rect.end.x > HeistConfig.VIEW_WIDTH or rect.end.y > HeistConfig.VIEW_HEIGHT:
			continue
		ArtPack.draw_tiled(item, ArtPack.wall_for_layout(layout_id()), rect)
		item.draw_rect(rect, HeistConfig.COLOR_BLUEPRINT_WALL, false, 2.0)


func restricted_zones() -> Array:
	return layout.get("restricted", [])


func is_restricted(point: Vector2) -> bool:
	if int(layout.get("floor", 1)) >= 3:
		var landing: Vector2 = layout.get("landing_buffer", Vector2.ZERO)
		if landing != Vector2.ZERO and point.distance_to(landing) <= HeistConfig.STAIR_LANDING_BUFFER:
			return false
		for stair in layout.get("stairs", []):
			var stair_pos: Vector2 = stair["pos"]
			if point.distance_to(stair_pos) <= 40.0:
				return false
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
	_draw_landing_buffer()


func _draw_landing_buffer() -> void:
	if int(layout.get("floor", 1)) < 3:
		return
	var landing: Vector2 = layout.get("landing_buffer", Vector2.ZERO)
	if landing == Vector2.ZERO:
		return
	var radius := HeistConfig.STAIR_LANDING_BUFFER
	draw_circle(landing, radius, Color(0.55, 0.78, 0.92, 0.16))
	draw_arc(landing, radius, 0.0, TAU, 48, Color(0.62, 0.82, 0.95, 0.85), 2.0)


func set_code_hatch_preview(enabled: bool) -> void:
	code_hatch_preview = enabled
	queue_redraw()


func uses_hatch_tile() -> bool:
	return ArtPack.HATCH_TILE != null and not code_hatch_preview


func wall_texture() -> Texture2D:
	return ArtPack.wall_for_layout(layout_id())


func _draw_hatch(rect: Rect2) -> void:
	if uses_hatch_tile():
		ArtPack.draw_tiled(self, ArtPack.HATCH_TILE, rect)
		return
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
	var alpha := 1.0
	if cable_mode == "memory":
		alpha = HeistConfig.SCOUTED_OPACITY
	_draw_cable_path(self, path, alpha)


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
	var fade := HeistConfig.SCOUTED_OPACITY if junction_mode == "memory" else 1.0
	draw_texture_rect(ArtPack.JUNCTION_BOX, Rect2(p - ArtPack.SIZE_JUNCTION * 0.5, ArtPack.SIZE_JUNCTION), false, Color(1, 1, 1, fade))


func _draw_gold_dust() -> void:
	if dust_mode == "hidden":
		return
	var origin: Vector2 = layout.get("gold_dust", HeistConfig.GOLD_DUST_POS)
	var alpha := HeistConfig.SCOUTED_OPACITY if dust_mode == "memory" else 1.0
	draw_texture_rect(ArtPack.GOLD_SCUFFS, Rect2(origin - ArtPack.SIZE_GOLD * 0.5, ArtPack.SIZE_GOLD), false, Color(1, 1, 1, alpha))


func draw_cable_memory(item: CanvasItem, path: Array) -> void:
	_draw_cable_path(item, path, HeistConfig.SCOUTED_OPACITY)


func draw_junction_memory(item: CanvasItem, origin: Vector2) -> void:
	item.draw_texture_rect(ArtPack.JUNCTION_BOX, Rect2(origin - ArtPack.SIZE_JUNCTION * 0.5, ArtPack.SIZE_JUNCTION), false, Color(1, 1, 1, HeistConfig.SCOUTED_OPACITY))


func draw_gold_memory(item: CanvasItem, origin: Vector2) -> void:
	item.draw_texture_rect(ArtPack.GOLD_SCUFFS, Rect2(origin - ArtPack.SIZE_GOLD * 0.5, ArtPack.SIZE_GOLD), false, Color(1, 1, 1, HeistConfig.SCOUTED_OPACITY))


func _draw_cable_path(item: CanvasItem, path: Array, alpha: float) -> void:
	var modulate := Color(1, 1, 1, alpha)
	for i in range(path.size() - 1):
		var a: Vector2 = path[i]
		var b: Vector2 = path[i + 1]
		var delta := b - a
		var length := delta.length()
		if length <= 0.0:
			continue
		var dir := delta / length
		var angle := dir.angle()
		var traveled := 0.0
		while traveled < length:
			var piece := minf(ArtPack.SIZE_CABLE.x, length - traveled)
			var center := a + dir * (traveled + piece * 0.5)
			item.draw_set_transform(center, angle, Vector2.ONE)
			item.draw_texture_rect(ArtPack.CABLE_TILE, Rect2(-piece * 0.5, -ArtPack.SIZE_CABLE.y * 0.5, piece, ArtPack.SIZE_CABLE.y), false, modulate)
			item.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			traveled += ArtPack.SIZE_CABLE.x


func _draw_lens_rings() -> void:
	if not lens_active:
		return
	var pulse := 0.28 + 0.22 * absf(sin(lens_time * 2.2))
	var color := HeistConfig.COLOR_LENS_RING
	color.a = pulse
	for target in lens_targets():
		draw_arc(target, HeistConfig.LENS_RING_RADIUS, 0.0, TAU, 36, color, 2.0)
