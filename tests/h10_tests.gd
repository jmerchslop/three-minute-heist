extends SceneTree

## Headless checks for H10 Pack 2 art hookup.

var passed: int = 0
var failed: int = 0
var main: Node = null

const PACK2_SIZES := {
	"grand_vault_closed.png": Vector2i(128, 128),
	"grand_vault_open.png": Vector2i(128, 128),
	"grand_vault_loot.png": Vector2i(48, 48),
	"ui_keypad_panel.png": Vector2i(360, 440),
	"ui_keypad_button.png": Vector2i(72, 56),
	"ui_keypad_button_pressed.png": Vector2i(72, 56),
	"ui_keypad_display.png": Vector2i(200, 64),
	"vault_code_clue.png": Vector2i(32, 32),
	"vault_code_clue_found.png": Vector2i(32, 32),
	"ui_vault_code_note.png": Vector2i(160, 56),
	"stairs_up.png": Vector2i(64, 64),
	"stairs_down.png": Vector2i(64, 64),
	"bag_standard.png": Vector2i(48, 48),
	"bag_gym.png": Vector2i(48, 48),
	"bag_pro_duffel.png": Vector2i(48, 48),
	"loot_dropped.png": Vector2i(40, 40),
	"loot_carried_bundle.png": Vector2i(32, 32),
	"shortcut_latch_closed.png": Vector2i(64, 64),
	"shortcut_latch_open.png": Vector2i(64, 64),
	"shortcut_breaker_box.png": Vector2i(48, 48),
	"shortcut_breaker_box_used.png": Vector2i(48, 48),
	"shortcut_vent.png": Vector2i(64, 64),
	"restricted_hatch_tile.png": Vector2i(64, 64),
	"icon_gadget_smoke.png": Vector2i(48, 48),
	"icon_gadget_emp.png": Vector2i(48, 48),
	"clue_junction_box.png": Vector2i(32, 32),
	"icon_upgrade_soles.png": Vector2i(48, 48),
	"icon_upgrade_lockpick.png": Vector2i(48, 48),
	"icon_upgrade_adrenaline.png": Vector2i(48, 48),
	"icon_upgrade_jammer.png": Vector2i(48, 48),
	"icon_upgrade_lens.png": Vector2i(48, 48),
}

const PACK1_FILES := [
	"thief_civilian.png",
	"thief_criminal.png",
	"guard.png",
	"camera.png",
	"getaway_van.png",
	"safe_closed.png",
	"safe_open.png",
	"main_safe_closed.png",
	"main_safe_open.png",
	"drawer_closed.png",
	"drawer_open.png",
	"clue_gold_scuffs.png",
	"clue_cable_tile.png",
	"smoke_cloud.png",
	"wall_tile.png",
	"floor_bank.png",
	"floor_gallery.png",
	"floor_vault.png",
]


