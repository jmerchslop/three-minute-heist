extends SceneTree

## Headless checks for H3 layouts, cameras, and gadgets.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H3 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await test_layouts_are_distinct()
	await test_layout_counts_clues_and_cameras()
	await test_camera_sweep_walls_and_detection()
	await test_camera_alarm_and_bust()
	await test_smoke_blocks_vision()
	await test_emp_cameras_and_countdown()
	await test_shop_gadgets_and_charge_flow()
	_free_main()


func test_layouts_are_distinct() -> void:
	await load_main()
	_check(main.map.layout_id() == "corner_bank", "Job 1 loads Corner Bank")
	var job1_walls: int = main.map.get_wall_rects().size()
	_load_job(2)
	_check(main.map.layout_id() == "art_gallery", "Job 2 loads Art Gallery")
	var job2_walls: int = main.map.get_wall_rects().size()
	_load_job(3)
	_check(main.map.layout_id() == "vault_hq", "Job 3 loads Vault HQ")
	var job3_walls: int = main.map.get_wall_rects().size()
	_check(job1_walls != job2_walls or job2_walls != job3_walls, "the 3 layouts are different")
	_check(Layouts.corner_bank()["id"] != Layouts.art_gallery()["id"], "Corner Bank and Art Gallery ids differ")
	_check(Layouts.art_gallery()["id"] != Layouts.vault_hq()["id"], "Art Gallery and Vault HQ ids differ")


func test_layout_counts_clues_and_cameras() -> void:
	await load_main()
	for job_number in [1, 2, 3]:
		_load_job(job_number)
		var layout: Dictionary = main.current_layout
		var job: Dictionary = HeistConfig.job_data(job_number)
		_check(main.building_guard_count() == int(job["guards"]), "Job %d has the right guard count" % job_number)
		_check(main.building_camera_count() == int(job["cameras"]), "Job %d has the right camera count" % job_number)
		_check(main.van != null, "Job %d has the van" % job_number)
		_check(main.containers.size() == 8, "Job %d keeps 8 containers" % job_number)

		var wired = main.get_container_by_kind(LootContainer.Kind.MAIN_WIRED)
		var cable: Array = layout["cable"]
		var cable_end: Vector2 = cable[cable.size() - 1]
		_check(cable_end.distance_to(wired.global_position) <= 1.0, "Job %d cable ends at the main safe" % job_number)

		var watch_guard = main.guards[int(layout["watch_guard_index"])]
		var watch_found := false
		for wp in watch_guard.waypoints:
			if bool(wp.get("watch", false)):
				watch_found = true
				_check(is_equal_approx(float(wp.get("pause", 0.0)), 2.5), "Job %d watch post pauses 2.5 s" % job_number)
				var wp_pos: Vector2 = wp["pos"]
				_check(wp_pos.distance_to(layout["high_watch"]) <= HeistConfig.CLUE_NEAR_DISTANCE, "Job %d watch post is by a high-tier safe" % job_number)
		_check(watch_found, "Job %d has a watch-post guard" % job_number)

		var dust_pos: Vector2 = layout["gold_dust"]
		_check(dust_pos.distance_to(layout["high_dust"]) <= HeistConfig.CLUE_NEAR_DISTANCE, "Job %d gold dust is by the other high-tier safe" % job_number)

		var decoys = main.get_containers_by_kind(LootContainer.Kind.DECOY)
		for decoy in decoys:
			_check(decoy.global_position.distance_to(cable_end) > HeistConfig.CLUE_NEAR_DISTANCE, "Job %d decoy has no cable" % job_number)
			_check(decoy.global_position.distance_to(dust_pos) > HeistConfig.CLUE_NEAR_DISTANCE, "Job %d decoy has no gold dust" % job_number)
			_check(decoy.global_position.distance_to(layout["watch_waypoint"]) > HeistConfig.CLUE_NEAR_DISTANCE, "Job %d decoy has no watch post" % job_number)
		for floor_n in [1, 2, 3]:
			main.show_floor_now(floor_n)
			var floor_decoys = main.get_containers_by_kind(LootContainer.Kind.DECOY)
			for decoy in floor_decoys:
				for camera in main.cameras:
					_check(camera.watch_pos.distance_to(decoy.global_position) > HeistConfig.CLUE_NEAR_DISTANCE, "Job %d camera does not watch a decoy" % job_number)
		main.show_floor_now(1)


