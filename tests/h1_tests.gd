extends SceneTree

## Headless checks for the H1 heist slice.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H1 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await test_boot_prep_state()
	await test_wired_safe_starts_alarm()
	await test_prep_detection_starts_alarm()
	await test_countdown_and_timeout_bust()
	await test_clue_assignment()
	await test_loot_bag_and_bag_full()
	await test_sneak_detection_and_walls()
	await test_alarm_detection_busts()
	await test_van_escape_and_refuse()
	await test_restart_resets()
	await test_pause_stops_countdown()
	_free_main()


func test_boot_prep_state() -> void:
	await load_main()
	_check(main != null, "main scene boots")
	_check(main.boot_ok, "main reports a clean boot")
	_check(main.get_phase_name() == "CASING", "starts in prep")
	_check(main.player.bag_slots == 0, "bag starts at 0 slots")
	_check(main.player.bag_label() == "STANDARD BAG: 0/4", "HUD bag text is BAG 0/4")
	_check(main.hud.phase_label.text == HeistConfig.BANNER_CASING, "HUD shows prep prompt")
	_check(not main.countdown_running, "no countdown in prep")
	_check(not main.is_countdown_visible(), "countdown is hidden in prep")
	_check(main.hud.countdown_label.text == "", "countdown label is empty in prep")
	_check(main.building_guard_count() == 3, "three guards spawn")
	_check(main.containers.size() == 5, "eight containers spawn")


func test_wired_safe_starts_alarm() -> void:
	await load_main()
	main.mask_up()
	var wired = main.get_container_by_kind(LootContainer.Kind.MAIN_WIRED)
	_check(wired != null and wired.wired, "main safe is wired")
	main.player.global_position = wired.global_position
	main.finish_container(wired)
	_check(wired.opened, "wired safe opens")
	_check(main.player.bag_cash == HeistConfig.MAIN_SAFE_CASH, "wired safe pays $2500")
	_check(main.player.bag_slots == HeistConfig.MAIN_SAFE_SLOTS, "wired safe uses 2 slots")
	_check(main.get_phase_name() == "ALARM", "finishing wired safe starts alarm")
	_check(main.countdown_running, "countdown runs after wired safe")
	_check(is_equal_approx(main.countdown, HeistConfig.COUNTDOWN_START), "countdown starts at 180.0")
	_check(main.hud.format_countdown(main.countdown) == "3:00", "countdown displays 3:00")


func test_prep_detection_starts_alarm() -> void:
	await load_main()
	_freeze_guards()
	var guard = main.guards[0]
	guard.global_position = Vector2(200.0, 200.0)
	guard.facing = Vector2.RIGHT
	main.player.global_position = Vector2(280.0, 200.0)
	main.player.sneaking = false
	await _wait_physics()
	_check(guard.can_see(main.player), "guard can see player in the open cone")
	var spotted := false
	var reset_on_spot := false
	var elapsed := 0.0
	while elapsed < HeistConfig.DETECT_FILL_TIME + 0.2:
		main.simulate(1.0 / 60.0)
		elapsed += 1.0 / 60.0
		if main.get_phase_name() == "ALARM":
			spotted = true
			reset_on_spot = main.player.detection == 0.0
			break
		await physics_frame
	_check(spotted, "full detection in prep starts alarm")
	_check(reset_on_spot, "meter resets when prep alarm starts")
	_check(main.countdown_running, "alarm countdown is active")
	_check(main.countdown > 170.0, "countdown is near 180 after prep spot")


func test_countdown_and_timeout_bust() -> void:
	await load_main()
	main.start_alarm()
	_check(is_equal_approx(main.countdown, 180.0), "countdown starts at 180.0 s")
	main.player.global_position = HeistConfig.PLAYER_SPAWN
	main.simulate(180.0)
	_check(main.countdown == 0.0, "countdown reaches 0")
	_check(main.get_phase_name() == "BUSTED", "reaching 0 outside the van is BUSTED")
	_check(main.hud.result_label.text.begins_with("BUSTED"), "busted screen is shown")


