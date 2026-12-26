extends SceneTree

## Headless checks for H14: E picks up dropped greed before stairs or the code clue.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H14 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await load_main()
	for building in [1, 2, 3]:
		await test_building(building)
	_free_main()


func test_building(building: int) -> void:
	await test_pickup_near_stairs(building)
	await test_pickup_near_unread_clue(building)
	await test_pickup_near_read_clue(building)
	await test_pickup_in_the_open(building)
	await test_stairs_and_clue_without_drop(building)
	await test_vault_keypad(building)
	await test_van_escape(building)


func test_pickup_near_stairs(building: int) -> void:
	await _start_criminal(building, 1)
	_check(main.stair_nodes.size() > 0, "Building %d Floor 1 has stairs" % building)
	var stair_pos: Vector2 = main.stair_nodes[0].global_position
	await _drop_greed_at(stair_pos)
	_check(main.dropped_items.size() == 1, "Building %d greed is dropped next to the stairs" % building)
	_check(main.player.global_position.distance_to(stair_pos) <= HeistConfig.STAIR_RANGE, "Building %d the player is within stair range" % building)
	main._refresh_hud()
	_check(main.floating_prompt_text() == "[E] PICK UP", "Building %d the stairs prompt says pick up while the drop is nearby" % building)
	var floor_before: int = main.floor_number
	await _tap_e()
	await _simulate_seconds(HeistConfig.STAIR_FADE_TIME * 2.0 + 0.05)
	_check(main.dropped_items.is_empty(), "Building %d tapping E picks up greed next to the stairs" % building)
	_check(main.floor_number == floor_before, "Building %d picking up greed next to the stairs does not change floors" % building)


func test_pickup_near_unread_clue(building: int) -> void:
	await _start_criminal(building, 1)
	var clue: Dictionary = main.vault_clues[0]
	main.show_floor_now(int(clue["floor"]))
	_freeze_watchers()
	_check(not bool(clue["read"]), "Building %d the clue starts unread" % building)
	await _drop_greed_at(clue["pos"])
	_check(main.dropped_items.size() == 1, "Building %d greed is dropped next to the unread clue" % building)
	main._refresh_hud()
	_check(main.floating_prompt_text() == "[E] PICK UP", "Building %d the unread clue prompt says pick up while the drop is nearby" % building)
	await _tap_e()
	_check(main.dropped_items.is_empty(), "Building %d tapping E picks up greed next to the unread clue" % building)
	_check(not main.code_found, "Building %d picking up greed does not read the unread clue" % building)


func test_pickup_near_read_clue(building: int) -> void:
	await _start_criminal(building, 1)
	var clue: Dictionary = main.vault_clues[0]
	main.show_floor_now(int(clue["floor"]))
	_freeze_watchers()
	main.player.global_position = clue["pos"]
	await _tap_e()
	_check(main.code_found, "Building %d the clue can be read before the drop test" % building)
	await _drop_greed_at(clue["pos"])
	_check(main.dropped_items.size() == 1, "Building %d greed is dropped next to the already-read clue" % building)
	main._refresh_hud()
	_check(main.floating_prompt_text() == "[E] PICK UP", "Building %d the read clue prompt says pick up while the drop is nearby" % building)
	await _tap_e()
	_check(main.dropped_items.is_empty(), "Building %d tapping E picks up greed next to the already-read clue" % building)
	_check(main.code_found, "Building %d the clue stays read after the pickup" % building)


func test_pickup_in_the_open(building: int) -> void:
	await _start_criminal(building, 1)
	var open_pos := _open_drop_pos()
	await _drop_greed_at(open_pos)
	_check(main.dropped_items.size() == 1, "Building %d greed is dropped in the open" % building)
	_check(not _near_stairs_or_clue(open_pos), "Building %d the open drop is away from stairs and the clue" % building)
	await _tap_e()
	_check(main.dropped_items.is_empty(), "Building %d tapping E picks up greed in the open" % building)
	_check(main.floor_number == 1, "Building %d picking up greed in the open stays on Floor 1" % building)


func test_stairs_and_clue_without_drop(building: int) -> void:
	await _start_criminal(building, 1)
	_check(main.dropped_items.is_empty(), "Building %d starts the stairs check with no drop" % building)
	main.player.global_position = main.stair_nodes[0].global_position
	await _tap_e()
	await _simulate_seconds(HeistConfig.STAIR_FADE_TIME * 2.0 + 0.05)
	_check(main.floor_number == 2, "Building %d tapping E still uses the stairs when no drop is nearby" % building)

	await _start_criminal(building, 1)
	var clue: Dictionary = main.vault_clues[0]
	main.show_floor_now(int(clue["floor"]))
	_freeze_watchers()
	main.player.global_position = clue["pos"]
	await _tap_e()
	_check(main.code_found, "Building %d tapping E still reads the code clue when no drop is nearby" % building)


