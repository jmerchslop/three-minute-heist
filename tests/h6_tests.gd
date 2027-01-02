extends SceneTree

## Headless checks for H6 bag tiers, greed carry, and criminal shortcuts.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H6 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await test_standard_bag_start()
	await test_bag_shop_ladder()
	await test_greed_carry_and_overload()
	await test_overload_speed()
	await test_drop_and_pickup()
	await test_greed_bonus_escape()
	await test_shortcuts_need_criminal()
	await test_corner_bank_latch()
	await test_art_gallery_breaker()
	await test_vault_vents()
	await test_shortcuts_scout_and_reset()
	_free_main()


func test_standard_bag_start() -> void:
	await load_main()
	_check(main.run_state.bag_tier == HeistConfig.BAG_TIER_STANDARD, "new run starts with the Standard Bag")
	_check(main.player.bag_capacity == 4, "Standard Bag holds 4 slots")
	_check(main.player.bag_label() == "STANDARD BAG: 0/4", "HUD counter shows the Standard Bag and slots")
	_check(main.hud.bag_label.text == "STANDARD BAG: 0/4", "HUD bag label shows STANDARD BAG: 0/4")


func test_bag_shop_ladder() -> void:
	await load_main()
	_check(int(HeistConfig.UPGRADE_DEFS[HeistConfig.UPGRADE_BIGGER_DUFFEL]["price"]) == 8000, "Gym Bag costs $8,000")
	_check(str(HeistConfig.UPGRADE_DEFS[HeistConfig.UPGRADE_BIGGER_DUFFEL]["name"]) == "Gym Bag", "Gym Bag keeps the shop name")
	_check(not main.run_state.unowned_upgrades().has(HeistConfig.UPGRADE_PRO_DUFFEL), "Pro Duffel is not in the shop pool before the Gym Bag")
	_check(main.run_state.unowned_upgrades().has(HeistConfig.UPGRADE_BIGGER_DUFFEL), "Gym Bag is offered while not owned")

	await _escape_with_cash(1200)
	await _open_shop_from_escape()
	for _i in 8:
		_check(not main.van_shop.offers.has(HeistConfig.UPGRADE_PRO_DUFFEL), "shop offers never include Pro Duffel before the Gym Bag")
		main.run_state.banked_cash = maxi(main.run_state.banked_cash, 250)
		if main.van_shop.can_reroll():
			main.van_shop.reroll()
		else:
			break

	main.run_state.banked_cash = 20000
	_check(main.run_state.buy_upgrade(HeistConfig.UPGRADE_BIGGER_DUFFEL), "buying the Gym Bag succeeds")
	_check(main.run_state.banked_cash == 12000, "Gym Bag deducts $8,000")
	_check(main.run_state.bag_capacity() == 6, "Gym Bag raises capacity to 6")
	_check(not main.run_state.unowned_upgrades().has(HeistConfig.UPGRADE_BIGGER_DUFFEL), "Gym Bag leaves the pool once owned")
	_check(main.run_state.unowned_upgrades().has(HeistConfig.UPGRADE_PRO_DUFFEL), "Pro Duffel enters the pool after the Gym Bag")
	_check(int(HeistConfig.UPGRADE_DEFS[HeistConfig.UPGRADE_PRO_DUFFEL]["price"]) == 12000, "Pro Duffel costs $12,000")
	_check(main.run_state.buy_upgrade(HeistConfig.UPGRADE_PRO_DUFFEL), "buying the Pro Duffel succeeds")
	_check(main.run_state.banked_cash == 0, "Pro Duffel deducts $12,000")
	_check(main.run_state.bag_capacity() == 8, "Pro Duffel raises capacity to 8")

	main.go_to_next_heist()
	_check(main.player.bag_capacity == 8, "Pro Duffel capacity applies on the next job")
	_check(main.player.bag_label() == "PRO DUFFEL: 0/8", "HUD counter shows PRO DUFFEL: 0/8")

	main.start_new_run()
	_check(main.run_state.bag_tier == HeistConfig.BAG_TIER_STANDARD, "a new run returns to the Standard Bag")
	_check(main.player.bag_capacity == 4, "a new run restores 4 bag slots")


