extends SceneTree

## Headless checks for H13: tapping E opens the vault keypad, escapes at the van, and picks up dropped loot.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H13 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await load_main()
	for building in [1, 2, 3]:
		await test_building(building)
	_free_main()


func test_building(building: int) -> void:
	await _start_building(building)
	await test_casing_blocks_vault_and_van(building)
	await test_stairs_and_clue_with_e(building)
	await test_vault_without_clue(building)
	await test_vault_with_clue_and_correct_code(building)
	await test_hold_e_cracks_and_pickup(building)
	await test_van_escape(building)


func test_casing_blocks_vault_and_van(building: int) -> void:
	_check(main.get_phase_name() == "CASING", "Building %d starts in CASING" % building)
	main.show_floor_now(3)
	_freeze_watchers()
	main.player.global_position = main.grand_vault.global_position
	main._refresh_hud()
	_check(main.floating_prompt_text() == "GO CRIMINAL [HOLD SPACE] TO CRACK VAULT", "Building %d CASING vault prompt asks to go criminal" % building)
	await _tap_e()
	_check(not main.keypad_open, "Building %d CASING E at the vault does not open the keypad" % building)
	_check(not main.vault_opened, "Building %d CASING E leaves the vault closed" % building)

	main.show_floor_now(1)
	_freeze_watchers()
	main.player.global_position = HeistConfig.VAN_CENTER
	await _tap_e()
	_check(main.get_phase_name() == "CASING", "Building %d CASING E at the van does not escape" % building)


func test_stairs_and_clue_with_e(building: int) -> void:
	await _start_building(building)
	main.show_floor_now(1)
	_freeze_watchers()
	_check(main.stair_nodes.size() > 0, "Building %d Floor 1 has stairs" % building)
	main.player.global_position = main.stair_nodes[0].global_position
	await _tap_e()
	await _simulate_seconds(HeistConfig.STAIR_FADE_TIME * 2.0 + 0.05)
	_check(main.floor_number == 2, "Building %d tapping E uses the stairs" % building)

	await _start_building(building)
	var clue: Dictionary = main.vault_clues[0]
	main.show_floor_now(int(clue["floor"]))
	_freeze_watchers()
	main.player.global_position = clue["pos"]
	await _tap_e()
	_check(main.code_found, "Building %d tapping E reads the Vault Code Clue" % building)
	_check(bool(main.vault_clues[0]["read"]), "Building %d the clue is marked read after E" % building)


func test_vault_without_clue(building: int) -> void:
	await _start_building(building)
	_freeze_watchers()
	main.mask_up()
	main.show_floor_now(3)
	_freeze_watchers()
	main.player.global_position = main.grand_vault.global_position
	main._refresh_hud()
	_check(main.floating_prompt_text() == "[E] ENTER VAULT CODE", "Building %d criminal vault prompt says enter the code" % building)
	await _tap_e()
	_check(main.keypad_open, "Building %d tapping E opens the keypad when the clue was not read" % building)
	_check(main.keypad.code_note_text() == "CODE UNKNOWN", "Building %d keypad note shows CODE UNKNOWN before the clue" % building)

	await _tap_key(KEY_1)
	_check(main.keypad.entry == "1", "Building %d a number key enters the first digit" % building)
	await _tap_key(KEY_ENTER)
	_check(not main.vault_opened, "Building %d ENTER with only 1 digit does not open the vault" % building)
	_check(main.keypad_open, "Building %d the keypad stays open after a short ENTER" % building)
	await _tap_key(KEY_BACKSPACE)
	_check(main.keypad.entry == "", "Building %d Backspace removes the digit" % building)

	await _tap_key(KEY_4)
	await _tap_key(KEY_2)
	await _tap_key(KEY_5)
	_check(main.keypad.entry.length() == 3, "Building %d all 3 digits can be entered" % building)
	await _tap_key(KEY_BACKSPACE)
	await _tap_key(KEY_BACKSPACE)
	await _tap_key(KEY_BACKSPACE)

	var cash_before: int = main.player.bag_cash
	await _type_code("000")
	await _tap_key(KEY_ENTER)
	_check(not main.vault_opened, "Building %d a wrong 3-digit code does not open the vault" % building)
	_check(main.player.bag_cash == cash_before, "Building %d a wrong code gives no cash" % building)
	_check(main.keypad_open, "Building %d the keypad stays open after a wrong code" % building)
	_check(main.keypad.status_label.text.contains("WRONG CODE"), "Building %d the keypad shows the wrong-code message" % building)

	await _tap_key(KEY_ESCAPE)
	_check(not main.keypad_open, "Building %d Esc closes the keypad" % building)
	_check(not main.vault_opened, "Building %d Esc does not open the vault" % building)
	await _tap_e()
	_check(main.keypad_open, "Building %d E opens the keypad again after Esc" % building)
	await _tap_key(KEY_ESCAPE)