func test_camera_sweep_walls_and_detection() -> void:
	await load_main()
	main.show_floor_now(3)
	var camera = main.cameras[0]
	camera.frozen = false
	camera.pause_left = 0.0
	var start_offset: float = camera.sweep_offset
	camera.tick_camera(0.5)
	_check(camera.sweep_offset != start_offset, "camera sweep offset changes over time")
	camera.sweep_offset = HeistConfig.CAMERA_SWEEP_DEGREES
	camera.sweep_dir = 1.0
	camera.pause_left = 0.0
	camera.tick_camera(0.05)
	_check(camera.sweep_dir < 0.0, "camera reverses at the end of a sweep")
	_check(camera.pause_left > 0.0, "camera pauses at the end of a sweep")

	# Walls block camera vision: Floor 3 wall at x=640, y=320.
	camera.global_position = Vector2(600.0, 280.0)
	camera.facing = Vector2.RIGHT
	camera.disabled_left = 0.0
	main.player.global_position = Vector2(680.0, 280.0)
	await _wait_physics()
	_check(not camera.can_see(main.player), "walls block camera vision")

	# Same fill times as guards.
	_freeze_all()
	camera.global_position = Vector2(360.0, 320.0)
	camera.facing = Vector2.RIGHT
	main.player.global_position = Vector2(440.0, 320.0)
	main.player.sneaking = false
	Input.action_release("sneak")
	await _wait_physics()
	_check(camera.can_see(main.player), "camera can see the player in the open")
	main.player.detection = 0.0
	await _simulate_seconds(0.6)
	var normal_fill: float = main.player.detection
	_check(normal_fill > 0.4, "camera fills detection at normal speed")
	main.player.detection = 0.0
	Input.action_press("sneak")
	await _simulate_seconds(0.6)
	var sneak_fill: float = main.player.detection
	Input.action_release("sneak")
	_check(sneak_fill < normal_fill, "camera fills detection slower while sneaking")
	_check(absf(normal_fill - 0.6 / HeistConfig.DETECT_FILL_TIME) < 0.08, "camera normal fill matches 1.2 s")
	_check(absf(sneak_fill - 0.6 / HeistConfig.DETECT_FILL_TIME_SNEAK) < 0.08, "camera sneak fill matches 2.4 s")


func test_camera_alarm_and_bust() -> void:
	await load_main()
	main.show_floor_now(3)
	_freeze_all()
	var camera = main.cameras[0]
	camera.global_position = Vector2(360.0, 320.0)
	camera.facing = Vector2.RIGHT
	main.player.global_position = Vector2(440.0, 320.0)
	await _wait_physics()
	await _simulate_seconds(HeistConfig.DETECT_FILL_TIME + 0.05)
	_check(main.get_phase_name() == "ALARM", "full camera detection in prep starts the alarm")

	main.reset_heist()
	main.show_floor_now(3)
	_freeze_all()
	main.start_alarm()
	camera = main.cameras[0]
	camera.global_position = Vector2(200.0, 200.0)
	camera.facing = Vector2.RIGHT
	camera.set_alarm_mode(true)
	main.player.global_position = Vector2(280.0, 200.0)
	await _wait_physics()
	await _simulate_seconds(HeistConfig.DETECT_FILL_TIME + 0.05)
	_check(main.get_phase_name() == "BUSTED", "full camera detection after the alarm is BUSTED")


func test_smoke_blocks_vision() -> void:
	await load_main()
	main.show_floor_now(3)
	main.mask_up()
	_freeze_all()
	main.run_state.smoke_charges = 1
	var guard = main.guards[0]
	guard.global_position = Vector2(200.0, 200.0)
	guard.facing = Vector2.RIGHT
	main.player.global_position = Vector2(280.0, 200.0)
	await _wait_physics()
	_check(guard.can_see(main.player), "guard sees the player before smoke")
	_check(main.use_smoke(), "using smoke spends a charge")
	_check(main.run_state.smoke_charges == 0, "smoke charge drops by 1")
	await _wait_physics()
	_check(not guard.can_see(main.player), "smoke blocks guard vision through the cloud")

	main.player.global_position = Vector2(280.0, 200.0)
	_check(main.smoke_clouds.size() == 1, "smoke cloud exists")
	_check(main.smoke_clouds[0].covers_point(main.player.global_position), "player stands inside the smoke")
	_check(not guard.can_see(main.player), "smoke blocks vision while standing inside the cloud")

	var camera = main.cameras[0]
	camera.global_position = Vector2(200.0, 200.0)
	camera.facing = Vector2.RIGHT
	_check(not camera.can_see(main.player), "smoke blocks camera vision")

	await _simulate_seconds(HeistConfig.SMOKE_DURATION + 0.05)
	_check(main.smoke_clouds.is_empty() or not main.smoke_clouds[0].blocks_vision(), "smoke stops blocking after 6.0 s")
	_check(not main.use_smoke(), "smoke with 0 charges does nothing")


