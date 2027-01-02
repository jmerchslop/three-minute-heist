extends SceneTree

## Headless checks for the H2 run, shop, jobs, and upgrades.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H2 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await test_new_run_and_job1_matches_h1()
	await test_escape_job1_opens_shop()
	await test_buy_and_unaffordable()
	await test_reroll()
	await test_next_jobs_scale()
	await test_upgrade_effects()
	await test_restart_keeps_run_state()
	await test_busted_starts_new_run()
	await test_job3_run_complete()
	_free_main()


func test_new_run_and_job1_matches_h1() -> void:
	await load_main()
	_check(main.run_state.job_number == 1, "new run starts at Job 1")
	_check(main.run_state.banked_cash == 0, "new run starts with $0 banked")
	_check(main.run_state.owned_upgrades.is_empty(), "new run starts with no upgrades")
	_check(main.building_guard_count() == 3, "Job 1 has 3 guards")
	_check(is_equal_approx(main.guards[0].patrol_speed, 90.0), "Job 1 patrol speed is 90")
	_check(is_equal_approx(main.guards[0].current_speed(), 90.0), "Job 1 guards move at 90 px/s")
	var high = main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER)[0]
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	var wired = main.get_container_by_kind(LootContainer.Kind.MAIN_WIRED)
	_check(high.cash_value == 1200, "Job 1 high-tier pays $1200")
	_check(drawer.cash_value == 200, "Job 1 drawer pays $200")
	_check(wired.cash_value == 2500, "Job 1 main safe pays $2500")
	_check(main.hud.job_label.text == "CORNER BANK - FLOOR 1/3", "HUD shows Job 1 name")
	_check(main.get_phase_name() == "CASING", "Job 1 starts in prep")


func test_escape_job1_opens_shop() -> void:
	await load_main()
	await _escape_with_cash(1200)
	_check(main.get_phase_name() == "ESCAPED", "Job 1 escape shows the escape banner phase")
	_check(main.run_state.banked_cash == 1200, "escaping Job 1 banks carried cash")
	_check(main.hud.result_label.text.contains("ESCAPED - TAKE: $1200"), "escape banner shows the take")
	await _simulate_seconds(HeistConfig.ESCAPE_BANNER_TIME + 0.05)
	_check(main.get_phase_name() == "SHOP", "shop opens after the escape banner")
	_check(main.van_shop.visible, "Getaway Van shop is visible")
	_check(main.van_shop.offers.size() == 3, "shop offers 3 upgrades")
	_check(_offers_are_unique(main.van_shop.offers), "shop offers 3 different upgrades")
	for upgrade_id in main.van_shop.offers:
		_check(not main.run_state.has_upgrade(upgrade_id), "shop offers an unowned upgrade")
	_check(main.van_shop.banked_label.text == "BANKED: $1200", "shop shows banked cash")
	_check(main.van_shop.next_job_label.text == "NEXT JOB: 2/3 - ART GALLERY", "shop previews Job 2")


func test_buy_and_unaffordable() -> void:
	await load_main()
	await _escape_with_cash(1200)
	await _open_shop_from_escape()
	main.run_state.banked_cash = 12000
	main.van_shop.refresh()
	var bought := false
	var bought_id := ""
	var price := 0
	for i in main.van_shop.offers.size():
		var upgrade_id: String = main.van_shop.offers[i]
		price = int(HeistConfig.UPGRADE_DEFS[upgrade_id]["price"])
		if main.run_state.banked_cash >= price:
			bought_id = upgrade_id
			bought = main.van_shop.buy_offer(i)
			break
	_check(bought, "buying an affordable card succeeds")
	_check(main.run_state.has_upgrade(bought_id), "bought upgrade is marked owned")
	_check(main.run_state.banked_cash == 12000 - price, "buying deducts the price")
	_check(main.van_shop.sold[0] or main.van_shop.sold.has(true), "bought card is marked sold")

	main.run_state.banked_cash = 0
	main.van_shop.refresh()
	var blocked := true
	for i in main.van_shop.offers.size():
		if main.van_shop.sold[i]:
			continue
		if main.van_shop.buy_offer(i):
			blocked = false
	_check(blocked, "an unaffordable card cannot be bought")