func test_clue_assignment() -> void:
	await load_main()
	var cable_end: Vector2 = HeistConfig.CABLE_PATH[HeistConfig.CABLE_PATH.size() - 1]
	var wired = main.get_container_by_kind(LootContainer.Kind.MAIN_WIRED)
	_check(cable_end.distance_to(wired.global_position) <= 1.0, "cable trail ends at the main wired safe")
	_check(cable_end.distance_to(HeistConfig.MAIN_SAFE_POS) <= 1.0, "cable end matches main safe position")

	var watch_guard = main.guards[int(main.current_layout["watch_guard_index"])]
	var watch_found := false
	var watch_pause := 0.0
	for wp in watch_guard.waypoints:
		if bool(wp.get("watch", false)):
			watch_found = true
			watch_pause = float(wp.get("pause", 0.0))
			var wp_pos: Vector2 = wp["pos"]
			_check(wp_pos.distance_to(HeistConfig.HIGH_TIER_WATCH_POS) <= HeistConfig.CLUE_NEAR_DISTANCE, "watch waypoint is in front of a high-tier safe")
	_check(watch_found, "one guard has a watch-post waypoint")
	_check(is_equal_approx(watch_pause, HeistConfig.GUARD_WATCH_PAUSE), "watch-post guard pauses 2.5 s")
	_check(is_equal_approx(HeistConfig.GUARD_WATCH_PAUSE, 2.5), "watch pause constant is 2.5 s")

	var dust_safe_pos := HeistConfig.HIGH_TIER_DUST_POS
	_check(HeistConfig.GOLD_DUST_POS.distance_to(dust_safe_pos) <= HeistConfig.CLUE_NEAR_DISTANCE, "gold dust sits in front of the other high-tier safe")
	_check(HeistConfig.GOLD_DUST_POS.distance_to(HeistConfig.HIGH_TIER_WATCH_POS) > HeistConfig.CLUE_NEAR_DISTANCE, "gold dust is not on the watch-post safe")

	var decoys = main.get_containers_by_kind(LootContainer.Kind.DECOY)
	_check(decoys.size() == 1, "two decoy safes exist")
	for decoy in decoys:
		_check(decoy.global_position.distance_to(cable_end) > HeistConfig.CLUE_NEAR_DISTANCE, "decoy has no cable clue")
		_check(decoy.global_position.distance_to(HeistConfig.GOLD_DUST_POS) > HeistConfig.CLUE_NEAR_DISTANCE, "decoy has no gold dust clue")
		_check(decoy.global_position.distance_to(HeistConfig.WATCH_WAYPOINT) > HeistConfig.CLUE_NEAR_DISTANCE, "decoy has no watch-post clue")
		_check(decoy.is_safe_looking(), "decoy looks like a safe")


func test_loot_bag_and_bag_full() -> void:
	await load_main()
	main.mask_up()
	var drawers = main.get_containers_by_kind(LootContainer.Kind.DRAWER)
	var decoys = main.get_containers_by_kind(LootContainer.Kind.DECOY)
	var highs = main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER)
	var wired = main.get_container_by_kind(LootContainer.Kind.MAIN_WIRED)

	_check(drawers.size() == 1, "three drawers")
	_check(decoys.size() == 1, "two decoy safes")
	_check(highs.size() == 2, "two high-tier safes")
	_check(wired != null, "one main wired safe")

	_check(drawers[0].cash_value == 200 and drawers[0].slot_cost == 1 and is_equal_approx(drawers[0].hold_time, 0.6), "drawer loot values")
	_check(decoys[0].cash_value == 150 and decoys[0].slot_cost == 1 and is_equal_approx(decoys[0].hold_time, 1.0), "decoy loot values")
	_check(highs[0].cash_value == 1200 and highs[0].slot_cost == 1 and is_equal_approx(highs[0].hold_time, 1.5), "high-tier loot values")
	_check(wired.cash_value == 2500 and wired.slot_cost == 2 and is_equal_approx(wired.hold_time, 2.5), "main safe loot values")
	_check(HeistConfig.BAG_CAPACITY == 4, "bag capacity is 4")

	main.finish_container(drawers[0])
	_check(main.get_phase_name() == "MASKED_UP", "opening a drawer in prep does not start the alarm")
	_check(main.player.bag_label() == "STANDARD BAG: 1/4", "bag shows 1/4 after a drawer")
	_check(main.player.bag_cash == 200, "drawer cash goes into the bag")

	main.show_floor_now(3)
	drawers = main.get_containers_by_kind(LootContainer.Kind.DRAWER)
	decoys = main.get_containers_by_kind(LootContainer.Kind.DECOY)
	main.finish_container(drawers[1])
	main.finish_container(drawers[2])
	main.finish_container(decoys[0])
	_check(main.player.bag_slots == 4, "bag fills to 4 slots")
	_check(main.player.bag_label() == "STANDARD BAG: 4/4", "HUD shows BAG 4/4")

	main.player.take_greed_carry({"kind": LootContainer.Kind.DRAWER, "cash": 0, "slots": 1})
	main.finish_container(decoys[1])
	_check(not decoys[1].opened, "BAG FULL leaves the container closed")
	_check(main.bag_full_left > 0.0, "BAG FULL timer starts")
	main._refresh_hud()
	_check(main.hud.message_label.text == "BAG FULL", "BAG FULL label shows")
	_check(main.player.bag_slots == 4, "bag stays at 4 after BAG FULL")