func test_emp_cameras_and_countdown() -> void:
	await load_main()
	main.show_floor_now(3)
	main.mask_up()
	_freeze_all()
	main.run_state.emp_charges = 2
	var camera = main.cameras[0]
	camera.global_position = Vector2(200.0, 200.0)
	main.player.global_position = Vector2(280.0, 200.0)
	await _wait_physics()
	_check(main.use_emp(), "EMP spends a charge")
	_check(camera.is_disabled(), "EMP disables a nearby camera")
	_check(not camera.can_see(main.player), "disabled camera does not detect")
	camera.tick_camera(HeistConfig.EMP_DISABLE_TIME + 0.05)
	_check(not camera.is_disabled(), "camera turns back on after 8.0 s")

	# Wall blocks EMP: player at (600,320), camera at (680,320) across the x=640 wall.
	main.run_state.emp_charges = 1
	camera.disable_for(0.0)
	camera.disabled_left = 0.0
	main.player.global_position = Vector2(600.0, 280.0)
	camera.global_position = Vector2(680.0, 280.0)
	await _wait_physics()
	_check(main.use_emp(), "second EMP can be used")
	_check(not camera.is_disabled(), "walls block the EMP pulse")

	main.reset_heist()
	main.mask_up()
	main.run_state.emp_charges = 1
	main.start_alarm()
	var before: float = main.countdown
	_check(main.use_emp(), "EMP can be used during the alarm")
	_check(main.is_countdown_paused(), "EMP pauses the alarm countdown")
	main.simulate(1.0)
	_check(is_equal_approx(main.countdown, before), "countdown does not tick while EMP paused")
	_check(main.hud.countdown_label.text == "PAUSED", "countdown display shows PAUSED")
	main.simulate(HeistConfig.EMP_COUNTDOWN_PAUSE)
	_check(not main.is_countdown_paused(), "countdown pause ends after 10.0 s")
	_check(not main.use_emp(), "EMP with 0 charges does nothing")


func test_shop_gadgets_and_charge_flow() -> void:
	await load_main()
	_check(main.run_state.smoke_charges == 0 and main.run_state.emp_charges == 0, "new run starts with 0 gadget charges")
	main.run_state.banked_cash = 10000
	_check(main.run_state.buy_smoke(), "shop smoke purchase succeeds")
	_check(main.run_state.banked_cash == 7000, "smoke purchase deducts $3000")
	_check(main.run_state.smoke_charges == 1, "smoke purchase adds 1 charge")
	_check(main.run_state.buy_emp(), "shop EMP purchase succeeds")
	_check(main.run_state.banked_cash == 3500, "EMP purchase deducts $3500")
	_check(main.run_state.emp_charges == 1, "EMP purchase adds 1 charge")
	main.run_state.smoke_charges = 3
	_check(not main.run_state.buy_smoke(), "smoke cannot exceed 3 charges")
	main.run_state.smoke_charges = 1
	main.run_state.snapshot_job_charges()
	main.run_state.smoke_charges = 1
	main.run_state.emp_charges = 1
	_load_job(2)
	_check(main.run_state.smoke_charges == 1 and main.run_state.emp_charges == 1, "charges carry between jobs")
	main.run_state.smoke_charges = 0
	main.reset_heist()
	_check(main.run_state.smoke_charges == 1, "R restart restores that job's starting charges")
	main.start_new_run()
	_check(main.run_state.smoke_charges == 0 and main.run_state.emp_charges == 0, "new run resets gadget charges")


func _load_job(job_number: int) -> void:
	main.run_state.job_number = job_number
	main.reset_heist()
	_freeze_all()


func load_main() -> void:
	_free_main()
	Input.action_release("sneak")
	Input.action_release("interact")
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