func test_greed_carry_and_overload() -> void:
	await load_main()
	main.mask_up()
	main.show_floor_now(3)
	var drawers = main.get_containers_by_kind(LootContainer.Kind.DRAWER)
	var decoys = main.get_containers_by_kind(LootContainer.Kind.DECOY)
	main.finish_container(drawers[0])
	_check(main.player.bag_slots == 1, "a container that fits goes into the bag")
	_check(not main.player.is_overloaded(), "a fitting container does not overload")

	main.finish_container(drawers[1])
	main.finish_container(drawers[2])
	main.finish_container(decoys[0])
	_check(main.player.bag_slots == 4, "the Standard Bag fills to 4")
	main.player.global_position = decoys[1].global_position
	main._refresh_hud()
	_check(main.floating_prompt_text() == HeistConfig.PROMPT_GREED, "a full bag warns about a greed carry")

	main.finish_container(decoys[1])
	_check(decoys[1].opened, "a full bag still allows one extra container")
	_check(main.player.is_overloaded(), "the extra container sets OVERLOADED")
	_check(main.player.bag_slots == 4, "the greed carry does not use a bag slot")
	_check(main.player.bag_label() == "STANDARD BAG: 5/4", "HUD used count includes the overloaded item")
	await _await_toast(HeistConfig.TOAST_OVERLOADED)
	_check(main.current_toast_text() == HeistConfig.TOAST_OVERLOADED, "overload toast appears")

	var high = main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER)[0]
	main.player.global_position = high.global_position
	main._refresh_hud()
	_check(main.floating_prompt_text() == HeistConfig.PROMPT_OVERLOADED, "overloaded prompt asks to drop first")
	main.finish_container(high)
	_check(not high.opened, "another container that does not fit cannot be cracked while overloaded")


func test_overload_speed() -> void:
	await load_main()
	main.mask_up()
	_check(is_equal_approx(main.player.current_speed(), HeistConfig.PLAYER_SPEED), "normal speed starts at 220")
	main.player.take_greed_carry({"kind": LootContainer.Kind.DRAWER, "cash": 200, "slots": 1})
	_check(is_equal_approx(main.player.current_speed(), HeistConfig.PLAYER_SPEED * HeistConfig.OVERLOAD_SPEED_MULT), "OVERLOADED multiplies normal speed by 0.65")
	main.player.sneaking = true
	_check(is_equal_approx(main.player.current_speed(), HeistConfig.SNEAK_SPEED * HeistConfig.OVERLOAD_SPEED_MULT), "OVERLOADED multiplies sneak speed by 0.65")
	main.player.sneaking = false

	var owned: Array[String] = [HeistConfig.UPGRADE_ADRENALINE]
	main.run_state.owned_upgrades = owned
	main.player.apply_upgrades(main.run_state)
	main.start_alarm()
	var expected := HeistConfig.PLAYER_SPEED * HeistConfig.ADRENALINE_SPEED_MULT * HeistConfig.OVERLOAD_SPEED_MULT
	_check(is_equal_approx(main.player.current_speed(), expected), "OVERLOADED stacks multiplicatively with Adrenaline Rush")


func test_drop_and_pickup() -> void:
	await load_main()
	main.mask_up()
	_check(not main.drop_greed(), "G does nothing when not overloaded")
	main.player.add_loot(200, 1)
	main.player.take_greed_carry({"kind": LootContainer.Kind.DECOY, "cash": 150, "slots": 1})
	var cash_before: int = main.player.bag_cash
	var drop_pos: Vector2 = main.player.global_position
	_check(main.drop_greed(), "G drops the overloaded item")
	_check(not main.player.is_overloaded(), "dropping ends OVERLOADED")
	_check(main.player.bag_cash == cash_before - 150, "dropping removes the item cash from carried cash")
	_check(main.dropped_items.size() == 1, "the dropped item stays on the floor")
	_check(main.dropped_items[0].global_position.distance_to(drop_pos) < 0.1, "the item drops at the player's position")
	_check(is_equal_approx(main.player.current_speed(), HeistConfig.PLAYER_SPEED), "dropping restores normal speed")

	main.player.global_position = main.dropped_items[0].global_position
	main._refresh_hud()
	_check(main.floating_prompt_text() == HeistConfig.PROMPT_PICKUP, "standing on dropped loot shows pick up")
	_check(main.try_pickup(), "tapping E picks the dropped item up")
	_check(main.player.bag_slots == 2, "a dropped item that fits goes into the bag")
	_check(not main.player.is_overloaded(), "picking a fitting item does not overload")
	_check(main.dropped_items.is_empty(), "picked loot leaves the floor")

	main.player.bag_slots = 4
	main.player.take_greed_carry({"kind": LootContainer.Kind.DRAWER, "cash": 200, "slots": 1})
	main.drop_greed()
	main.player.bag_slots = 4
	main.player.global_position = main.dropped_items[0].global_position
	_check(main.try_pickup(), "tapping E can pick loot back into a greed carry")
	_check(main.player.is_overloaded(), "pickup becomes the greed carry when the bag is full")


