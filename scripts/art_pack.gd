class_name ArtPack
extends RefCounted

## Pack 1 Sleek Blueprint Comic textures. Loaded once and reused.

const THIEF_CIVILIAN := preload("res://assets/sprites/thief_civilian.png")
const THIEF_CRIMINAL := preload("res://assets/sprites/thief_criminal.png")
const GUARD := preload("res://assets/sprites/guard.png")
const CAMERA := preload("res://assets/sprites/camera.png")
const GETAWAY_VAN := preload("res://assets/sprites/getaway_van.png")
const SAFE_CLOSED := preload("res://assets/sprites/safe_closed.png")
const SAFE_OPEN := preload("res://assets/sprites/safe_open.png")
const MAIN_SAFE_CLOSED := preload("res://assets/sprites/main_safe_closed.png")
const MAIN_SAFE_OPEN := preload("res://assets/sprites/main_safe_open.png")
const DRAWER_CLOSED := preload("res://assets/sprites/drawer_closed.png")
const DRAWER_OPEN := preload("res://assets/sprites/drawer_open.png")
const GOLD_SCUFFS := preload("res://assets/sprites/clue_gold_scuffs.png")
const CABLE_TILE := preload("res://assets/sprites/clue_cable_tile.png")
const SMOKE_CLOUD := preload("res://assets/sprites/smoke_cloud.png")
const WALL_TILE := preload("res://assets/sprites/wall_tile.png")
const FLOOR_BANK := preload("res://assets/sprites/floor_bank.png")
const FLOOR_GALLERY := preload("res://assets/sprites/floor_gallery.png")
const FLOOR_VAULT := preload("res://assets/sprites/floor_vault.png")

const SIZE_THIEF := Vector2(44.0, 44.0)
const SIZE_GUARD := Vector2(44.0, 44.0)
const SIZE_CAMERA := Vector2(36.0, 36.0)
const SIZE_VAN := Vector2(160.0, 96.0)
const SIZE_SAFE := Vector2(44.0, 44.0)
const SIZE_MAIN_SAFE := Vector2(56.0, 56.0)
const SIZE_DRAWER := Vector2(44.0, 44.0)
const SIZE_GOLD := Vector2(56.0, 56.0)
const SIZE_CABLE := Vector2(64.0, 12.0)
const SIZE_SMOKE := Vector2(220.0, 220.0)
const TILE := 64.0
const VAN_ANGLE := 0.0


static func floor_for_layout(layout_id: String) -> Texture2D:
	if layout_id.begins_with("art_gallery"):
		return FLOOR_GALLERY
	if layout_id.begins_with("vault_hq"):
		return FLOOR_VAULT
	return FLOOR_BANK


static func draw_centered(item: CanvasItem, texture: Texture2D, size: Vector2, rotation: float = 0.0, modulate: Color = Color.WHITE) -> void:
	if texture == null:
		return
	item.draw_set_transform(Vector2.ZERO, rotation, Vector2.ONE)
	item.draw_texture_rect(texture, Rect2(-size * 0.5, size), false, modulate)
	item.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func draw_tiled(item: CanvasItem, texture: Texture2D, rect: Rect2) -> void:
	if texture == null:
		return
	item.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	item.draw_texture_rect(texture, rect, true)
