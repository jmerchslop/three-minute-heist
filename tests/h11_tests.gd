extends SceneTree

## Headless checks for H11 one full-code Vault Code Clue.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H11 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await test_one_clue_placement()
	await test_seed_keeps_spot_and_uses_both_floors()
	await test_reading_reveals_full_code()
	await test_hud_and_keypad_notes()
	await test_guess_wrong_code_restart_and_escape()
	_free_main()


func test_one_clue_placement() -> void:
	await load_main()
	for building in [1, 2, 3]:
		main.run_state.job_number = building
		main.reset_heist()
		_check(main.vault_clues.size() == 1, "Building %d has exactly 1 Vault Code Clue" % building)
		var clue: Dictionary = main.vault_clues[0]
		var floor_n := int(clue["floor"])
		_check(floor_n == 1 or floor_n == 2, "Building %d clue is on Floor 1 or Floor 2" % building)
		_check(floor_n != 3, "Building %d clue is never on Floor 3" % building)
		var spots: Array = Layouts.for_floor(building, floor_n).get("clue_spots", [])
		var on_spot := false
		for spot in spots:
			if Vector2(spot).distance_to(clue["pos"]) < 0.5:
				on_spot = true
		_check(on_spot, "Building %d clue sits on a candidate clue spot" % building)
		for check_floor in [1, 2, 3]:
			main.show_floor_now(check_floor)
			var expected := 1 if check_floor == floor_n else 0
			_check(main.clue_nodes.size() == expected, "Building %d Floor %d spawns only the chosen clue" % [building, check_floor])
			if check_floor != floor_n:
				for spot in Layouts.for_floor(building, check_floor).get("clue_spots", []):
					_check(not _has_clue_at(spot), "Building %d unused spot on Floor %d has no clue marker" % [building, check_floor])


func test_seed_keeps_spot_and_uses_both_floors() -> void:
	await load_main()
	main.run_state.set_run_seed(4242)
	main.reset_heist()
	var first_floor := int(main.vault_clues[0]["floor"])
	var first_pos: Vector2 = main.vault_clues[0]["pos"]
	main.reset_heist()
	_check(int(main.vault_clues[0]["floor"]) == first_floor and main.vault_clues[0]["pos"] == first_pos, "R keeps the clue spot")
	main.run_state.set_run_seed(4242)
	main.reset_heist()
	_check(int(main.vault_clues[0]["floor"]) == first_floor and main.vault_clues[0]["pos"] == first_pos, "the same run seed gives the same clue spot")
	var saw_floor1 := false
	var saw_floor2 := false
	for seed in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 20, 40, 80, 160, 320, 640, 1280, 2560]:
		main.run_state.set_run_seed(seed)
		main.run_state.job_number = 1
		main.reset_heist()
		if int(main.vault_clues[0]["floor"]) == 1:
			saw_floor1 = true
		if int(main.vault_clues[0]["floor"]) == 2:
			saw_floor2 = true
	_check(saw_floor1 and saw_floor2, "across several seeds the clue lands on both Floor 1 and Floor 2")


func test_reading_reveals_full_code() -> void:
	await load_main()
	var clue: Dictionary = main.vault_clues[0]
	main.show_floor_now(int(clue["floor"]))
	_freeze_watchers()
	main.player.global_position = clue["pos"]
	_check(main._try_read_clue(), "the clue can be read during CASING")
	_check(main.get_phase_name() == "CASING", "reading the clue does not start the alarm")
	_check(main.code_found, "reading the clue sets the found state")
	await _await_toast_contains(VaultCode.format_code(main.vault_code))
	_check(main.current_toast_text().contains(VaultCode.format_code(main.vault_code)), "the read toast contains the full code")
	main.mask_up()
	_check(main._try_read_clue(), "the clue can be read when criminal")
	_check(not main.alarm_started, "reading the clue while criminal does not start the alarm")


