extends SceneTree

## Headless checks for H4 casing, Go Criminal, and UI prompts.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H4 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await test_jobs_start_casing()
	await test_public_casing_ignores_detection()
	await test_restricted_casing_detects_and_alarms()
	await test_casing_blocks_loot_gadgets_van()
	await test_mask_hold_and_unlocks()
	await test_mask_cannot_undo()
	await test_mask_in_cone_starts_alarm()
	await test_restart_returns_to_casing()
	await test_blueprint_lens_phases()
	await test_banners_prompts_and_toasts()
	_free_main()


func test_jobs_start_casing() -> void:
	await load_main()
	for job_number in [1, 2, 3]:
		_load_job(job_number)
		_check(main.get_phase_name() == "CASING", "Job %d starts in CASING" % job_number)
		_check(not main.player.masked, "Job %d starts undercover" % job_number)
		_check(main.hud.phase_banner.text == HeistConfig.BANNER_CASING, "Job %d shows the casing banner" % job_number)


func test_public_casing_ignores_detection() -> void:
	await load_main()
	_freeze_all()
	var guard = main.guards[0]
	guard.global_position = Vector2(640.0, 500.0)
	guard.facing = Vector2.DOWN
	main.player.global_position = Vector2(640.0, 545.0)
	await _wait_physics()
	_check(not main.map.is_restricted(main.player.global_position), "player start is a public zone")
	_check(guard.can_see(main.player), "guard can still see the civilian")
	await _simulate_seconds(0.6)
	_check(main.player.detection == 0.0, "public casing does not fill guard detection")

	main.show_floor_now(3)
	var camera = main.cameras[0]
	camera.global_position = Vector2(640.0, 500.0)
	camera.facing = Vector2.DOWN
	main.player.detection = 0.0
	await _wait_physics()
	_check(camera.can_see(main.player), "camera can still see the civilian")
	await _simulate_seconds(0.6)
	_check(main.player.detection == 0.0, "public casing does not fill camera detection")


func test_restricted_casing_detects_and_alarms() -> void:
	await load_main()
	_freeze_all()
	var guard = main.guards[0]
	guard.global_position = Vector2(200.0, 200.0)
	guard.facing = Vector2.RIGHT
	main.player.global_position = Vector2(280.0, 200.0)
	await _wait_physics()
	_check(main.map.is_restricted(main.player.global_position), "main safe room is restricted")
	_check(main.is_trespassing(), "standing in the restricted room is trespassing")
	await _simulate_seconds(0.6)
	_check(main.player.detection > 0.3, "restricted casing fills detection normally")
	var reset_on_spot := false
	var elapsed := 0.0
	while elapsed < HeistConfig.DETECT_FILL_TIME + 0.2:
		main.simulate(1.0 / 60.0)
		elapsed += 1.0 / 60.0
		if main.get_phase_name() == "ALARM":
			reset_on_spot = main.player.detection == 0.0
			break
		await physics_frame
	_check(main.player.masked, "full trespass detection auto-masks")
	_check(main.get_phase_name() == "ALARM", "full trespass detection starts the alarm")
	_check(reset_on_spot, "meter resets when trespass alarm starts")


func test_casing_blocks_loot_gadgets_van() -> void:
	await load_main()
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.finish_container(drawer)
	_check(not drawer.opened, "containers cannot be cracked during CASING")
	main.run_state.smoke_charges = 1
	main.run_state.emp_charges = 1
	_check(not main.use_smoke(), "smoke cannot be used during CASING")
	_check(not main.use_emp(), "EMP cannot be used during CASING")
	_check(main.run_state.smoke_charges == 1 and main.run_state.emp_charges == 1, "casing gadget attempts spend nothing")
	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	await _wait_physics()
	_check(not main.try_escape(), "van cannot be used to escape during CASING")
	_check(main.get_phase_name() == "CASING", "failed casing escape stays in CASING")


func test_mask_hold_and_unlocks() -> void:
	await load_main()
	Input.action_press("mask_up")
	await _simulate_seconds(0.3)
	Input.action_release("mask_up")
	main.simulate(1.0 / 60.0)
	_check(main.get_phase_name() == "CASING", "releasing Space early does not mask up")
	_check(not main.player.masked, "early release keeps the player undercover")

	Input.action_press("mask_up")
	await _simulate_seconds(HeistConfig.MASK_HOLD_TIME + 0.05)
	Input.action_release("mask_up")
	_check(main.get_phase_name() == "MASKED_UP", "holding Space for 0.8 s switches to MASKED_UP")
	_check(main.player.masked, "masking up puts the mask on")

	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.finish_container(drawer)
	_check(drawer.opened, "masking up unlocks cracking")
	main.run_state.smoke_charges = 1
	_check(main.use_smoke(), "masking up unlocks gadgets")
	main.player.global_position = HeistConfig.VAN_CENTER
	await _wait_physics()
	_check(main.try_escape(), "masking up unlocks van escape")