func test_vault_keypad(building: int) -> void:
	await _start_criminal(building, 3)
	main.player.global_position = main.grand_vault.global_position
	await _tap_e()
	_check(main.keypad_open, "Building %d tapping E opens the vault keypad" % building)
	var cash_before: int = main.player.bag_cash
	await _type_code("000")
	await _tap_key(KEY_ENTER)
	_check(not main.vault_opened, "Building %d a wrong code keeps the vault closed" % building)
	_check(main.player.bag_cash == cash_before, "Building %d a wrong code gives no cash" % building)
	await _simulate_seconds(HeistConfig.VAULT_WRONG_CLEAR + 0.05)
	await _type_code(main.vault_code)
	await _tap_key(KEY_ENTER)
	_check(main.vault_opened, "Building %d the correct code opens the vault" % building)
	_check(not main.keypad_open, "Building %d the correct code closes the keypad" % building)
	_check(main.player.bag_cash == cash_before + int(HeistConfig.VAULT_PAYOUTS[building]), "Building %d the vault pays the building reward" % building)


func test_van_escape(building: int) -> void:
	await _start_criminal(building, 1)
	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	await _tap_e()
	if building >= 3:
		_check(main.get_phase_name() == "RUN_COMPLETE", "Building %d tapping E at the van completes the run" % building)
	else:
		_check(main.get_phase_name() == "ESCAPED", "Building %d tapping E at the van escapes" % building)


func _start_criminal(building: int, floor_n: int) -> void:
	if main.paused:
		main.set_paused(false)
	if main.keypad_open:
		main.close_keypad()
	main.run_state.job_number = building
	main.start_job_with_seed(70)
	await physics_frame
	_freeze_watchers()
	_release_all()
	main.mask_up()
	main.show_floor_now(floor_n)
	_freeze_watchers()


func _drop_greed_at(pos: Vector2) -> void:
	main.player.global_position = pos
	if main.player.bag_slots < HeistConfig.BAG_CAPACITY:
		main.player.add_loot(0, HeistConfig.BAG_CAPACITY - main.player.bag_slots)
	if not main.player.is_overloaded():
		main.player.take_greed_carry({"kind": "cash", "name": "Cash Bundle", "cash": 250, "slots": 1, "tier": 1})
	await _tap_key(KEY_G)
	if not main.dropped_items.is_empty():
		main.player.global_position = main.dropped_items[0].global_position


func _open_drop_pos() -> Vector2:
	var candidates := [
		Vector2(400.0, 280.0),
		Vector2(520.0, 360.0),
		Vector2(760.0, 280.0),
		Vector2(480.0, 420.0),
		main.player.global_position,
	]
	for pos in candidates:
		if not _near_stairs_or_clue(pos) and pos.distance_to(HeistConfig.VAN_CENTER) > 80.0:
			return pos
	return Vector2(400.0, 280.0)


func _near_stairs_or_clue(pos: Vector2) -> bool:
	for stair in main.stair_nodes:
		if stair != null and is_instance_valid(stair) and pos.distance_to(stair.global_position) <= HeistConfig.STAIR_RANGE + 8.0:
			return true
	for clue in main.clue_nodes:
		if clue != null and is_instance_valid(clue) and pos.distance_to(clue.global_position) <= HeistConfig.CLUE_RANGE + 8.0:
			return true
	return false


func _type_code(code: String) -> void:
	for ch in code:
		await _tap_key(KEY_0 + int(ch))


func _tap_e() -> void:
	await _press_key(KEY_E)
	main.simulate(1.0 / 60.0)
	await _release_key(KEY_E)


func _tap_key(keycode: int) -> void:
	await _press_key(keycode)
	await _release_key(keycode)


func _press_key(keycode: int) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = true
	Input.parse_input_event(event)
	await physics_frame


func _release_key(keycode: int) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = false
	Input.parse_input_event(event)
	await physics_frame


func _release_all() -> void:
	if Input.is_action_pressed("interact"):
		Input.action_release("interact")
	if Input.is_key_pressed(KEY_E):
		var event := InputEventKey.new()
		event.keycode = KEY_E
		event.physical_keycode = KEY_E
		event.pressed = false
		Input.parse_input_event(event)


func _simulate_seconds(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		var dt := minf(1.0 / 60.0, left)
		main.simulate(dt)
		await physics_frame
		left -= dt


func _freeze_watchers() -> void:
	for guard in main.guards:
		guard.frozen = true
	for camera in main.cameras:
		camera.frozen = true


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