func test_hud_and_keypad_notes() -> void:
	await load_main()
	_check(main._vault_tracker_text() == "VAULT CODE: ???", "HUD note shows VAULT CODE: ??? before the clue is read")
	var clue: Dictionary = main.vault_clues[0]
	main.show_floor_now(int(clue["floor"]))
	main.player.global_position = clue["pos"]
	main._try_read_clue()
	var shown := "VAULT CODE: %s" % VaultCode.format_code(main.vault_code)
	_check(main._vault_tracker_text() == shown, "HUD note shows the actual code after the clue is read")
	main.show_floor_now(3)
	main.mask_up()
	main.player.global_position = main.grand_vault.global_position
	main._try_open_keypad()
	_check(main.keypad.code_note_texture() == ArtPack.VAULT_CODE_NOTE, "keypad code note uses ui_vault_code_note")
	_check(main.keypad.code_note_text() == shown, "keypad note shows the found code")
	_check(not main.keypad.has_known_line(), "the old KNOWN line is gone")
	main.close_keypad()
	_check(main.submit_vault_code(main.vault_code), "the correct code opens the vault after the clue was read")
	_check(main._vault_tracker_text() == "VAULT: OPEN", "HUD note shows VAULT: OPEN after the vault is cracked")
	_check(main.player.bag_cash == int(HeistConfig.VAULT_PAYOUTS[1]), "the vault awards the building payout")
	_check(main.alarm_started, "cracking the vault starts the alarm if it had not started")

	await load_main()
	main.show_floor_now(3)
	main.mask_up()
	main.player.global_position = main.grand_vault.global_position
	main._try_open_keypad()
	_check(main.keypad.code_note_text() == "CODE UNKNOWN", "keypad note shows CODE UNKNOWN when the clue was not read")
	main.keypad.type_digit(1)
	_check(main.keypad.entry == "1", "the keypad still accepts input when the code is unknown")
	main.close_keypad()
	_check(main.submit_vault_code(main.vault_code), "a correct guess opens the vault without reading the clue")
	_check(main.vault_opened, "a correct guess opens the vault")
	_check(main.code_found, "a correct guess marks the code as found")
	_check(main.player.bag_cash == int(HeistConfig.VAULT_PAYOUTS[1]), "a correct guess awards the vault payout")
	_check(main.alarm_started, "a correct guess starts the alarm if it had not started")


func test_guess_wrong_code_restart_and_escape() -> void:
	await load_main()
	main.show_floor_now(3)
	main.mask_up()
	main.player.global_position = main.grand_vault.global_position
	main._try_open_keypad()
	var wrong := "000" if main.vault_code != "000" else "123"
	_check(not main.submit_vault_code(wrong), "a wrong code is rejected")
	_check(main.vault_ping_left > 0.0, "a wrong code sends the 220 px alert ping")
	_check(not main.vault_opened, "a wrong code does not lock the vault")
	var guard = main.guards[0]
	guard.global_position = main.grand_vault.global_position + Vector2(40.0, 0.0)
	main._wrong_vault_code()
	_check(guard.investigating, "a Floor 3 guard within 220 px investigates the vault")
	main.close_keypad()

	await load_main()
	var code: String = main.vault_code
	var floor_n := int(main.vault_clues[0]["floor"])
	var pos: Vector2 = main.vault_clues[0]["pos"]
	main.vault_clues[0]["read"] = true
	main.code_found = true
	main.reset_heist()
	_check(main.vault_code == code, "R keeps the vault code")
	_check(int(main.vault_clues[0]["floor"]) == floor_n and main.vault_clues[0]["pos"] == pos, "R keeps the clue spot")
	_check(not bool(main.vault_clues[0]["read"]), "R resets the clue to unread")
	_check(main._vault_tracker_text() == "VAULT CODE: ???", "R resets the HUD note to VAULT CODE: ???")

	await load_main()
	main.mask_up()
	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	await physics_frame
	await physics_frame
	_check(main.try_escape(), "escaping at the Floor 1 van works without cracking the vault")
	_check(not main.vault_opened, "escaping does not require the vault")


func _has_clue_at(spot: Vector2) -> bool:
	for clue in main.clue_nodes:
		if clue.global_position.distance_to(spot) < 0.5:
			return true
	return false


func _freeze_watchers() -> void:
	for guard in main.guards:
		guard.frozen = true
	for camera in main.cameras:
		camera.frozen = true


func _await_toast_contains(piece: String) -> void:
	for i in 240:
		main.simulate(1.0 / 60.0)
		if main.current_toast_text().contains(piece):
			return
		await process_frame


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
