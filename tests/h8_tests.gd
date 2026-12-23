extends SceneTree

## Headless checks for H8 floors, stairs, and the reverse escape.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H8 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await test_nine_floors_load()
	await test_floor1_matches_old_layouts()
	await test_stair_transitions()
	await test_stair_cooldown_and_grace()
	await test_van_only_on_floor1()
	await test_floor_state_persists()
	await test_shared_alarm_and_criminal()
	await test_floor_counts_and_guards_stay()
	await test_floor3_restricted_buffer()
	await test_floor_label_and_escape_callout()
	await test_restart_and_seeds()
	await test_escape_flow()
	_free_main()


func test_nine_floors_load() -> void:
	await load_main()
	for building in [1, 2, 3]:
		for floor_n in [1, 2, 3]:
			var layout: Dictionary = Layouts.for_floor(building, floor_n)
			_check(layout["walls"].size() > 0, "Building %d floor %d has walls" % [building, floor_n])
			_check(layout["slots"].size() == 5, "Building %d floor %d has 5 safe slots" % [building, floor_n])
			_check(layout.has("drawer_a") and layout.has("drawer_b") and layout.has("drawer_c"), "Building %d floor %d has 3 drawers" % [building, floor_n])
			var stairs: Array = layout.get("stairs", [])
			if floor_n == 1:
				_check(stairs.size() == 1 and str(stairs[0]["dir"]) == "up", "Building %d floor 1 has one UP stair" % building)
			elif floor_n == 2:
				_check(stairs.size() == 2, "Building %d floor 2 has DOWN and UP stairs" % building)
				_check(stairs[0]["pos"].distance_to(stairs[1]["pos"]) >= HeistConfig.STAIR_MIN_SEPARATION, "Building %d floor 2 stairs are far apart" % building)
			else:
				_check(stairs.size() == 1 and str(stairs[0]["dir"]) == "down", "Building %d floor 3 has one DOWN stair" % building)
			for stair in stairs:
				var clear := true
				for key in ["drawer_a", "drawer_b", "drawer_c"]:
					if stair["pos"].distance_to(layout[key]) < HeistConfig.STAIR_CLEARANCE:
						clear = false
				for slot in layout["slots"]:
					if stair["pos"].distance_to(slot["pos"]) < HeistConfig.STAIR_CLEARANCE:
						clear = false
				if layout.has("shortcut"):
					var shortcut: Dictionary = layout["shortcut"]
					if shortcut.has("pos") and stair["pos"].distance_to(shortcut["pos"]) < HeistConfig.STAIR_CLEARANCE:
						clear = false
				_check(clear, "Building %d floor %d stairs stay clear of loot and shortcuts" % [building, floor_n])


func test_floor1_matches_old_layouts() -> void:
	await load_main()
	_check(Layouts.for_floor(1, 1)["spawn"] == HeistConfig.PLAYER_SPAWN, "Corner Bank Floor 1 keeps the player start")
	_check(Layouts.for_floor(1, 1)["shortcut"]["kind"] == "latch", "Corner Bank Floor 1 keeps the latch")
	_check(Layouts.for_floor(2, 1)["shortcut"]["kind"] == "breaker", "Art Gallery Floor 1 keeps the breaker")
	_check(Layouts.for_floor(3, 1)["shortcut"]["kind"] == "vents", "Vault HQ Floor 1 keeps the vents")
	_check(main.van.visible and main.floor_number == 1, "Floor 1 still has the van zone")
	_check(main.player.global_position == Layouts.for_floor(1, 1)["spawn"], "Floor 1 starts at the old spawn")


func test_stair_transitions() -> void:
	await load_main()
	for building in [1, 2, 3]:
		main.run_state.job_number = building
		main.reset_heist()
		await _climb(building, 1, 2)
		await _climb(building, 2, 3)
		await _climb(building, 3, 2)
		await _climb(building, 2, 1)


