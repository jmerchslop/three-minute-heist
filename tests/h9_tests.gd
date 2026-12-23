extends SceneTree

## Headless checks for H9 Grand Vault codes and code clues.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H9 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await test_vault_codes()
	await test_clue_placement_and_digits()
	await test_reading_clues_and_tracker()
	await test_keypad_open_and_correct_code()
	await test_vault_loot_paths()
	await test_wrong_code_and_timer()
	await test_escape_without_vault_and_restart()
	_free_main()


func test_vault_codes() -> void:
	await load_main()
	main.run_state.set_run_seed(12345)
	main.reset_heist()
	var codes: Array[String] = []
	for building in [1, 2, 3]:
		main.run_state.job_number = building
		main.reset_heist()
		var code: String = main.vault_code
		_check(code.length() == 3, "Building %d vault code has 3 digits" % building)
		_check(code[0] != code[1] or code[1] != code[2], "Building %d vault code is not all the same digit" % building)
		codes.append(code)
	main.run_state.set_run_seed(12345)
	main.run_state.job_number = 1
	main.reset_heist()
	_check(main.vault_code == codes[0], "the same run seed gives the same vault code")
	var kept: String = main.vault_code
	main.reset_heist()
	_check(main.vault_code == kept, "R keeps the vault code")
	main.run_state.set_run_seed(99991)
	main.reset_heist()
	var differed := false
	for seed in [99991, 4242, 8080, 13579, 24680]:
		main.run_state.set_run_seed(seed)
		main.reset_heist()
		if main.vault_code != kept:
			differed = true
			break
	_check(differed, "a different seed can give a different code")
	main.run_state.set_run_seed(777)
	main.reset_heist()
	var other: String = main.vault_code
	_check(other.length() == 3, "another seed still makes a 3-digit code")


func test_clue_placement_and_digits() -> void:
	await load_main()
	for building in [1, 2, 3]:
		main.run_state.job_number = building
		main.reset_heist()
		_check(main.vault_clues.size() == 1, "Building %d has exactly 1 Vault Code Clue" % building)
		var clue: Dictionary = main.vault_clues[0]
		_check(_clue_is_clear(building, clue), "Building %d clue stays clear of loot, stairs, shortcuts, and the van" % building)
		_check(int(clue["floor"]) == 1 or int(clue["floor"]) == 2, "Building %d puts its Vault Code Clue on Floor 1 or Floor 2" % building)
		_check(int(clue["floor"]) != 3, "Building %d has no Vault Code Clue on Floor 3" % building)
		main.show_floor_now(int(clue["floor"]))
		main.player.global_position = clue["pos"]
		_check(main._try_read_clue(), "Building %d clue can be read" % building)
		_check(main.code_found and main._vault_tracker_text() == "VAULT CODE: %s" % VaultCode.format_code(main.vault_code), "Building %d clue reveals the full vault code" % building)


func test_reading_clues_and_tracker() -> void:
	await load_main()
	_check(main._vault_tracker_text() == "VAULT CODE: ???", "HUD note starts as VAULT CODE: ???")
	var clue: Dictionary = main.vault_clues[0]
	main.show_floor_now(int(clue["floor"]))
	main.player.global_position = clue["pos"]
	_check(main._try_read_clue(), "a clue can be read during CASING")
	_check(main.get_phase_name() == "CASING", "reading a clue does not start the alarm")
	_check(main._vault_tracker_text() == "VAULT CODE: %s" % VaultCode.format_code(main.vault_code), "HUD note shows the full code after the clue is read")
	main.mask_up()
	main.player.global_position = clue["pos"]
	_check(main._try_read_clue(), "a clue can be read when criminal")
	_check(not main.alarm_started, "reading a clue while criminal does not start the alarm")


func test_keypad_open_and_correct_code() -> void:
	await load_main()
	main.show_floor_now(3)
	main.player.global_position = main.grand_vault.global_position
	_check(not main._try_open_keypad(), "the keypad cannot open during CASING")
	main.mask_up()
	_check(main._try_open_keypad(), "E at the vault opens the keypad when criminal")
	_check(main.keypad_open, "the keypad is open")
	_check(main.submit_vault_code(main.vault_code), "the correct code opens the vault")
	_check(main.vault_opened, "the vault is open")
	_check(main.player.bag_cash == int(HeistConfig.VAULT_PAYOUTS[1]), "the vault awards the building payout")
	_check(main.alarm_started, "cracking the vault starts the alarm if it had not started")


