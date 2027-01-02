extends SceneTree

## Headless checks for H31 van drive-off and City Hub Map.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS: ", label)
	else:
		failed += 1
		print("FAIL: ", label)


func _viewport_mouse_move(pos: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = pos
	event.global_position = pos
	main.get_viewport().push_input(event)
	await process_frame


func _viewport_mouse_click(pos: Vector2) -> void:
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = pos
	press.global_position = pos
	main.get_viewport().push_input(press)
	await process_frame
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = pos
	release.global_position = pos
	main.get_viewport().push_input(release)
	await process_frame


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	_check(main.script_run, "test launch is a script run")
	main.force_bust()
	_check(main.phase == main.Phase.BUSTED, "script run bust stays on the result screen")
	_check(main.hud.result_label.text.contains("Press R to start a new run"), "script run keeps the old busted hint")
	_check(not main.hub.is_open() and not main.drive_active, "script run does not open the hub by itself")
	main.start_new_run()
	await process_frame
	_check(main.phase == main.Phase.CASING and main.run_state.job_number == 1, "script run restart starts a new run")

	main.phase = main.Phase.RUN_COMPLETE
	main.hud.show_run_complete(0, 0, [])
	_check(main.hud.result_label.text.contains("Press R or click PLAY AGAIN"), "script run keeps the old complete hint")
	main.start_new_run()
	await process_frame

	main.force_bust()
	main.start_drive_off()
	_check(main.drive_active and main.floor_number == 1 and not main.player.visible, "drive-off starts from code on floor 1")
	var guard_time := 0.0
	while main.drive_active and guard_time < 2.2:
		main._tick_drive_off(1.0 / 60.0)
		guard_time += 1.0 / 60.0
	_check(guard_time > 1.6 and guard_time < 2.0, "drive-off lasts about 1.8 s with no input")
	_check(main.hub.is_open(), "drive-off ends with the hub open")
	_check(main.hub.selected == 2 and main.hub.van_pos.distance_to(Vector2(514, 355)) < 1.0, "hub opens with JOBS selected and the van parked there")

	main.hub.close_hub()
	main.start_new_run()
	await process_frame
	main.force_bust()
	main.start_drive_off()
	main._finish_drive_off()
	_check(main.hub.is_open() and not main.drive_active, "drive-off can be skipped to the hub")

	main.hub._move_highlight(Vector2.LEFT)
	_check(main.hub.selected != 2, "arrows or WASD move the highlight")
	var chosen: int = main.hub.selected
	main.hub.choose_pin(chosen)
	var drive_guard := 0.0
	while main.hub.drive_left > 0.0 and drive_guard < 1.2:
		main.hub.tick(1.0 / 60.0)
		drive_guard += 1.0 / 60.0
	var park: Vector2 = main.hub.PINS[chosen]["park"]
	_check(main.hub.van_pos.distance_to(park) < 2.0, "the van reaches the chosen pin parking spot")

	var soon_index := 1
	main.hub.choose_pin(soon_index)
	drive_guard = 0.0
	while main.hub.drive_left > 0.0 and drive_guard < 1.2:
		main.hub.tick(1.0 / 60.0)
		drive_guard += 1.0 / 60.0
	_check(main.hub.coming_left > 0.0 and main.hub.is_open(), "a COMING SOON pin shows COMING SOON and keeps the hub open")

	main.hub.choose_pin(0)
	drive_guard = 0.0
	while main.hub.drive_left > 0.0 and drive_guard < 1.2:
		main.hub.tick(1.0 / 60.0)
		drive_guard += 1.0 / 60.0
	_check(main.hub.home_open, "HOME opens the panel")
	main.hub.close_home()
	_check(not main.hub.home_open and main.hub.is_open(), "closing HOME returns to the map")

	main.hub.choose_pin(2)
	drive_guard = 0.0
	while main.hub.is_open() and drive_guard < 2.0:
		main.hub.tick(1.0 / 60.0)
		drive_guard += 1.0 / 60.0
	await process_frame
	_check(not main.hub.is_open() and main.phase == main.Phase.CASING and main.run_state.job_number == 1 and main.run_state.banked_cash == 0, "JOBS closes the hub and starts Job 1 with 0 banked cash")

	main.phase = main.Phase.MASKED_UP
	main.player.bag_cash = 100
	main.player.global_position = main.van.global_position
	var escaped: bool = main.try_escape()
	_check(escaped and main.phase == main.Phase.ESCAPED, "escaping Building 1 still leaves the hub closed")
	main.escape_banner_left = 0.0
	main.open_shop()
	_check(main.phase == main.Phase.SHOP and main.van_shop.visible, "escaping Building 1 still opens the Getaway Van shop")

	main.van_shop.close_shop()
	main.start_new_run()
	await process_frame
	for pin in main.hub.PINS:
		main.hub.treat_as_missing("res://assets/sprites/hub/%s.png" % str(pin["art"]))
	main.hub.treat_as_missing("res://assets/sprites/hub/hub_city_map.png")
	main.hub.treat_as_missing("res://assets/sprites/hub/hub_van_token.png")
	main.open_hub(false)
	main.hub.choose_pin(1)
	drive_guard = 0.0
	while main.hub.drive_left > 0.0 and drive_guard < 1.2:
		main.hub.tick(1.0 / 60.0)
		drive_guard += 1.0 / 60.0
	_check(main.hub.is_open() and main.hub.coming_left > 0.0, "missing hub art still opens and works with fallbacks")
	main.hub.clear_missing()
	main.hub.close_hub()
	main.hud.visible = true

	main.hub.close_hub()
	main.hud.visible = true
	main.start_new_run()
	await process_frame
	main.script_run = false
	main.force_bust()
	main._refresh_hud()
	_check(main.hud.result_label.text.contains("Press any key to continue"), "normal-launch bust hint survives a HUD refresh")
	main.phase = main.Phase.RUN_COMPLETE
	main.hud.show_run_complete(0, 0, [])
	main._refresh_hud()
	_check(main.hud.result_label.text.contains("Press any key to continue"), "normal-launch complete hint survives a HUD refresh")
	main.script_run = true
	main.start_new_run()
	await process_frame

	main.open_hub(false)
	for i in 8:
		main.hub.tick(0.05)
	await process_frame
	await _viewport_mouse_move(Vector2(395, 560))
	_check(main.hub.selected == 1, "viewport mouse hover highlights a hub pin")
	await _viewport_mouse_click(Vector2(395, 560))
	_check(main.hub.selected == 1 and (main.hub.drive_left > 0.0 or main.hub.van_pos.distance_to(Vector2(470, 560)) < 2.0), "viewport mouse click chooses a hub pin")
	var mouse_guard := 0.0
	while main.hub.drive_left > 0.0 and mouse_guard < 1.2:
		main.hub.tick(1.0 / 60.0)
		mouse_guard += 1.0 / 60.0
	main.hub.choose_pin(0)
	mouse_guard = 0.0
	while (main.hub.drive_left > 0.0 or not main.hub.home_open) and mouse_guard < 1.2:
		main.hub.tick(1.0 / 60.0)
		mouse_guard += 1.0 / 60.0
	_check(main.hub.home_open, "HOME panel is open before the back click")
	await process_frame
	await _viewport_mouse_click(Vector2(640, 450))
	_check(not main.hub.home_open and main.hub.is_open(), "viewport click on BACK TO MAP closes Home")
	main.hub.close_hub()
	main.hud.visible = true

	main.play_intro(false)
	_check(main.is_cutscene_playing(), "F7 intro replay still works")
	main.cutscene.skip()
	await process_frame
	main.start_conversation("preview")
	_check(main.dialogue.is_dialogue_open(), "F8 dialogue still works")

	print("H31 RESULT passed=", passed, " failed=", failed)
	quit(1 if failed > 0 else 0)
