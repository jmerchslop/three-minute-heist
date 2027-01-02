extends CanvasLayer

## Greyed prop copies, clipped to the area outside the player's sight polygon.

var shader_mat: ShaderMaterial
var sprites: Array = []
var props: Array = []
var brightness: float = HeistConfig.PROP_GREY_BRIGHTNESS


func _ready() -> void:
	layer = 7
	shader_mat = ShaderMaterial.new()
	shader_mat.shader = load("res://shaders/prop_grey.gdshader")


func set_props(next_props: Array, bank_floor: bool) -> void:
	props = next_props
	brightness = HeistConfig.PROP_GREY_BANK_BRIGHTNESS if bank_floor else HeistConfig.PROP_GREY_BRIGHTNESS
	_rebuild_sprites()
	if shader_mat:
		shader_mat.set_shader_parameter("brightness", brightness)


func apply_polygon(polygon: PackedVector2Array) -> void:
	if shader_mat == null:
		return
	var count := polygon.size()
	if count > HeistConfig.MAX_POLY_POINTS:
		count = HeistConfig.MAX_POLY_POINTS
	var packed: Array = []
	for i in count:
		packed.append(polygon[i])
	while packed.size() < HeistConfig.MAX_POLY_POINTS:
		packed.append(Vector2.ZERO)
	shader_mat.set_shader_parameter("poly", packed)
	shader_mat.set_shader_parameter("poly_count", count)
	shader_mat.set_shader_parameter("fade_px", HeistConfig.FOG_EDGE_FADE)
	shader_mat.set_shader_parameter("brightness", brightness)


func _rebuild_sprites() -> void:
	for sprite in sprites:
		if sprite != null and is_instance_valid(sprite):
			remove_child(sprite)
			sprite.free()
	sprites.clear()
	for prop in props:
		var texture := ArtPack.prop_texture(str(prop["file"]))
		if texture == null:
			continue
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.centered = true
		sprite.position = prop["pos"]
		sprite.rotation = deg_to_rad(float(prop.get("rot", 0)))
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sprite.material = shader_mat
		add_child(sprite)
		sprites.append(sprite)