func test_reroll() -> void:
	await load_main()
	await _escape_with_cash(1200)
	await _open_shop_from_escape()
	main.run_state.banked_cash = 200
	main.van_shop.refresh()
	_check(not main.van_shop.can_reroll(), "reroll is blocked when cash is under $500")
	_check(not main.van_shop.reroll(), "reroll does nothing under $500")
	_check(main.run_state.banked_cash == 200, "blocked reroll does not spend cash")

	main.run_state.banked_cash = 800
	main.van_shop.refresh()
	var before: Array = main.van_shop.offers.duplicate()
	_check(main.van_shop.can_reroll(), "reroll is available with enough cash")
	_check(main.van_shop.reroll(), "reroll succeeds")
	_check(main.run_state.banked_cash == 300, "reroll costs $500")
	_check(main.van_shop.offers.size() == 3, "reroll still offers 3 cards")
	_check(_offers_are_unique(main.van_shop.offers), "reroll offers stay unique")
	_check(before != main.van_shop.offers, "reroll changes the offers")


func test_next_jobs_scale() -> void:
	await load_main()
	await _escape_with_cash(200)
	await _open_shop_from_escape()
	main.go_to_next_heist()
	_check(main.run_state.job_number == 2, "NEXT HEIST loads Job 2")
	_check(main.get_phase_name() == "CASING", "Job 2 starts in prep")
	_check(main.building_guard_count() == 4, "Job 2 has 4 guards")
	_check(is_equal_approx(main.guards[0].patrol_speed, 100.0), "Job 2 patrol speed is 100")
	main.guards[0].set_alarm_mode(true)
	_check(is_equal_approx(main.guards[0].current_speed(), 130.0), "Job 2 alarm speed is 130")
	var high2 = main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER)[0]
	_check(high2.cash_value == 1500, "Job 2 high-tier pays $1500")
	_check(HeistConfig.round_payout(150, 1.25) == 190, "Job 2 decoy payout rounds to nearest $10")
	_check(main.hud.job_label.text == "ART GALLERY - FLOOR 1/3", "HUD shows Job 2 name")
	_check(main.player.bag_label() == "STANDARD BAG: 0/4", "Job 2 bag starts empty")

	await _escape_with_cash(200)
	await _open_shop_from_escape()
	main.go_to_next_heist()
	_check(main.run_state.job_number == 3, "NEXT HEIST loads Job 3")
	_check(main.building_guard_count() == 5, "Job 3 has 5 guards")
	_check(is_equal_approx(main.guards[0].patrol_speed, 110.0), "Job 3 patrol speed is 110")
	main.guards[0].set_alarm_mode(true)
	_check(is_equal_approx(main.guards[0].current_speed(), 143.0), "Job 3 alarm speed is 143")
	var high3 = main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER)[0]
	_check(high3.cash_value == 1800, "Job 3 high-tier pays $1800")
	_check(main.hud.job_label.text == "VAULT HQ - FLOOR 1/3", "HUD shows Job 3 name")