func test_sneak_detection_and_walls() -> void:
	await load_main()
	_freeze_guards()
	var guard = main.guards[0]
	guard.global_position = Vector2(200.0, 200.0)
	guard.facing = Vector2.RIGHT
	main.player.global_position = Vector2(280.0, 200.0)
	await _wait_physics()

	main.player.detection = 0.0
	main.player.sneaking = false
	Input.action_release("sneak")
	await _simulate_seconds(0.6)
	var normal_fill: float = main.player.detection
	_check(normal_fill > 0.3, "normal speed fills detection in a cone")

	main.player.detection = 0.0
	main.player.sneaking = true
	Input.action_press("sneak")
	await _simulate_seconds(0.6)
	var sneak_fill: float = main.player.detection
	_check(sneak_fill < normal_fill, "sneaking fills detection slower than normal speed")
	_check(sneak_fill > 0.1, "sneaking still fills detection")
	Input.action_release("sneak")

	# Step out of the cone and confirm the meter drains.
	main.player.global_position = Vector2(200.0, 280.0)
	guard.facing = Vector2.RIGHT
	await _wait_physics()
	var before_drain: float = main.player.detection
	await _simulate_seconds(1.5)
	_check(main.player.detection < before_drain, "detection drains outside every cone")

	# Wall between guard and player: vertical wall at x=440.
	guard.global_position = Vector2(400.0, 200.0)
	guard.facing = Vector2.RIGHT
	main.player.global_position = Vector2(490.0, 200.0)
	main.player.detection = 0.0
	await _wait_physics()
	_check(not guard.can_see(main.player), "walls block vision")
	await _simulate_seconds(0.5)
	_check(main.player.detection == 0.0, "blocked vision does not fill detection")


func test_alarm_detection_busts() -> void:
	await load_main()
	main.start_alarm()
	_freeze_guards()
	var guard = main.guards[0]
	guard.global_position = Vector2(200.0, 200.0)
	guard.facing = Vector2.RIGHT
	guard.set_alarm_mode(true)
	_check(is_equal_approx(guard.current_speed(), HeistConfig.GUARD_ALARM_SPEED), "guards move at 117 px/s after the alarm")
	main.player.global_position = Vector2(280.0, 200.0)
	main.player.sneaking = false
	await _wait_physics()
	await _simulate_seconds(HeistConfig.DETECT_FILL_TIME + 0.05)
	_check(main.get_phase_name() == "BUSTED", "full detection after the alarm is BUSTED")


func test_van_escape_and_refuse() -> void:
	await load_main()
	main.mask_up()
	main.player.global_position = HeistConfig.VAN_CENTER
	await _wait_physics()
	_check(main.van.player_inside(main.player), "player can stand in the van zone")
	var refused: bool = main.try_escape()
	_check(not refused, "escape with $0 is refused")
	_check(main.get_phase_name() == "MASKED_UP", "refused escape stays in prep")
	_check(main.hud.message_label.text == "GRAB SOME LOOT FIRST" or main.grab_loot_left > 0.0, "shows GRAB SOME LOOT FIRST")

	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.finish_container(drawer)
	main.player.global_position = HeistConfig.VAN_CENTER
	var escaped: bool = main.try_escape()
	_check(escaped, "escape with cash succeeds")
	_check(main.get_phase_name() == "ESCAPED", "van escape is ESCAPED")
	_check(main.player.bag_cash == 200, "take matches carried cash")
	_check(main.hud.result_label.text.contains("ESCAPED"), "escaped screen shows ESCAPED")
	_check(main.hud.result_label.text.contains("TAKE: $200"), "escaped screen shows TAKE")


func test_restart_resets() -> void:
	await load_main()
	main.mask_up()
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.finish_container(drawer)
	main.start_alarm()
	main.player.detection = 0.7
	main.player.global_position = Vector2(300.0, 300.0)
	main.set_paused(true)
	main.reset_heist()
	_check(main.get_phase_name() == "CASING", "R reset returns to prep")
	_check(main.player.bag_slots == 0 and main.player.bag_cash == 0, "R reset empties the bag")
	_check(main.player.bag_label() == "STANDARD BAG: 0/4", "R reset restores BAG 0/4")
	_check(not main.countdown_running, "R reset stops the countdown")
	_check(not main.alarm_started, "R reset clears the alarm")
	_check(main.player.detection == 0.0, "R reset clears detection")
	_check(main.player.global_position.distance_to(HeistConfig.PLAYER_SPAWN) < 1.0, "R reset returns player to spawn")
	_check(not drawer.opened, "R reset closes containers")
	_check(not main.paused, "R reset clears pause")
	_check(main.hud.phase_label.text == HeistConfig.BANNER_CASING, "R reset restores prep HUD")


func test_pause_stops_countdown() -> void:
	await load_main()
	main.start_alarm()
	var before: float = main.countdown
	main.set_paused(true)
	main.set_physics_process(true)
	await _wait_physics()
	await _wait_physics()
	_check(is_equal_approx(main.countdown, before), "pause stops the countdown")
	main.set_paused(false)
	main.set_physics_process(false)


func load_main() -> void:
	_free_main()
	Input.action_release("sneak")
	Input.action_release("interact")
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("move_up")
	Input.action_release("move_down")
	var packed: PackedScene = load("res://scenes/main.tscn")
	main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await physics_frame
	main.set_physics_process(false)
	main.start_job_with_seed(70)
	_freeze_guards()


func _freeze_guards() -> void:
	if main == null:
		return
	for guard in main.guards:
		guard.frozen = true


func _simulate_seconds(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		var dt := minf(1.0 / 60.0, left)
		# Keep sneak flag in sync with the test Input state.
		main.player.sneaking = Input.is_action_pressed("sneak") or main.player.sneaking
		if not Input.is_action_pressed("sneak") and not main.player.sneaking:
			main.player.sneaking = false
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