func test_stair_cooldown_and_grace() -> void:
	await load_main()
	await _use_stair_to(2)
	_check(main.stair_cooldown_left > 0.0, "arriving starts the 0.5 s stair cooldown")
	var down = main.stair_nodes[0]
	main.player.global_position = down.global_position
	_check(not main._try_use_stairs(), "cooldown blocks an immediate return")
	_check(main.arrival_grace_left > 0.0, "arrival grace is active")
	_check(not main.is_detection_allowed(), "arrival grace stops detection")
	await _simulate_seconds(HeistConfig.STAIR_GRACE + 0.05)
	_check(main.arrival_grace_left <= 0.0, "arrival grace ends after 0.8 s")


func test_van_only_on_floor1() -> void:
	await load_main()
	for building in [1, 2, 3]:
		main.run_state.job_number = building
		main.reset_heist()
		_check(main.van.visible, "Building %d Floor 1 has the van" % building)
		main.show_floor_now(2)
		_check(not main.van.visible, "Building %d Floor 2 has no van" % building)
		main.show_floor_now(3)
		_check(not main.van.visible, "Building %d Floor 3 has no van" % building)


func test_floor_state_persists() -> void:
	await load_main()
	main.show_floor_now(2)
	main.mask_up()
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.finish_container(drawer)
	main.player.take_greed_carry({"kind": LootContainer.Kind.DRAWER, "cash": 200, "slots": 1})
	main.drop_greed()
	main.scouted["cable"] = true
	main.show_floor_now(3)
	main.show_floor_now(2)
	_check(main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0].opened, "opened containers stay open after leaving the floor")
	_check(main.dropped_items.size() == 1, "dropped greed items stay on the floor where they were dropped")
	_check(main.scouted.get("cable", false), "scouted memory stays saved for that floor")

	main.show_floor_now(1)
	main.mask_up()
	var latch = main.shortcuts[0]
	latch.mark_used()
	main.show_floor_now(2)
	main.show_floor_now(1)
	_check(main.shortcuts[0].used, "used shortcuts stay active after leaving Floor 1")


func test_shared_alarm_and_criminal() -> void:
	await load_main()
	main.show_floor_now(2)
	main.mask_up()
	main.start_alarm()
	var started: float = main.countdown
	main.show_floor_now(3)
	_check(main.get_phase_name() == "ALARM", "alarm started on one floor is active on the other floors")
	await _simulate_seconds(0.4)
	_check(main.countdown < started, "the shared countdown keeps ticking across floor changes")

	main.reset_heist()
	main.show_floor_now(2)
	main.mask_up()
	main.show_floor_now(3)
	_check(main.get_phase_name() == "MASKED_UP", "going criminal on one floor keeps the building criminal")
	_check(main.player.masked, "the criminal mask stays on after changing floors")


func test_floor_counts_and_guards_stay() -> void:
	await load_main()
	for building in [1, 2, 3]:
		main.run_state.job_number = building
		main.reset_heist()
		for floor_n in [1, 2, 3]:
			main.show_floor_now(floor_n)
			_check(main.guards.size() == int(HeistConfig.FLOOR_GUARDS[building][floor_n - 1]), "Building %d floor %d guard count matches" % [building, floor_n])
			_check(main.cameras.size() == int(HeistConfig.FLOOR_CAMERAS[building][floor_n - 1]), "Building %d floor %d camera count matches" % [building, floor_n])
			if main.guards.size() > 0:
				var before: Vector2 = main.guards[0].global_position
				main.guards[0].waypoint_index = 1
				main.show_floor_now(1 if floor_n != 1 else 2)
				main.show_floor_now(floor_n)
				_check(main.guards[0].waypoint_index == 1, "Building %d floor %d guards stay on their floor" % [building, floor_n])
				_check(main.guards[0].global_position.distance_to(before) < 400.0, "Building %d floor %d guard is restored on that floor" % [building, floor_n])