func test_upgrade_effects() -> void:
	await load_main()
	var all_upgrades: Array[String] = [
		HeistConfig.UPGRADE_BIGGER_DUFFEL,
		HeistConfig.UPGRADE_SOFT_SOLES,
		HeistConfig.UPGRADE_LOCKPICK_RIG,
		HeistConfig.UPGRADE_ADRENALINE,
		HeistConfig.UPGRADE_SIGNAL_JAMMER,
		HeistConfig.UPGRADE_BLUEPRINT_LENS,
	]
	main.run_state.owned_upgrades = all_upgrades
	main.run_state.job_number = 1
	main.reset_heist()
	_freeze_guards()

	_check(main.player.bag_capacity == 6, "Bigger Duffel raises bag capacity to 6")
	_check(main.player.bag_label() == "GYM BAG: 0/6", "HUD shows BAG 0/6")
	_check(is_equal_approx(main.player.sneak_speed, 162.0), "Soft Soles raises sneak speed to 162")
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	_check(is_equal_approx(drawer.hold_time, 0.36), "Lockpick Rig shortens crack time to 60%")

	_check(main.map.lens_active, "Blueprint Lens rings are on during prep")
	var lens_targets: Array = main.map.lens_targets()
	_check(lens_targets.has(HeistConfig.HIGH_TIER_WATCH_POS), "lens marks the watch-post high-tier safe")
	_check(lens_targets.has(HeistConfig.HIGH_TIER_DUST_POS), "lens marks the gold-dust high-tier safe")
	_check(lens_targets.has(HeistConfig.MAIN_SAFE_POS), "lens marks the main wired safe")
	_check(not lens_targets.has(HeistConfig.DECOY_POS_A), "lens does not mark decoy A")
	_check(not lens_targets.has(HeistConfig.DECOY_POS_B), "lens does not mark decoy B")

	main.start_alarm()
	_check(is_equal_approx(main.countdown, 210.0), "Signal Jammer starts the countdown at 210")
	_check(main.hud.format_countdown(main.countdown) == "3:30", "jammer countdown displays 3:30")
	_check(not main.map.lens_active, "Blueprint Lens rings vanish when the alarm starts")
	_check(main.player.adrenaline and main.player.alarm_active, "Adrenaline Rush is active during the alarm")

	# Soft Soles: sneak detection fills 35% slower.
	main.reset_heist()
	_freeze_guards()
	var guard = main.guards[0]
	guard.global_position = Vector2(200.0, 200.0)
	guard.facing = Vector2.RIGHT
	main.player.global_position = Vector2(280.0, 200.0)
	await _wait_physics()
	main.player.detection = 0.0
	Input.action_press("sneak")
	await _simulate_seconds(0.6)
	var upgraded_fill: float = main.player.detection
	Input.action_release("sneak")
	var expected := 0.6 / (HeistConfig.DETECT_FILL_TIME_SNEAK / HeistConfig.SOFT_SOLES_DETECT_RATE)
	_check(upgraded_fill < 0.6 / HeistConfig.DETECT_FILL_TIME_SNEAK, "Soft Soles fills sneak detection slower")
	_check(absf(upgraded_fill - expected) < 0.05, "Soft Soles sneak fill matches the 35% slower rate")

	# Adrenaline: alarm-only speed +25%.
	main.reset_heist()
	_freeze_guards()
	var start: Vector2 = main.player.global_position
	Input.action_press("move_right")
	await _simulate_seconds(0.5)
	Input.action_release("move_right")
	var prep_dist: float = main.player.global_position.distance_to(start)
	_check(prep_dist > 100.0 and prep_dist < 120.0, "Adrenaline does not boost prep walk speed")

	main.start_alarm()
	main.player.global_position = HeistConfig.PLAYER_SPAWN
	start = main.player.global_position
	Input.action_press("move_right")
	await _simulate_seconds(0.5)
	Input.action_release("move_right")
	var alarm_dist: float = main.player.global_position.distance_to(start)
	_check(alarm_dist > 130.0, "Adrenaline raises alarm walk speed by 25%")


func test_restart_keeps_run_state() -> void:
	await load_main()
	main.run_state.banked_cash = 900
	var kept: Array[String] = [HeistConfig.UPGRADE_BIGGER_DUFFEL]
	main.run_state.owned_upgrades = kept
	main.reset_heist()
	main.mask_up()
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.finish_container(drawer)
	main.player.global_position = Vector2(300.0, 300.0)
	main.reset_heist()
	_check(main.get_phase_name() == "CASING", "R during a job returns to prep")
	_check(main.run_state.banked_cash == 900, "R during a job keeps banked cash")
	_check(main.run_state.has_upgrade(HeistConfig.UPGRADE_BIGGER_DUFFEL), "R during a job keeps upgrades")
	_check(main.player.bag_cash == 0, "R during a job clears carried cash")
	_check(main.player.bag_label() == "GYM BAG: 0/6", "kept Bigger Duffel still applies after restart")
	_check(not drawer.opened, "R during a job closes containers")


