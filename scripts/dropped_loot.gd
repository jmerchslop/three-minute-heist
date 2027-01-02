extends Node2D

## A dropped greed-carry item the player can pick back up.

var item: Dictionary = {}
var scouted: bool = false
var draw_mode: String = "hidden"
var pulse_time: float = 0.0


func setup(p_pos: Vector2, p_item: Dictionary) -> void:
	global_position = p_pos
	item = p_item.duplicate()
	scouted = false
	draw_mode = "hidden"
	queue_redraw()


func tick_drop(delta: float) -> void:
	pulse_time += delta
	if draw_mode == "live":
		queue_redraw()


func set_draw_mode(mode: String) -> void:
	draw_mode = mode
	visible = mode != "hidden"
	queue_redraw()


func sprite_texture() -> Texture2D:
	if str(item.get("kind", "")) == "vault":
		return ArtPack.GRAND_VAULT_LOOT
	return ArtPack.LOOT_DROPPED


func _draw() -> void:
	if draw_mode == "hidden":
		return
	var fade := 1.0 if draw_mode == "live" else HeistConfig.SCOUTED_OPACITY
	var size := ArtPack.SIZE_VAULT_LOOT if sprite_texture() == ArtPack.GRAND_VAULT_LOOT else ArtPack.SIZE_LOOT_DROPPED
	ArtPack.draw_centered(self, sprite_texture(), size, 0.0, Color(1, 1, 1, fade))
	if draw_mode == "live":
		var pulse := 0.45 + 0.40 * absf(sin(pulse_time * 5.0))
		draw_arc(Vector2.ZERO, size.x * 0.55, 0.0, TAU, 24, Color(0.98, 0.84, 0.22, pulse), 2.0)
