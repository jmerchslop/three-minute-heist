extends Node2D

## Draws the current floor's fixed props and gives solid props player-only collision.

var props: Array = []
var bodies: Array = []


func rebuild(building: int, floor_number: int) -> void:
	for body in bodies:
		if body != null and is_instance_valid(body):
			remove_child(body)
			body.free()
	bodies.clear()
	props = BuildingProps.props_for(building, floor_number)
	for prop in props:
		if not BuildingProps.is_solid(prop):
			continue
		var body := StaticBody2D.new()
		body.collision_layer = HeistConfig.PROP_LAYER
		body.collision_mask = 0
		body.position = prop["pos"]
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		var rect := BuildingProps.footprint(prop)
		box.size = rect.size - Vector2(HeistConfig.PROP_INSET * 2.0, HeistConfig.PROP_INSET * 2.0)
		shape.shape = box
		body.add_child(shape)
		add_child(body)
		bodies.append(body)
	queue_redraw()


func _draw() -> void:
	for prop in props:
		_draw_prop(self, prop, Color.WHITE)


static func draw_prop(item: CanvasItem, prop: Dictionary, modulate: Color) -> void:
	var texture := ArtPack.prop_texture(str(prop["file"]))
	if texture == null:
		return
	var size: Vector2 = BuildingProps.SIZES.get(str(prop["file"]), Vector2(32, 32))
	var pos: Vector2 = prop["pos"]
	var rot := deg_to_rad(float(prop.get("rot", 0)))
	item.draw_set_transform(pos, rot, Vector2.ONE)
	item.draw_texture_rect(texture, Rect2(-size * 0.5, size), false, modulate)
	item.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_prop(item: CanvasItem, prop: Dictionary, modulate: Color) -> void:
	draw_prop(item, prop, modulate)
