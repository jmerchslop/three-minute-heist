class_name ArtPack
extends RefCounted

## Pack 1 and Pack 2 Sleek Blueprint Comic textures. Loaded once and reused.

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

const GRAND_VAULT_CLOSED := preload("res://assets/sprites/grand_vault_closed.png")
const GRAND_VAULT_OPEN := preload("res://assets/sprites/grand_vault_open.png")
const GRAND_VAULT_LOOT := preload("res://assets/sprites/grand_vault_loot.png")
const KEYPAD_PANEL := preload("res://assets/sprites/ui_keypad_panel.png")
const KEYPAD_BUTTON := preload("res://assets/sprites/ui_keypad_button.png")
const KEYPAD_BUTTON_PRESSED := preload("res://assets/sprites/ui_keypad_button_pressed.png")
const KEYPAD_DISPLAY := preload("res://assets/sprites/ui_keypad_display.png")
const CODE_CLUE := preload("res://assets/sprites/vault_code_clue.png")
const CODE_CLUE_FOUND := preload("res://assets/sprites/vault_code_clue_found.png")
const VAULT_CODE_NOTE := preload("res://assets/sprites/ui_vault_code_note.png")
const STAIRS_UP := preload("res://assets/sprites/stairs_up.png")
const STAIRS_DOWN := preload("res://assets/sprites/stairs_down.png")
const BAG_STANDARD := preload("res://assets/sprites/bag_standard.png")
const BAG_GYM := preload("res://assets/sprites/bag_gym.png")
const BAG_PRO := preload("res://assets/sprites/bag_pro_duffel.png")
const LOOT_DROPPED := preload("res://assets/sprites/loot_dropped.png")
const LOOT_BUNDLE := preload("res://assets/sprites/loot_carried_bundle.png")
const LATCH_CLOSED := preload("res://assets/sprites/shortcut_latch_closed.png")
const LATCH_OPEN := preload("res://assets/sprites/shortcut_latch_open.png")
const BREAKER := preload("res://assets/sprites/shortcut_breaker_box.png")
const BREAKER_USED := preload("res://assets/sprites/shortcut_breaker_box_used.png")
const VENT := preload("res://assets/sprites/shortcut_vent.png")
const HATCH_TILE := preload("res://assets/sprites/restricted_hatch_tile.png")
const GADGET_SMOKE := preload("res://assets/sprites/icon_gadget_smoke.png")
const GADGET_EMP := preload("res://assets/sprites/icon_gadget_emp.png")
const JUNCTION_BOX := preload("res://assets/sprites/clue_junction_box.png")
const UPGRADE_SOLES := preload("res://assets/sprites/icon_upgrade_soles.png")
const UPGRADE_LOCKPICK := preload("res://assets/sprites/icon_upgrade_lockpick.png")
const UPGRADE_ADRENALINE := preload("res://assets/sprites/icon_upgrade_adrenaline.png")
const UPGRADE_JAMMER := preload("res://assets/sprites/icon_upgrade_jammer.png")
const UPGRADE_LENS := preload("res://assets/sprites/icon_upgrade_lens.png")

const FLOOR_BANK_MARBLE := preload("res://assets/sprites/floor_bank_marble.png")
const FLOOR_GALLERY_HARDWOOD := preload("res://assets/sprites/floor_gallery_hardwood.png")
const FLOOR_VAULT_DECK := preload("res://assets/sprites/floor_vault_deck.png")
const WALL_BANK := preload("res://assets/sprites/wall_bank.png")
const WALL_GALLERY := preload("res://assets/sprites/wall_gallery.png")
const WALL_VAULT := preload("res://assets/sprites/wall_vault.png")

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

const SIZE_GRAND_VAULT := Vector2(112.0, 112.0)
const SIZE_VAULT_LOOT := Vector2(40.0, 40.0)
const SIZE_CODE_CLUE := Vector2(32.0, 32.0)
const SIZE_STAIRS := Vector2(64.0, 64.0)
const SIZE_BAG_HUD := Vector2(24.0, 24.0)
const SIZE_BAG_SHOP := Vector2(40.0, 40.0)
const SIZE_LOOT_DROPPED := Vector2(32.0, 32.0)
const SIZE_BUNDLE := Vector2(24.0, 24.0)
const SIZE_LATCH := Vector2(56.0, 56.0)
const SIZE_BREAKER := Vector2(40.0, 40.0)
const SIZE_VENT := Vector2(48.0, 48.0)
const SIZE_GADGET := Vector2(32.0, 32.0)
const SIZE_JUNCTION := Vector2(28.0, 28.0)
const SIZE_UPGRADE := Vector2(40.0, 40.0)
const SIZE_KEYPAD_PANEL := Vector2(360.0, 440.0)
const SIZE_KEYPAD_BUTTON := Vector2(72.0, 56.0)
const SIZE_KEYPAD_DISPLAY := Vector2(200.0, 64.0)
const SIZE_CODE_NOTE := Vector2(160.0, 56.0)


static func floor_for_layout(layout_id: String) -> Texture2D:
	if layout_id.begins_with("art_gallery"):
		return FLOOR_GALLERY_HARDWOOD
	if layout_id.begins_with("vault_hq"):
		return FLOOR_VAULT_DECK
	return FLOOR_BANK_MARBLE


static func wall_for_layout(layout_id: String) -> Texture2D:
	if layout_id.begins_with("art_gallery"):
		return WALL_GALLERY
	if layout_id.begins_with("vault_hq"):
		return WALL_VAULT
	return WALL_BANK


static func prop_texture(file_name: String) -> Texture2D:
	return load("res://assets/sprites/%s" % file_name)


static func draw_centered(item: CanvasItem, texture: Texture2D, size: Vector2, rotation: float = 0.0, modulate: Color = Color.WHITE) -> void:
	if texture == null:
		return
	item.draw_set_transform(Vector2.ZERO, rotation, Vector2.ONE)
	item.draw_texture_rect(texture, Rect2(-size * 0.5, size), false, modulate)
	item.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func bag_icon(tier: int) -> Texture2D:
	if tier >= HeistConfig.BAG_TIER_PRO:
		return BAG_PRO
	if tier >= HeistConfig.BAG_TIER_GYM:
		return BAG_GYM
	return BAG_STANDARD


static func upgrade_icon(upgrade_id: String) -> Texture2D:
	match upgrade_id:
		HeistConfig.UPGRADE_SOFT_SOLES:
			return UPGRADE_SOLES
		HeistConfig.UPGRADE_LOCKPICK_RIG:
			return UPGRADE_LOCKPICK
		HeistConfig.UPGRADE_ADRENALINE:
			return UPGRADE_ADRENALINE
		HeistConfig.UPGRADE_SIGNAL_JAMMER:
			return UPGRADE_JAMMER
		HeistConfig.UPGRADE_BLUEPRINT_LENS:
			return UPGRADE_LENS
		HeistConfig.UPGRADE_BIGGER_DUFFEL:
			return BAG_GYM
		HeistConfig.UPGRADE_PRO_DUFFEL:
			return BAG_PRO
		_:
			return null


static func draw_tiled(item: CanvasItem, texture: Texture2D, rect: Rect2) -> void:
	if texture == null:
		return
	item.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	item.draw_texture_rect(texture, rect, true)