func test_vault_loot_paths() -> void:
	await load_main()
	main.show_floor_now(3)
	main.mask_up()
	main.player.bag_slots = 4
	main.player.global_position = main.grand_vault.global_position
	main._try_open_keypad()
	main.submit_vault_code(main.vault_code)
	_check(main.player.is_overloaded(), "a full bag turns vault loot into the greed carry")

	await load_main()
	main.show_floor_now(3)
	main.mask_up()
	main.player.bag_slots = 4
	main.player.take_greed_carry({"kind": LootContainer.Kind.DRAWER, "cash": 200, "slots": 1})
	main.player.global_position = main.grand_vault.global_position
	main._try_open_keypad()
	main.submit_vault_code(main.vault_code)
	_check(main.vault_opened, "an overloaded player still opens the vault")
	_check(main.dropped_items.size() == 1, "overloaded vault loot drops at the player's feet")
	_check(main.dropped_items[0].global_position.distance_to(main.player.global_position) < 1.0, "dropped vault loot lands at the player")


func test_wrong_code_and_timer() -> void:
	await load_main()
	main.show_floor_now(3)
	main.mask_up()
	main.start_alarm()
	main.player.global_position = main.grand_vault.global_position
	main._try_open_keypad()
	var before: float = main.countdown
	await _simulate_seconds(0.3)
	_check(main.countdown < before, "the alarm timer keeps ticking while the keypad is open")
	var wrong := "000" if main.vault_code != "000" else "123"
	_check(not main.submit_vault_code(wrong), "a wrong code is rejected")
	_check(main.keypad_open, "a wrong code leaves the keypad open")
	_check(not main.vault_opened, "a wrong code does not lock or open the vault")
	_check(main.vault_ping_left > 0.0, "a wrong code sends the alert ping")
	var guard = main.guards[0]
	guard.global_position = main.grand_vault.global_position + Vector2(40.0, 0.0)
	main._wrong_vault_code()
	_check(guard.investigating, "a Floor 3 guard within 220 px investigates the vault")
	main.close_keypad()
	_check(not main.keypad_open, "Esc or close shuts the keypad")


func test_escape_without_vault_and_restart() -> void:
	await load_main()
	main.mask_up()
	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	await _wait_physics()
	_check(main.try_escape(), "the Floor 1 van escape works without cracking the vault")
	_check(not main.vault_opened, "escaping does not require the vault")

	await load_main()
	var code: String = main.vault_code
	var spots: Array = []
	for clue in main.vault_clues:
		spots.append(clue["pos"])
		clue["read"] = true
	main.vault_opened = true
	main.reset_heist()
	_check(main.vault_code == code, "R keeps the vault code")
	_check(not main.vault_opened, "R closes the vault")
	_check(main._vault_tracker_text() == "VAULT CODE: ???", "R resets the HUD note to VAULT CODE: ???")
	for i in main.vault_clues.size():
		_check(not bool(main.vault_clues[i]["read"]), "R marks clues unread")
		_check(main.vault_clues[i]["pos"] == spots[i], "R keeps the clue spots")


func _clue_is_clear(building: int, clue: Dictionary) -> bool:
	var layout: Dictionary = Layouts.for_floor(building, int(clue["floor"]))
	var pos: Vector2 = clue["pos"]
	for key in ["drawer_a", "drawer_b", "drawer_c"]:
		if pos.distance_to(layout[key]) < 40.0:
			return false
	for slot in layout["slots"]:
		if pos.distance_to(slot["pos"]) < 40.0:
			return false
	for stair in layout.get("stairs", []):
		if pos.distance_to(stair["pos"]) < 40.0:
			return false
	if layout.has("shortcut"):
		var shortcut: Dictionary = layout["shortcut"]
		if shortcut.has("pos") and pos.distance_to(shortcut["pos"]) < 40.0:
			return false
		if shortcut.has("vent_a") and pos.distance_to(shortcut["vent_a"]) < 40.0:
			return false
		if shortcut.has("vent_b") and pos.distance_to(shortcut["vent_b"]) < 40.0:
			return false
	if int(clue["floor"]) == 1 and HeistConfig.VAN_ZONE_RECT.grow(20.0).has_point(pos):
		return false
	for wall in layout.get("walls", []):
		var rect: Rect2 = wall
		if rect.grow(8.0).has_point(pos):
			return false
	return true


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


func _simulate_seconds(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		var dt := minf(1.0 / 60.0, left)
		main.simulate(dt)
		await physics_frame
		left -= dt


func _wait_physics() -> void:
	await physics_frame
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