func test_mask_cannot_undo() -> void:
	await load_main()
	main.mask_up()
	_check(main.get_phase_name() == "MASKED_UP", "mask up enters MASKED_UP")
	main.mask_up()
	_check(main.get_phase_name() == "MASKED_UP", "masking up cannot be undone during the job")
	_check(main.player.masked, "the mask stays on")


func test_mask_in_cone_starts_alarm() -> void:
	await load_main()
	_freeze_all()
	var guard = main.guards[0]
	guard.global_position = Vector2(640.0, 500.0)
	guard.facing = Vector2.DOWN
	main.player.global_position = Vector2(640.0, 545.0)
	await _wait_physics()
	_check(guard.can_see(main.player), "guard sees the player in the public cone")
	main.mask_up()
	_check(main.get_phase_name() == "ALARM", "finishing mask up inside a cone starts the alarm")


func test_restart_returns_to_casing() -> void:
	await load_main()
	main.mask_up()
	main.reset_heist()
	_check(main.get_phase_name() == "CASING", "R restarts the job in CASING")
	_check(not main.player.masked, "R puts the player undercover again")


func test_blueprint_lens_phases() -> void:
	await load_main()
	var owned: Array[String] = [HeistConfig.UPGRADE_BLUEPRINT_LENS]
	main.run_state.owned_upgrades = owned
	main.reset_heist()
	_check(main.map.lens_active, "Blueprint Lens rings show in CASING")
	main.mask_up()
	_check(main.map.lens_active, "Blueprint Lens rings show in MASKED_UP")
	main.start_alarm()
	_check(not main.map.lens_active, "Blueprint Lens rings hide during ALARM")


func test_banners_prompts_and_toasts() -> void:
	await load_main()
	_check(main.phase_banner_text() == HeistConfig.BANNER_CASING, "casing banner text matches")
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.player.global_position = drawer.global_position
	main._refresh_hud()
	_check(main.floating_prompt_text() == "GO CRIMINAL FIRST [SPACE]", "casing container prompt asks to go criminal")

	main.player.global_position = HeistConfig.VAN_CENTER
	main._refresh_hud()
	_check(main.floating_prompt_text() == "GO CRIMINAL FIRST", "casing van prompt asks to go criminal")

	main.mask_up()
	_check(main.phase_banner_text() == HeistConfig.BANNER_MASKED, "masked banner text matches")
	main.player.global_position = drawer.global_position
	main._refresh_hud()
	_check(main.floating_prompt_text() == "[HOLD E] CRACK", "masked container prompt says hold E")

	main.player.global_position = HeistConfig.VAN_CENTER
	main._refresh_hud()
	_check(main.floating_prompt_text() == "GRAB LOOT FIRST", "masked van prompt with $0 says grab loot")
	main.player.add_loot(200, 1)
	main._refresh_hud()
	_check(main.floating_prompt_text() == "[E] ESCAPE ($200)", "masked van prompt shows carried cash")

	main.start_alarm()
	_check(main.phase_banner_text().begins_with("ALARM!"), "alarm banner starts with ALARM!")
	_check(main.phase_banner_text().contains("GET TO THE VAN!"), "alarm banner tells the player to reach the van")

	main.reset_heist()
	main.player.global_position = main.current_layout["cable"][0]
	main._update_fog()
	main.simulate(1.0 / 60.0)
	_check(main.current_toast_text().contains("Yellow cable leads to the Main Wired Safe"), "cable toast shows once")
	_check(main.current_toast_text().contains("$2,500"), "cable toast uses Job 1 payout")
	var first_toast: String = main.current_toast_text()
	main.simulate(1.0 / 60.0)
	_check(main.current_toast_text() == first_toast, "cable toast does not repeat")

	main.player.global_position = main.current_layout["gold_dust"]
	main._update_fog()
	main.toast_left = 0.0
	main._show_next_toast()
	main.simulate(1.0 / 60.0)
	_check(main.clue_seen.has("dust"), "gold dust clue is recorded once")


func _load_job(job_number: int) -> void:
	main.run_state.job_number = job_number
	main.reset_heist()
	_freeze_all()


func load_main() -> void:
	_free_main()
	Input.action_release("sneak")
	Input.action_release("interact")
	Input.action_release("mask_up")
	Input.action_release("smoke")
	Input.action_release("emp")
	var packed: PackedScene = load("res://scenes/main.tscn")
	main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await physics_frame
	main.set_physics_process(false)
	main.start_job_with_seed(70)
	_freeze_all()


func _freeze_all() -> void:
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