func test_greed_bonus_escape() -> void:
	await load_main()
	main.mask_up()
	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	await _wait_physics()
	_check(main.try_escape(), "escape without overload succeeds")
	_check(main.last_greed_bonus == 0, "escaping while not overloaded adds no Greed Bonus")
	_check(main.last_take == 200, "normal escape banks only carried cash")
	_check(main.hud.result_label.text.contains("ESCAPED - TAKE: $200"), "normal escape banner stays the same")

	await load_main()
	main.mask_up()
	main.player.add_loot(200, 1)
	main.player.take_greed_carry({"kind": LootContainer.Kind.HIGH_TIER, "cash": 1200, "slots": 1})
	main.player.global_position = HeistConfig.VAN_CENTER
	await _wait_physics()
	_check(main.try_escape(), "escape while overloaded succeeds")
	_check(main.last_greed_bonus == 240, "Greed Bonus is 20% of the overloaded payout rounded to $10")
	_check(main.last_take == 1640, "the take includes carried cash and the Greed Bonus")
	_check(main.hud.result_label.text.contains("GREED BONUS"), "overload escape banner names the Greed Bonus")
	_check(main.run_state.banked_cash == 1640, "the Greed Bonus is banked with the take")


func test_shortcuts_need_criminal() -> void:
	await load_main()
	for job_number in [1, 2, 3]:
		main.run_state.job_number = job_number
		main.reset_heist()
		await _wait_physics()
		var shortcut = main.shortcuts[0]
		main.player.global_position = shortcut.global_position
		main._refresh_hud()
		_check(main.get_phase_name() == "CASING", "Job %d shortcut check starts in CASING" % job_number)
		_check(main.floating_prompt_text() == "GO CRIMINAL FIRST [SPACE]", "Job %d shortcut asks to go criminal first" % job_number)
		Input.action_press("interact")
		await _simulate_seconds(1.1)
		Input.action_release("interact")
		_check(not shortcut.used, "Job %d shortcut cannot be used during CASING" % job_number)
		if shortcut.kind == "latch":
			_check(main.latch_is_blocking(), "Job %d latch stays locked during CASING" % job_number)


func test_corner_bank_latch() -> void:
	await load_main()
	main.mask_up()
	var latch = main.shortcuts[0]
	_check(latch.kind == "latch", "Corner Bank shortcut is the Back-Alley Latch")
	_check(latch.global_position == HeistConfig.LATCH_POS, "the latch stays at its fixed Corner Bank spot")
	main.player.global_position = latch.global_position + Vector2(0.0, -24.0)
	main._refresh_hud()
	_check(main.floating_prompt_text() == "[HOLD E] OPEN LATCH", "criminal latch prompt says hold E")
	Input.action_press("interact")
	await _simulate_seconds(1.05)
	Input.action_release("interact")
	_check(latch.used, "holding E for 1.0 s opens the latch")
	_check(not main.latch_is_blocking(), "opening the latch removes its collision")
	await _await_toast(HeistConfig.TOAST_LATCH_OPEN)
	_check(main.current_toast_text() == HeistConfig.TOAST_LATCH_OPEN, "opening the latch shows LATCH OPEN")


func test_art_gallery_breaker() -> void:
	await load_main()
	main.run_state.job_number = 2
	main.reset_heist()
	main.mask_up()
	var breaker = main.shortcuts[0]
	_check(breaker.kind == "breaker", "Art Gallery shortcut is the Camera Breaker Box")
	_check(breaker.global_position == HeistConfig.BREAKER_POS, "the breaker stays at its fixed Art Gallery spot")
	main.player.global_position = breaker.global_position
	Input.action_press("interact")
	await _simulate_seconds(1.05)
	Input.action_release("interact")
	_check(breaker.used, "holding E for 1.0 s flips the breaker")
	_check(main.cameras_disabled, "the breaker disables cameras for the rest of the job")
	await _await_toast(HeistConfig.TOAST_CAMERAS_OFF)
	_check(main.current_toast_text() == HeistConfig.TOAST_CAMERAS_OFF, "flipping the breaker shows CAMERAS DISABLED")
	for floor_n in [2, 3]:
		main.show_floor_now(floor_n)
		for camera in main.cameras:
			_check(camera.breaker_off and camera.is_disabled(), "every active Art Gallery camera is disabled")
			_check(not camera.can_see(main.player), "a disabled camera does not detect")
	main.show_floor_now(2)
	main.cameras[0].disable_for(0.05)
	await _simulate_seconds(0.2)
	_check(main.cameras[0].is_disabled(), "breaker cameras stay disabled after an EMP timer would end")


