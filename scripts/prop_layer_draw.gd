class_name PropLayerDraw
extends RefCounted

## Shared prop drawing for the world layer and the grey fog layer.


static func draw(item: CanvasItem, prop: Dictionary) -> void:
	var texture := ArtPack.prop_texture(str(prop["file"]))
	if texture == null:
		return
	var size: Vector2 = BuildingProps.SIZES.get(str(prop["file"]), Vector2(32, 32))
	var pos: Vector2 = prop["pos"]
	var rot := deg_to_rad(float(prop.get("rot", 0)))
	item.draw_set_transform(pos, rot, Vector2.ONE)
	item.draw_texture_rect(texture, Rect2(-size * 0.5, size), false, Color.WHITE)
	item.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