func test_floor3_restricted_buffer() -> void:
	await load_main()
	main.show_floor_now(3)
	var down_stair: Dictionary = {}
	for stair in main.current_layout.get("stairs", []):
		if str(stair["dir"]) == "down":
			down_stair = stair
	_check(not down_stair.is_empty(), "Floor 3 has a DOWN stair")
	_check(not main.map.is_restricted(down_stair["pos"]), "Floor 3 DOWN stair is public")
	_check(not main.map.is_restricted(down_stair["pos"] + Vector2(60.0, 0.0)), "Floor 3 landing buffer stays public 60 px from the stairs")
	_check(main.map.is_restricted(Vector2(640.0, 340.0)), "Floor 3 is restricted outside the landing buffer")


func test_floor_label_and_escape_callout() -> void:
	await load_main()
	_check(main.hud.job_label.text == "CORNER BANK - FLOOR 1/3", "floor label shows the building and floor")
	main.show_floor_now(2)
	_check(main.hud.job_label.text == "CORNER BANK - FLOOR 2/3", "floor label updates on Floor 2")
	_check(not main._escape_callout_visible(), "escape callout stays hidden during CASING")
	main.mask_up()
	_check(not main._escape_callout_visible(), "escape callout stays hidden with $0")
	main.player.add_loot(200, 1)
	_check(main._escape_callout_visible(), "escape callout shows when criminal on Floor 2 with cash")
	main.show_floor_now(1)
	_check(not main._escape_callout_visible(), "escape callout hides on Floor 1")


func test_restart_and_seeds() -> void:
	await load_main()
	var seed_a: int = main.run_state.floor_seed(1, 2)
	main.show_floor_now(2)
	var main_pos: Vector2 = main.current_layout["main_safe"]
	main.reset_heist()
	_check(main.floor_number == 1 and main.get_phase_name() == "CASING", "R restarts the building on Floor 1 in CASING")
	main.show_floor_now(2)
	_check(main.current_layout["main_safe"] == main_pos, "R keeps the same floor shuffles")
	_check(main.run_state.floor_seed(1, 2) == seed_a, "the same run seed gives the same floor shuffle")


func test_escape_flow() -> void:
	await load_main()
	main.mask_up()
	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	await _wait_physics()
	_check(main.try_escape(), "Floor 1 van escape succeeds")
	await _simulate_seconds(HeistConfig.ESCAPE_BANNER_TIME + 0.05)
	_check(main.get_phase_name() == "SHOP", "escaping Building 1 opens the shop")
	main.go_to_next_heist()
	_check(main.floor_number == 1 and main.get_phase_name() == "CASING", "NEXT HEIST loads the next building on Floor 1")

	main.run_state.job_number = 3
	main.reset_heist()
	main.mask_up()
	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	await _wait_physics()
	_check(main.try_escape(), "Building 3 Floor 1 escape succeeds")
	_check(main.get_phase_name() == "RUN_COMPLETE", "escaping Building 3 shows RUN COMPLETE")


func _climb(building: int, from_floor: int, to_floor: int) -> void:
	main.show_floor_now(from_floor)
	var stair = null
	for node in main.stair_nodes:
		var data: Dictionary = node.get_meta("data")
		if int(data["to_floor"]) == to_floor:
			stair = node
			break
	_check(stair != null, "Building %d floor %d has a stair to floor %d" % [building, from_floor, to_floor])
	if stair == null:
		return
	main.stair_cooldown_left = 0.0
	main.player.global_position = stair.global_position
	var landing: Vector2 = stair.get_meta("data")["landing"]
	_check(main._try_use_stairs(), "Building %d stair from %d to %d starts" % [building, from_floor, to_floor])
	await _simulate_seconds(HeistConfig.STAIR_FADE_TIME * 2.0 + 0.05)
	_check(main.floor_number == to_floor, "Building %d arrives on floor %d" % [building, to_floor])
	_check(main.player.global_position.distance_to(landing) < 1.0, "Building %d lands on the matching stair landing" % building)


func _use_stair_to(to_floor: int) -> void:
	var stair = null
	for node in main.stair_nodes:
		if int(node.get_meta("data")["to_floor"]) == to_floor:
			stair = node
	main.player.global_position = stair.global_position
	main._try_use_stairs()
	await _simulate_seconds(HeistConfig.STAIR_FADE_TIME * 2.0 + 0.05)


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
	main._refresh_hud()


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
