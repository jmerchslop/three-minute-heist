extends SceneTree

## Headless checks for H7 Pack 1 art hookup.

var passed: int = 0
var failed: int = 0
var main: Node = null

const GAMEPLAY_SIZES := {
	"thief_civilian.png": Vector2i(64, 64),
	"thief_criminal.png": Vector2i(64, 64),
	"guard.png": Vector2i(64, 64),
	"camera.png": Vector2i(48, 48),
	"getaway_van.png": Vector2i(160, 96),
	"safe_closed.png": Vector2i(64, 64),
	"safe_open.png": Vector2i(64, 64),
	"main_safe_closed.png": Vector2i(80, 80),
	"main_safe_open.png": Vector2i(80, 80),
	"drawer_closed.png": Vector2i(64, 64),
	"drawer_open.png": Vector2i(64, 64),
	"clue_gold_scuffs.png": Vector2i(64, 64),
	"clue_cable_tile.png": Vector2i(64, 16),
	"smoke_cloud.png": Vector2i(224, 224),
	"wall_tile.png": Vector2i(64, 64),
	"floor_bank.png": Vector2i(64, 64),
	"floor_gallery.png": Vector2i(64, 64),
	"floor_vault.png": Vector2i(64, 64),
}


func _initialize() -> void:
	await _run_all()
	print("")
	print("H7 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	test_sprite_files_load()
	await test_player_sprites()
	await test_container_sprites()
	await test_floor_tiles_per_job()
	await test_guard_camera_van_sprites()
	await test_collision_and_ranges_unchanged()
	_free_main()


func test_sprite_files_load() -> void:
	_check(GAMEPLAY_SIZES.size() == 18, "Pack 1 lists 18 gameplay sprites")
	for file_name in GAMEPLAY_SIZES.keys():
		var path := "res://assets/sprites/%s" % file_name
		var texture: Texture2D = load(path)
		_check(texture != null, "%s loads as a Texture2D" % file_name)
		if texture == null:
			continue
		_check(texture.get_width() > 0 and texture.get_height() > 0, "%s has a non-zero size" % file_name)
		var expected: Vector2i = GAMEPLAY_SIZES[file_name]
		_check(texture.get_width() == expected.x and texture.get_height() == expected.y, "%s native size is %dx%d" % [file_name, expected.x, expected.y])


func test_player_sprites() -> void:
	await load_main()
	_check(main.player.sprite_texture() == ArtPack.THIEF_CIVILIAN, "player draws thief_civilian during CASING")
	main.mask_up()
	_check(main.player.sprite_texture() == ArtPack.THIEF_CRIMINAL, "player draws thief_criminal right after GO CRIMINAL")


func test_container_sprites() -> void:
	await load_main()
	main.mask_up()
	var high = main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER)[0]
	var decoy = main.get_containers_by_kind(LootContainer.Kind.DECOY)[0]
	var wired = main.get_container_by_kind(LootContainer.Kind.MAIN_WIRED)
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	_check(high.sprite_texture() == ArtPack.SAFE_CLOSED, "High-Tier safe draws safe_closed before cracking")
	_check(decoy.sprite_texture() == ArtPack.SAFE_CLOSED, "Decoy safe draws safe_closed before cracking")
	_check(high.sprite_texture() == decoy.sprite_texture(), "High-Tier and Decoy safes use the same closed texture")
	_check(wired.sprite_texture() == ArtPack.MAIN_SAFE_CLOSED, "Main Wired Safe draws main_safe_closed before cracking")
	_check(drawer.sprite_texture() == ArtPack.DRAWER_CLOSED, "drawer draws drawer_closed before cracking")
	main.finish_container(high)
	main.finish_container(decoy)
	main.finish_container(drawer)
	main.finish_container(wired)
	_check(high.sprite_texture() == ArtPack.SAFE_OPEN, "High-Tier safe draws safe_open after cracking")
	_check(decoy.sprite_texture() == ArtPack.SAFE_OPEN, "Decoy safe draws safe_open after cracking")
	_check(high.sprite_texture() == decoy.sprite_texture(), "High-Tier and Decoy safes use the same open texture")
	_check(wired.sprite_texture() == ArtPack.MAIN_SAFE_OPEN, "Main Wired Safe draws main_safe_open after cracking")
	_check(drawer.sprite_texture() == ArtPack.DRAWER_OPEN, "drawer draws drawer_open after cracking")


func test_floor_tiles_per_job() -> void:
	await load_main()
	_check(main.map.floor_texture() == ArtPack.FLOOR_BANK_MARBLE, "Job 1 loads floor_bank_marble")
	main.run_state.job_number = 2
	main.reset_heist()
	_check(main.map.floor_texture() == ArtPack.FLOOR_GALLERY_HARDWOOD, "Job 2 loads floor_gallery_hardwood")
	main.run_state.job_number = 3
	main.reset_heist()
	_check(main.map.floor_texture() == ArtPack.FLOOR_VAULT_DECK, "Job 3 loads floor_vault_deck")


func test_guard_camera_van_sprites() -> void:
	await load_main()
	_check(main.guards[0].sprite_texture() == ArtPack.GUARD, "guards draw guard.png")
	main.show_floor_now(3)
	_check(main.cameras[0].sprite_texture() == ArtPack.CAMERA, "active cameras draw camera.png")
	_check(main.van.sprite_texture() == ArtPack.GETAWAY_VAN, "the van draws getaway_van.png")


func test_collision_and_ranges_unchanged() -> void:
	await load_main()
	_check(HeistConfig.PLAYER_RADIUS == 12.0, "player collision radius stays 12")
	_check(HeistConfig.GUARD_RADIUS == 12.0, "guard collision radius stays 12")
	_check(HeistConfig.CRACK_RANGE == 40.0, "interaction distance stays 40")
	_check(HeistConfig.VISION_RADIUS == 270.0, "player vision radius stays 270")
	_check(HeistConfig.SMOKE_RADIUS == 110.0, "smoke radius stays 110")
	_check(HeistConfig.VAN_ZONE_SIZE == Vector2(96.0, 64.0), "van zone size stays 96x64")
	var player_shape: CollisionShape2D = main.player.get_child(0)
	_check(player_shape.shape is CircleShape2D and is_equal_approx(player_shape.shape.radius, 12.0), "player collision shape stays a 12 px circle")
	var guard_shape: CollisionShape2D = main.guards[0].get_child(0)
	_check(guard_shape.shape is CircleShape2D and is_equal_approx(guard_shape.shape.radius, 12.0), "guard collision shape stays a 12 px circle")
	var van_shape: CollisionShape2D = main.van.get_child(0)
	_check(van_shape.shape is RectangleShape2D and van_shape.shape.size == HeistConfig.VAN_ZONE_SIZE, "van collision shape stays the extraction zone")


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