func _initialize() -> void:
	await _run_all()
	print("")
	print("H10 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	test_pack2_textures_load()
	test_pack1_textures_still_load()
	await test_hud_and_keypad_layout()
	await test_vault_clue_keypad_and_tracker()
	await test_stairs_bags_loot_and_bundle()
	await test_shortcuts_gadgets_and_shop()
	await test_collision_and_ranges_unchanged()
	_free_main()


func test_pack2_textures_load() -> void:
	_check(PACK2_SIZES.size() == 31, "Pack 2 lists 31 gameplay sprites")
	for file_name in PACK2_SIZES.keys():
		var texture: Texture2D = load("res://assets/sprites/%s" % file_name)
		_check(texture != null, "%s loads as a Texture2D" % file_name)
		if texture == null:
			continue
		var expected: Vector2i = PACK2_SIZES[file_name]
		_check(texture.get_width() == expected.x and texture.get_height() == expected.y, "%s native size is %dx%d" % [file_name, expected.x, expected.y])


func test_pack1_textures_still_load() -> void:
	for file_name in PACK1_FILES:
		var texture: Texture2D = load("res://assets/sprites/%s" % file_name)
		_check(texture != null, "Pack 1 %s still loads" % file_name)


func test_hud_and_keypad_layout() -> void:
	await load_main()
	var banner: Rect2 = main.hud.phase_banner_rect()
	var icon: Rect2 = main.hud.bag_icon_rect()
	var bag: Rect2 = main.hud.bag_counter_rect()
	var note: Rect2 = main.hud.vault_note_rect()
	_check(not banner.intersects(icon), "bag icon does not overlap the phase banner")
	_check(not banner.intersects(bag), "bag counter does not overlap the phase banner")
	_check(not bag.intersects(note), "bag counter does not overlap the vault tracker")
	_check(icon.position.x >= 0.0 and icon.end.x <= HeistConfig.VIEW_WIDTH, "bag icon stays on screen")
	main.show_floor_now(3)
	main.mask_up()
	main.player.global_position = main.grand_vault.global_position
	main._try_open_keypad()
	var panel: Rect2 = main.keypad.panel_rect()
	# The panel art is opaque only through y=417, so controls must stay above that edge.
	var visible_panel := Rect2(0.0, 0.0, panel.size.x, 417.0)
	for rect in main.keypad.control_rects():
		_check(panel.encloses(rect), "keypad control %s stays inside the panel" % rect)
		if rect.size == panel.size:
			continue
		_check(visible_panel.encloses(rect), "keypad control %s stays inside the panel art" % rect)
	main.close_keypad()


func test_vault_clue_keypad_and_tracker() -> void:
	await load_main()
	_check(main.hud.vault_note_texture() == ArtPack.VAULT_CODE_NOTE, "HUD vault tracker uses ui_vault_code_note")
	main.show_floor_now(int(main.vault_clues[0]["floor"]))
	var clue = main.clue_nodes[0]
	_check(clue.sprite_texture() == ArtPack.CODE_CLUE, "unread code clue draws vault_code_clue")
	clue.read = true
	_check(clue.sprite_texture() == ArtPack.CODE_CLUE_FOUND, "read code clue draws vault_code_clue_found")
	main.show_floor_now(3)
	_check(main.grand_vault.sprite_texture() == ArtPack.GRAND_VAULT_CLOSED, "closed Grand Vault draws grand_vault_closed")
	_check(main.grand_vault.sprite_texture() != ArtPack.MAIN_SAFE_CLOSED, "closed Grand Vault no longer draws main_safe art")
	main.mask_up()
	main.player.global_position = main.grand_vault.global_position
	main._try_open_keypad()
	_check(main.keypad.panel_texture() == ArtPack.KEYPAD_PANEL, "keypad panel uses ui_keypad_panel")
	_check(main.keypad.display_texture() == ArtPack.KEYPAD_DISPLAY, "keypad display uses ui_keypad_display")
	var button: Button = main.keypad.buttons[0]
	_check(main.keypad.button_texture(button, false) == ArtPack.KEYPAD_BUTTON, "keypad buttons use ui_keypad_button")
	_check(main.keypad.button_texture(button, true) == ArtPack.KEYPAD_BUTTON_PRESSED, "hovered keypad buttons use ui_keypad_button_pressed")
	main.close_keypad()
	main.submit_vault_code(main.vault_code)
	_check(main.grand_vault.sprite_texture() == ArtPack.GRAND_VAULT_OPEN, "open Grand Vault draws grand_vault_open")
	_check(main.grand_vault.sprite_texture() != ArtPack.MAIN_SAFE_OPEN, "open Grand Vault no longer draws main_safe art")


func test_stairs_bags_loot_and_bundle() -> void:
	await load_main()
	_check(main.hud.bag_icon_texture() == ArtPack.BAG_STANDARD, "Standard Bag HUD icon matches the bag tier")
	for building in [1, 2, 3]:
		main.run_state.job_number = building
		main.reset_heist()
		for floor_n in [1, 2, 3]:
			main.show_floor_now(floor_n)
			for stair in main.stair_nodes:
				var expected := ArtPack.STAIRS_UP if stair.direction == "up" else ArtPack.STAIRS_DOWN
				_check(stair.sprite_texture() == expected, "Building %d Floor %d %s stairs draw the matching sprite" % [building, floor_n, stair.direction])
	main.run_state.job_number = 1
	main.reset_heist()
	main.run_state.owned_upgrades = [] as Array[String]
	main.run_state.owned_upgrades.append(HeistConfig.UPGRADE_BIGGER_DUFFEL)
	main.player.apply_upgrades(main.run_state)
	main._refresh_hud()
	_check(main.hud.bag_icon_texture() == ArtPack.BAG_GYM, "Gym Bag HUD icon matches the bag tier")
	main.run_state.owned_upgrades.append(HeistConfig.UPGRADE_PRO_DUFFEL)
	main.player.apply_upgrades(main.run_state)
	main._refresh_hud()
	_check(main.hud.bag_icon_texture() == ArtPack.BAG_PRO, "Pro Duffel HUD icon matches the bag tier")

	_check(main.player.bundle_texture() == null, "overload bundle is hidden until OVERLOADED")
	main.mask_up()
	main.player.take_greed_carry({"kind": LootContainer.Kind.DRAWER, "cash": 200, "slots": 1})
	_check(main.player.bundle_texture() == ArtPack.LOOT_BUNDLE, "OVERLOADED player draws loot_carried_bundle")
	main.drop_greed()
	_check(main.dropped_items.size() == 1, "G drops the greed item")
	_check(main.dropped_items[0].sprite_texture() == ArtPack.LOOT_DROPPED, "dropped greed items draw loot_dropped")
	_check(main.player.bundle_texture() == null, "bundle hides after the greed item is dropped")

	main.show_floor_now(3)
	main.player.bag_slots = main.player.bag_capacity
	main.player.take_greed_carry({"kind": LootContainer.Kind.DRAWER, "cash": 200, "slots": 1})
	main.player.global_position = main.grand_vault.global_position
	main._try_open_keypad()
	main.submit_vault_code(main.vault_code)
	var vault_drop = null
	for drop in main.dropped_items:
		if str(drop.item.get("kind", "")) == "vault":
			vault_drop = drop
	_check(vault_drop != null, "overloaded vault loot drops at the player's feet")
	if vault_drop != null:
		_check(vault_drop.sprite_texture() == ArtPack.GRAND_VAULT_LOOT, "dropped vault loot draws grand_vault_loot")


func test_shortcuts_gadgets_and_shop() -> void:
	await load_main()
	_check(main.hud.gadget_icon_texture(true) == ArtPack.GADGET_SMOKE, "smoke slot uses icon_gadget_smoke")
	_check(main.hud.gadget_icon_texture(false) == ArtPack.GADGET_EMP, "EMP slot uses icon_gadget_emp")
	var latch = main.shortcuts[0]
	_check(latch.sprite_texture() == ArtPack.LATCH_CLOSED, "Corner Bank latch draws shortcut_latch_closed")
	latch.mark_used()
	_check(latch.sprite_texture() == ArtPack.LATCH_OPEN, "opened latch draws shortcut_latch_open")

	main.run_state.job_number = 2
	main.reset_heist()
	var breaker = main.shortcuts[0]
	_check(breaker.sprite_texture() == ArtPack.BREAKER, "Art Gallery breaker draws shortcut_breaker_box")
	breaker.mark_used()
	_check(breaker.sprite_texture() == ArtPack.BREAKER_USED, "used breaker draws shortcut_breaker_box_used")

	main.run_state.job_number = 3
	main.reset_heist()
	_check(main.shortcuts.size() == 2, "Vault HQ still has two vents")
	_check(main.shortcuts[0].sprite_texture() == ArtPack.VENT, "VENT A draws shortcut_vent")
	_check(main.shortcuts[1].sprite_texture() == ArtPack.VENT, "VENT B draws shortcut_vent")

	main.run_state.job_number = 1
	main.reset_heist()
	main.mask_up()
	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	await physics_frame
	main.try_escape()
	main.open_shop()
	await process_frame
	var saw_icon := false
	for i in main.van_shop.offers.size():
		var icon: Texture2D = main.van_shop.card_icon_texture(i)
		var expected: Texture2D = ArtPack.upgrade_icon(main.van_shop.offers[i])
		_check(icon == expected and icon != null, "shop card %d uses its Pack 2 icon" % i)
		saw_icon = true
	_check(saw_icon, "the shop shows at least one upgrade card")


func test_collision_and_ranges_unchanged() -> void:
	await load_main()
	_check(HeistConfig.PLAYER_RADIUS == 12.0, "player collision radius stays 12")
	_check(HeistConfig.CRACK_RANGE == 40.0, "crack range stays 40")
	_check(HeistConfig.STAIR_RANGE == 40.0, "stair range stays 40")
	_check(HeistConfig.VAULT_RANGE == 40.0, "vault range stays 40")
	_check(HeistConfig.CLUE_RANGE == 40.0, "clue range stays 40")
	_check(HeistConfig.DROP_PICKUP_RANGE == 40.0, "drop pickup range stays 40")
	_check(HeistConfig.SHORTCUT_RANGE == 40.0, "shortcut range stays 40")
	_check(HeistConfig.STAIR_ZONE == Vector2(64.0, 64.0), "stairwell zone stays 64x64")
	_check(HeistConfig.LATCH_SIZE == Vector2(56.0, 16.0), "latch collision size stays 56x16")
	var player_shape: CollisionShape2D = main.player.get_child(0)
	_check(player_shape.shape is CircleShape2D and is_equal_approx(player_shape.shape.radius, 12.0), "player collision shape stays a 12 px circle")
	main.run_state.job_number = 1
	main.reset_heist()
	var latch = main.shortcuts[0]
	_check(latch.shape.shape is RectangleShape2D and latch.shape.shape.size == HeistConfig.LATCH_SIZE, "latch collision shape stays 56x16")


func load_main() -> void:
	_free_main()
	var packed: PackedScene = load("res://scenes/main.tscn")
	main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await physics_frame
	main.set_physics_process(false)
	main.start_job_with_seed(70)
	await physics_frame
	main._update_fog()


func _free_main() -> void:
	if main != null and is_instance_valid(main):
		main.queue_free()
		main = null
	await process_frame


func _check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: %s" % label)
	else:
		failed += 1
		print("FAIL: %s" % label)