func test_busted_starts_new_run() -> void:
	await load_main()
	main.run_state.banked_cash = 700
	var owned_soles: Array[String] = [HeistConfig.UPGRADE_SOFT_SOLES]
	main.run_state.owned_upgrades = owned_soles
	main.run_state.heists_cleared = 1
	main.run_state.job_number = 2
	main.reset_heist()
	main.mask_up()
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.finish_container(drawer)
	main.start_alarm()
	main.force_bust()
	_check(main.get_phase_name() == "BUSTED", "getting caught ends the job as BUSTED")
	_check(main.hud.result_label.text.contains("RUN OVER ON JOB 2/3"), "busted screen names the job")
	_check(main.hud.result_label.text.contains("TOTAL HAUL: $950"), "busted total haul includes banked and carried cash")
	main.start_new_run()
	_check(main.run_state.job_number == 1, "restart after bust returns to Job 1")
	_check(main.run_state.banked_cash == 0, "restart after bust clears banked cash")
	_check(main.run_state.owned_upgrades.is_empty(), "restart after bust clears upgrades")
	_check(main.building_guard_count() == 3, "new run restores Job 1 guard count")
	_check(main.get_phase_name() == "CASING", "new run starts in prep")


func test_job3_run_complete() -> void:
	await load_main()
	main.run_state.job_number = 3
	main.run_state.banked_cash = 2000
	main.run_state.heists_cleared = 2
	var owned_lens: Array[String] = [HeistConfig.UPGRADE_BLUEPRINT_LENS]
	main.run_state.owned_upgrades = owned_lens
	main.run_state.upgrades_bought = 1
	main.reset_heist()
	main.mask_up()
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.finish_container(drawer)
	main.player.global_position = HeistConfig.VAN_CENTER
	await _wait_physics()
	main.try_escape()
	_check(main.get_phase_name() == "RUN_COMPLETE", "escaping Job 3 shows RUN COMPLETE")
	_check(main.run_state.banked_cash == 2300, "Job 3 escape banks the take")
	_check(main.hud.result_label.text.contains("RUN COMPLETE"), "run complete title is shown")
	_check(main.hud.result_label.text.contains("TOTAL HAUL: $2300"), "run complete shows total haul")
	_check(main.hud.result_label.text.contains("HEISTS CLEARED: 3/3"), "run complete shows 3/3 heists")
	_check(main.hud.result_label.text.contains("UPGRADES BOUGHT: 1"), "run complete shows upgrades bought")
	_check(main.hud.play_again_button.visible, "PLAY AGAIN is available")
	main.start_new_run()
	_check(main.run_state.job_number == 1 and main.run_state.banked_cash == 0, "PLAY AGAIN starts a fresh run")
	_check(main.run_state.owned_upgrades.is_empty(), "fresh run has no upgrades")


func _escape_with_cash(min_cash: int) -> void:
	main.mask_up()
	if min_cash >= 1200:
		var high = main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER)[0]
		main.finish_container(high)
	elif min_cash >= 300:
		main.finish_container(main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0])
		main.finish_container(main.get_containers_by_kind(LootContainer.Kind.DECOY)[0])
	else:
		main.finish_container(main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0])
	main.player.global_position = HeistConfig.VAN_CENTER
	await _wait_physics()
	main.try_escape()


func _open_shop_from_escape() -> void:
	await _simulate_seconds(HeistConfig.ESCAPE_BANNER_TIME + 0.05)


func _offers_are_unique(offers: Array) -> bool:
	var seen := {}
	for upgrade_id in offers:
		if seen.has(upgrade_id):
			return false
		seen[upgrade_id] = true
	return true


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