func test_vault_vents() -> void:
	await load_main()
	main.run_state.job_number = 3
	main.reset_heist()
	main.mask_up()
	_check(main.shortcuts.size() == 2, "Vault HQ has two linked vents")
	var vent_a = main.shortcuts[0]
	var vent_b = main.shortcuts[1]
	_check(vent_a.global_position == HeistConfig.VENT_A_POS, "VENT A stays at its fixed Vault HQ spot")
	_check(vent_b.global_position == HeistConfig.VENT_B_POS, "VENT B stays at its fixed Vault HQ spot")
	main.player.global_position = vent_a.global_position
	main._refresh_hud()
	_check(main.floating_prompt_text() == "[HOLD E] CRAWL THROUGH VENT", "criminal vent prompt says hold E")
	Input.action_press("interact")
	await _simulate_seconds(0.85)
	Input.action_release("interact")
	_check(main.player.global_position.distance_to(vent_b.global_position) < 1.0, "holding E for 0.8 s moves the player to the linked vent")
	main.player.global_position = vent_b.global_position
	Input.action_press("interact")
	await _simulate_seconds(0.85)
	Input.action_release("interact")
	_check(main.player.global_position.distance_to(vent_b.global_position) < 1.0, "the 1.0 s cooldown blocks immediate re-entry")
	await _simulate_seconds(1.05)
	Input.action_press("interact")
	await _simulate_seconds(0.85)
	Input.action_release("interact")
	_check(main.player.global_position.distance_to(vent_a.global_position) < 1.0, "vents can be used again after the cooldown")


func test_shortcuts_scout_and_reset() -> void:
	await load_main()
	main.reset_heist()
	var latch = main.shortcuts[0]
	main.player.global_position = Vector2(180.0, 130.0)
	await _wait_physics()
	main._update_fog()
	_check(not latch.scouted and main.shortcut_display_state() == "hidden", "an unscouted shortcut starts hidden")
	main.player.global_position = latch.global_position + Vector2(0.0, -30.0)
	await _wait_physics()
	main._update_fog()
	_check(latch.scouted, "a shortcut becomes scouted when it enters live vision")
	_check(main.shortcut_display_state() == "live", "a seen shortcut is live in vision")
	main.player.global_position = Vector2(180.0, 130.0)
	await _wait_physics()
	main._update_fog()
	_check(main.shortcut_display_state() == "memory", "a scouted shortcut stays remembered in the fog")

	main.mask_up()
	main.player.global_position = latch.global_position + Vector2(0.0, -24.0)
	Input.action_press("interact")
	await _simulate_seconds(1.05)
	Input.action_release("interact")
	_check(latch.used, "the latch opens before restart")
	main.player.take_greed_carry({"kind": LootContainer.Kind.DRAWER, "cash": 200, "slots": 1})
	main.drop_greed()
	main.reset_heist()
	_check(not main.shortcuts[0].used, "R closes the shortcut again")
	_check(main.latch_is_blocking(), "R restores latch collision")
	_check(not main.shortcuts[0].scouted, "R resets shortcut scouted memory")
	_check(main.dropped_items.is_empty(), "R removes dropped greed items")
	_check(not main.player.is_overloaded(), "R clears OVERLOADED")
	_check(main.player.bag_capacity == 4, "R keeps the current bag tier")


func _await_toast(expected: String) -> void:
	var waited := 0.0
	while main.current_toast_text() != expected and waited < 8.0:
		await _simulate_seconds(0.25)
		waited += 0.25


func _escape_with_cash(amount: int) -> void:
	main.mask_up()
	main.player.add_loot(amount, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	await _wait_physics()
	main.try_escape()


func _open_shop_from_escape() -> void:
	await _simulate_seconds(HeistConfig.ESCAPE_BANNER_TIME + 0.05)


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
	await physics_frame
	main._update_fog()
	main._refresh_hud()


func _freeze_guards() -> void:
	if main == null:
		return
	for guard in main.guards:
		guard.frozen = true
	for camera in main.cameras:
		camera.frozen = true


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