func test_vault_with_clue_and_correct_code(building: int) -> void:
	await _start_building(building)
	var clue: Dictionary = main.vault_clues[0]
	main.show_floor_now(int(clue["floor"]))
	_freeze_watchers()
	main.player.global_position = clue["pos"]
	await _tap_e()
	_check(main.code_found, "Building %d the clue is read with E before the vault" % building)

	_freeze_watchers()
	main.mask_up()
	main.show_floor_now(3)
	_freeze_watchers()
	main.player.global_position = main.grand_vault.global_position
	await _tap_e()
	var found := "VAULT CODE: %s" % VaultCode.format_code(main.vault_code)
	_check(main.keypad_open, "Building %d tapping E opens the keypad after the clue was read" % building)
	_check(main.keypad.code_note_text() == found, "Building %d keypad note shows the found code" % building)

	var cash_before: int = main.player.bag_cash
	var alarm_before: bool = main.alarm_started
	await _type_code(main.vault_code)
	_check(main.keypad.entry == main.vault_code, "Building %d the correct code can be typed with number keys" % building)
	await _tap_key(KEY_ENTER)
	_check(main.vault_opened, "Building %d the correct code opens the vault" % building)
	_check(not main.keypad_open, "Building %d the correct code closes the keypad" % building)
	_check(main.player.bag_cash == cash_before + int(HeistConfig.VAULT_PAYOUTS[building]), "Building %d the vault pays the building reward" % building)
	_check(main.alarm_started, "Building %d opening the vault starts the alarm" % building)
	_check(alarm_before or main.alarm_started, "Building %d the alarm is running after the vault opens" % building)


func test_hold_e_cracks_and_pickup(building: int) -> void:
	await _start_building(building)
	_freeze_watchers()
	main.mask_up()
	main.show_floor_now(1)
	_freeze_watchers()
	var target = _first_closed_container()
	_check(target != null, "Building %d Floor 1 has a closed container" % building)
	if target == null:
		return
	main.player.global_position = target.global_position
	await _hold_e(target.hold_time + 0.1)
	_check(target.opened, "Building %d holding E still cracks a container" % building)

	main.player.add_loot(0, HeistConfig.BAG_CAPACITY - main.player.bag_slots)
	main.player.take_greed_carry({"kind": "cash", "name": "Cash Bundle", "cash": 250, "slots": 1, "tier": 1})
	_check(main.player.is_overloaded(), "Building %d the player is carrying a greed item" % building)
	await _tap_key(KEY_G)
	_check(main.dropped_items.size() == 1, "Building %d G drops the greed item" % building)
	if main.dropped_items.is_empty():
		return
	var drop: Node2D = main.dropped_items[0]
	main.player.global_position = drop.global_position
	await _tap_e()
	_check(main.dropped_items.is_empty(), "Building %d tapping E picks up the dropped greed item" % building)
	_check(main.player.is_overloaded(), "Building %d the picked-up greed item is carried again" % building)


func test_van_escape(building: int) -> void:
	await _start_building(building)
	_freeze_watchers()
	main.mask_up()
	main.show_floor_now(1)
	_freeze_watchers()
	main.player.bag_cash = 0
	main.player.global_position = HeistConfig.VAN_CENTER
	await _tap_e()
	_check(main.get_phase_name() != "ESCAPED" and main.get_phase_name() != "RUN_COMPLETE", "Building %d E at the van with no loot does not escape" % building)
	_check(main.hud.message_label.text == "GRAB SOME LOOT FIRST", "Building %d the van says GRAB SOME LOOT FIRST" % building)

	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	await _tap_e()
	if building >= 3:
		_check(main.get_phase_name() == "RUN_COMPLETE", "Building %d tapping E at the van completes the run" % building)
	else:
		_check(main.get_phase_name() == "ESCAPED", "Building %d tapping E at the van escapes" % building)


func _start_building(building: int) -> void:
	if main.paused:
		main.set_paused(false)
	if main.keypad_open:
		main.close_keypad()
	main.run_state.job_number = building
	main.start_job_with_seed(70)
	await physics_frame
	_freeze_watchers()
	_release_all()


func _first_closed_container() -> Node2D:
	for container in main.containers:
		if container != null and is_instance_valid(container) and not container.opened:
			return container
	return null


func _type_code(code: String) -> void:
	for ch in code:
		await _tap_key(KEY_0 + int(ch))


func _tap_e() -> void:
	await _press_key(KEY_E)
	main.simulate(1.0 / 60.0)
	await _release_key(KEY_E)


func _hold_e(seconds: float) -> void:
	await _press_key(KEY_E)
	var left := seconds
	while left > 0.0:
		var dt := minf(1.0 / 60.0, left)
		main.simulate(dt)
		await physics_frame
		left -= dt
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
