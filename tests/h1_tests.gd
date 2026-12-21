extends SceneTree

## Headless H1 checks. Run with:
## godot --headless --path . --script res://tests/h1_tests.gd

const HeistConfig = preload("res://scripts/heist_config.gd")

var passed := 0
var failed := 0
var main: Node2D


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	print("=== H1 tests start ===")
	await _boot_main()
	_test_boot_state()
	await _test_wired_safe_starts_alarm()
	await _boot_main()
	_test_prep_detection_starts_alarm()
	_test_countdown_starts_at_180()
	_test_countdown_zero_outside_van_is_busted()
	await _boot_main()
	await physics_frame
	await physics_frame
	_test_clue_assignment()
	_test_loot_values_slots_and_bag_full()
	_test_sneak_fills_slower_than_walk()
	_test_walls_block_vision()
	await _boot_main()
	_test_full_detection_after_alarm_is_busted()
	await _boot_main()
	_test_escape_with_cash_and_refuse_zero()
	await _boot_main()
	_test_restart_resets_start_state()
	print("=== H1 tests done: %d passed, %d failed ===" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _boot_main() -> void:
	if main != null and is_instance_valid(main):
		main.queue_free()
		await process_frame
	var packed: PackedScene = load("res://scenes/main.tscn")
	_check(packed != null, "main scene loads")
	main = packed.instantiate()
	root.add_child(main)
	await process_frame
	main.set_physics_process(false)


func _check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: ", label)
	else:
		failed += 1
		print("FAIL: ", label)


func _test_boot_state() -> void:
	_check(main != null, "main scene boots")
	_check(main.phase == main.Phase.PREP, "starts in prep phase")
	_check(main.player.bag_slots == 0, "bag starts at 0")
	_check(main.hud.bag_label.text == "BAG 0/4", "HUD shows BAG 0/4")
	_check(main.hud.phase_label.text == "PREP - FIND THE LOOT", "HUD shows PREP - FIND THE LOOT")
	_check(main.countdown_running == false, "no countdown is running in prep")
	_check(main.hud.countdown_label.visible == false, "countdown HUD is hidden in prep")
	_check(main.containers.size() == 8, "all 8 containers spawned")
	_check(main.guards.size() == 3, "3 guards spawned")


func _test_wired_safe_starts_alarm() -> void:
	var wired: Node2D = main.get_container("wired_main")
	var result: String = main.finish_container(wired)
	_check(result == "opened", "wired safe can be finished")
	_check(main.phase == main.Phase.ALARM, "finishing wired safe starts alarm")
	_check(main.alarm_started, "alarm_started flag is set by wired safe")
	_check(main.countdown_running, "countdown runs after wired safe alarm")


func _test_prep_detection_starts_alarm() -> void:
	main.player.detection = 0.0
	main.player.sneaking = false
	# Force a full meter while still in prep.
	main.player.detection = 1.0
	main._update_detection(0.0)
	_check(main.phase == main.Phase.ALARM, "full detection in prep starts alarm")
	_check(is_equal_approx(main.player.detection, 0.0), "meter resets after prep spot")


func _test_countdown_starts_at_180() -> void:
	_check(is_equal_approx(main.countdown_left, HeistConfig.COUNTDOWN_SECONDS), "countdown starts at 180.0 s")
	_check(main.hud.countdown_label.text == "3:00", "countdown HUD starts at 3:00")


func _test_countdown_zero_outside_van_is_busted() -> void:
	main.player.global_position = HeistConfig.PLAYER_SPAWN
	main.countdown_left = 0.05
	main.tick_game(0.10)
	_check(main.phase == main.Phase.BUSTED, "countdown reaching 0 outside the van is BUSTED")
	_check(main.hud.result_title.text == "BUSTED", "BUSTED screen is shown")


func _test_clue_assignment() -> void:
	_check(main.map.cable_ends_at_wired_safe(), "cable trail ends at the main wired safe")
	var cable_end: Vector2 = main.map.cable_points[main.map.cable_points.size() - 1]
	_check(cable_end.distance_to(main.get_container("wired_main").global_position) <= 1.0, "cable end matches wired safe position")

	var watch: CharacterBody2D = main.get_watch_guard()
	_check(watch != null, "watch-post guard exists")
	_check(is_equal_approx(watch.watch_pause, HeistConfig.GUARD_WATCH_PAUSE), "watch-post guard pauses 2.5 s")
	var watch_index := -1
	for i in watch.pause_times.size():
		if is_equal_approx(watch.pause_times[i], HeistConfig.GUARD_WATCH_PAUSE):
			watch_index = i
			break
	_check(watch_index >= 0, "watch patrol has a 2.5 s waypoint")
	if watch_index >= 0:
		var post: Vector2 = watch.waypoints[watch_index]
		_check(post.distance_to(HeistConfig.HIGH_TIER_WATCH_POS) <= 50.0, "watch post is in front of a high-tier safe")
		_check(watch.face_targets[watch_index].distance_to(HeistConfig.HIGH_TIER_WATCH_POS) <= 1.0, "watch guard faces the high-tier safe")

	_check(main.map.gold_dust_in_front_of(HeistConfig.HIGH_TIER_GOLD_POS), "gold dust sits in front of the other high-tier safe")
	_check(main.get_container("high_tier_gold").global_position.distance_to(HeistConfig.GOLD_DUST_POS) <= 50.0, "gold dust is next to the gold high-tier safe")
	_check(main.decoys_have_no_clues(), "decoy safes have no clues")
	_check(main.get_container("decoy_a").is_safe_look() and main.get_container("high_tier_watch").is_safe_look(), "decoys look like high-tier safes")
	_check(main.get_container("decoy_a").cash == HeistConfig.DECOY_CASH, "decoy cash is the decoy value")
	_check(main.get_container("high_tier_watch").cash == HeistConfig.HIGH_TIER_CASH, "high-tier cash is the high-tier value")


func _test_loot_values_slots_and_bag_full() -> void:
	var drawer: Node2D = main.get_container("drawer_a")
	var decoy: Node2D = main.get_container("decoy_a")
	var high: Node2D = main.get_container("high_tier_watch")
	var wired: Node2D = main.get_container("wired_main")
	_check(drawer.cash == 200 and drawer.slots == 1 and is_equal_approx(drawer.hold_time, 0.6) and not drawer.wired, "drawer loot values")
	_check(decoy.cash == 150 and decoy.slots == 1 and is_equal_approx(decoy.hold_time, 1.0) and not decoy.wired, "decoy loot values")
	_check(high.cash == 1200 and high.slots == 1 and is_equal_approx(high.hold_time, 1.5) and not high.wired, "high-tier loot values")
	_check(wired.cash == 2500 and wired.slots == 2 and is_equal_approx(wired.hold_time, 2.5) and wired.wired, "wired safe loot values")
	_check(HeistConfig.BAG_CAPACITY == 4, "bag capacity is 4")

	_check(main.finish_container(main.get_container("drawer_a")) == "opened", "open drawer A")
	_check(main.phase == main.Phase.PREP, "opening a drawer in prep does not start the alarm")
	_check(main.finish_container(main.get_container("drawer_b")) == "opened", "open drawer B")
	_check(main.finish_container(main.get_container("drawer_c")) == "opened", "open drawer C")
	_check(main.finish_container(main.get_container("decoy_a")) == "opened", "open decoy A")
	_check(main.player.bag_slots == 4, "bag is full at 4/4")
	_check(main.hud.bag_label.text == "BAG 4/4", "HUD shows BAG 4/4")
	var blocked: Node2D = main.get_container("decoy_b")
	_check(main.finish_container(blocked) == "bag_full", "full bag reports BAG FULL")
	_check(blocked.opened == false, "BAG FULL leaves the container closed")
	_check(main.hud.hint_label.text == "BAG FULL", "BAG FULL label is shown")
	_check(main.player.cash == 200 * 3 + 150, "cash sums opened drawer and decoy loot")


func _test_sneak_fills_slower_than_walk() -> void:
	main.player.detection = 0.0
	main.player.sneaking = false
	main.player.apply_detection(0.6, true)
	var walk_fill: float = main.player.detection
	main.player.detection = 0.0
	main.player.sneaking = true
	main.player.apply_detection(0.6, true)
	var sneak_fill: float = main.player.detection
	_check(walk_fill > sneak_fill, "sneaking fills detection slower than normal speed")
	_check(is_equal_approx(walk_fill, 0.6 / HeistConfig.DETECT_FILL_NORMAL), "normal fill matches 1.2 s")
	_check(is_equal_approx(sneak_fill, 0.6 / HeistConfig.DETECT_FILL_SNEAK), "sneak fill matches 2.4 s")
	main.player.sneaking = false
	main.player.detection = 1.0
	main.player.apply_detection(1.5, false)
	_check(is_equal_approx(main.player.detection, 0.0), "detection drains fully in 1.5 s")


func _test_walls_block_vision() -> void:
	var guard: CharacterBody2D = main.guards[0]
	# Place the watch guard in the NW room looking through a solid interior wall into the vault.
	guard.global_position = Vector2(450.0, 120.0)
	guard.facing = Vector2.RIGHT
	var blocked_point := Vector2(560.0, 120.0)
	_check(guard.can_see_point(blocked_point) == false, "walls block vision")

	# Same room, clear line of sight, inside the cone.
	guard.global_position = Vector2(250.0, 125.0)
	guard.facing = Vector2.RIGHT
	var open_point := Vector2(340.0, 125.0)
	_check(guard.can_see_point(open_point) == true, "open line of sight inside the cone is visible")


func _test_full_detection_after_alarm_is_busted() -> void:
	main.start_alarm()
	_check(main.phase == main.Phase.ALARM, "alarm is running before second spot")
	main.player.detection = 1.0
	main._update_detection(0.0)
	_check(main.phase == main.Phase.BUSTED, "full detection after the alarm is BUSTED")
	_check(main.hud.result_detail.text.begins_with("LOST:"), "BUSTED screen shows lost cash")


func _test_escape_with_cash_and_refuse_zero() -> void:
	main.player.global_position = HeistConfig.VAN_ZONE.position + HeistConfig.VAN_ZONE.size * 0.5
	_check(main.try_escape() == "need_loot", "escape with $0 is refused")
	_check(main.phase == main.Phase.PREP, "refused escape stays in prep")
	_check(main.hud.hint_label.text == "GRAB SOME LOOT FIRST", "shows GRAB SOME LOOT FIRST")

	main.finish_container(main.get_container("drawer_a"))
	var take: int = main.player.cash
	_check(main.try_escape() == "escaped", "escape at the van with cash succeeds")
	_check(main.phase == main.Phase.ESCAPED, "phase is ESCAPED")
	_check(main.hud.result_title.text == "ESCAPED", "ESCAPED screen is shown")
	_check(main.hud.result_detail.text.contains("TAKE: $%d" % take), "ESCAPED screen shows the right take")


func _test_restart_resets_start_state() -> void:
	main.finish_container(main.get_container("drawer_a"))
	main.start_alarm()
	main.player.global_position = Vector2(700, 300)
	main.player.detection = 0.7
	main.paused = true
	main.reset_heist()
	_check(main.phase == main.Phase.PREP, "R/reset returns to prep")
	_check(main.player.bag_slots == 0 and main.player.cash == 0, "reset clears the bag")
	_check(main.hud.bag_label.text == "BAG 0/4", "reset restores BAG 0/4")
	_check(main.countdown_running == false, "reset stops the countdown")
	_check(main.alarm_started == false, "reset clears the alarm")
	_check(main.player.global_position.distance_to(HeistConfig.PLAYER_SPAWN) <= 0.1, "reset returns the player to spawn")
	_check(main.get_container("drawer_a").opened == false, "reset closes containers")
	_check(is_equal_approx(main.player.detection, 0.0), "reset clears detection")
	_check(main.paused == false, "reset clears pause")
	_check(main.hud.phase_label.text == "PREP - FIND THE LOOT", "reset restores prep HUD")
