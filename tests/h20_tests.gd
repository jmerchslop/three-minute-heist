extends SceneTree

## Headless checks for H20 polish sound effects.

var passed: int = 0
var failed: int = 0
var main: Node = null

const AUDIO_FILES := [
	"res://audio/sfx/camera_reboot.ogg",
	"res://audio/sfx/camera_servo.ogg",
	"res://audio/sfx/countdown_final10.ogg",
	"res://audio/sfx/countdown_resume.ogg",
	"res://audio/sfx/crack_cancel.ogg",
	"res://audio/sfx/criminal_charge.ogg",
	"res://audio/sfx/detect_loop.ogg",
	"res://audio/sfx/detect_lost.ogg",
	"res://audio/sfx/floor_arrive.ogg",
	"res://audio/sfx/gadget_empty.ogg",
	"res://audio/sfx/guard_investigate.ogg",
	"res://audio/sfx/keypad_clear.ogg",
	"res://audio/sfx/keypad_close.ogg",
	"res://audio/sfx/keypad_enter.ogg",
	"res://audio/sfx/keypad_short.ogg",
	"res://audio/sfx/pause_close.ogg",
	"res://audio/sfx/pause_open.ogg",
	"res://audio/sfx/restart.ogg",
	"res://audio/sfx/shortcut_hold_loop.ogg",
	"res://audio/sfx/step_deck_1.ogg",
	"res://audio/sfx/step_deck_2.ogg",
	"res://audio/sfx/step_deck_3.ogg",
	"res://audio/sfx/step_hardwood_1.ogg",
	"res://audio/sfx/step_hardwood_2.ogg",
	"res://audio/sfx/step_hardwood_3.ogg",
	"res://audio/sfx/step_marble_1.ogg",
	"res://audio/sfx/step_marble_2.ogg",
	"res://audio/sfx/step_marble_3.ogg",
	"res://audio/sfx/step_overload_1.ogg",
	"res://audio/sfx/step_overload_2.ogg",
	"res://audio/sfx/trespass_warning.ogg",
	"res://audio/sfx/ui_hover.ogg",
	"res://audio/sfx/vault_loot.ogg",
]


func _initialize() -> void:
	await _run_all()
	print("")
	print("H20 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	test_audio_files()
	await test_building_footsteps()
	await test_charge_crack_keypad()
	await test_detection_countdown_gadgets_pause_restart()
	await test_shop_hover_cooldown()
	_free_main()


func test_audio_files() -> void:
	_check(AUDIO_FILES.size() == 33, "the polish pack lists 33 audio files")
	for path in AUDIO_FILES:
		_check(load(path) != null, "%s loads" % path)


func test_building_footsteps() -> void:
	var prefixes := {1: "step_marble_", 2: "step_hardwood_", 3: "step_deck_"}
	for building in [1, 2, 3]:
		await load_main()
		main.run_state.job_number = building
		main.start_job_with_seed(70)
		await physics_frame
		main.player.global_position = HeistConfig.PLAYER_SPAWN
		await physics_frame
		var before: int = _step_count(prefixes[building])
		Input.action_press("move_down")
		await physics_frame
		await _simulate_seconds(0.6)
		Input.action_release("move_down")
		_check(_step_count(prefixes[building]) > before, "Building %d walking uses %s footsteps" % [building, prefixes[building]])
		_check(is_equal_approx(main.audio.detect_player.pitch_scale, 1.0), "polish loop players keep pitch_scale 1.0")
		_check(main.audio.detect_player.stream.loop, "detect_loop is set to loop")
		_check(main.audio.shortcut_player.stream.loop, "shortcut_hold_loop is set to loop")


func test_charge_crack_keypad() -> void:
	await load_main()
	Input.action_press("mask_up")
	await physics_frame
	main.simulate(0.1)
	_check(main.audio.charge_player.playing, "holding Space starts criminal_charge")
	Input.action_release("mask_up")
	await physics_frame
	main.simulate(0.05)
	_check(not main.audio.charge_player.playing, "releasing Space early stops criminal_charge")
	_check(main.get_phase_name() == "CASING", "releasing Space early does not go criminal")

	main.mask_up()
	var safe = main.get_containers_by_kind(LootContainer.Kind.DECOY)[0]
	main.player.global_position = safe.global_position
	Input.action_press("interact")
	await physics_frame
	await _simulate_seconds(0.2)
	Input.action_release("interact")
	await physics_frame
	main.simulate(0.05)
	_check(main.audio.heard("crack_cancel"), "releasing E before a safe opens plays crack_cancel")
	_check(not safe.opened, "the canceled safe stays closed")

	main.show_floor_now(3)
	main.player.global_position = main.grand_vault.global_position
	await _tap_e()
	await _tap_key(KEY_1)
	await _tap_key(KEY_ENTER)
	_check(main.audio.heard("keypad_short"), "ENTER with fewer than 3 digits plays keypad_short")
	await _tap_key(KEY_BACKSPACE)
	_check(main.audio.heard("keypad_clear"), "Backspace plays keypad_clear")
	await _tap_key(KEY_ESCAPE)
	_check(main.audio.heard("keypad_close"), "Esc closes the keypad with keypad_close")


func test_detection_countdown_gadgets_pause_restart() -> void:
	await load_main()
	main.mask_up()
	main.player.detection = 0.4
	main.audio.start_detect_loop()
	_check(main.audio.detect_player.playing, "the detection loop can play")
	main.player.detection = 0.0
	main.detection_rose = true
	main._update_detection(0.016)
	_check(main.audio.heard("detect_lost") or not main.audio.detect_player.playing, "losing sight stops the detection loop")

	main.start_alarm()
	main.countdown = 10.0
	main.last_countdown_second = -1
	await _simulate_seconds(0.05)
	_check(main.audio.heard("countdown_final10"), "the last 10 seconds use countdown_final10")

	main.run_state.smoke_charges = 0
	_check(not main.use_smoke(), "smoke fails with 0 charges")
	_check(main.audio.heard("gadget_empty"), "an empty gadget plays gadget_empty")

	main.set_paused(true)
	main.audio.play_unpaused("pause_open")
	_check(main.audio.heard("pause_open"), "pausing can play pause_open")
	_check(not main.audio.pause_player.stream_paused, "pause sounds use a player that is not paused")
	main.set_paused(false)
	main.audio.play_unpaused("pause_close")
	_check(main.audio.heard("pause_close"), "resuming can play pause_close")

	main._handle_restart()
	_check(main.audio.heard("restart"), "restart plays the restart sound")
	_check(not main.audio.detect_player.playing, "restart stops the detection loop")
	_check(not main.audio.shortcut_player.playing, "restart stops the shortcut loop")


func test_shop_hover_cooldown() -> void:
	await load_main()
	main.mask_up()
	main.player.add_loot(800, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	main.try_escape()
	main.simulate(HeistConfig.ESCAPE_BANNER_TIME + 0.05)
	_check(main.get_phase_name() == "SHOP", "the shop opens for the hover check")
	var button: Button = main.van_shop.next_button
	_check(not button.disabled, "NEXT HEIST stays enabled for hover")
	var before: int = main.audio.count_cue("ui_hover")
	main._on_shop_hover(button)
	_check(main.audio.count_cue("ui_hover") == before + 1, "the first shop hover plays ui_hover")
	main._on_shop_hover(button)
	_check(main.audio.count_cue("ui_hover") == before + 1, "two shop hovers within 0.1 seconds play ui_hover once")
	await _simulate_seconds(0.4)
	main._on_shop_hover(button)
	_check(main.audio.count_cue("ui_hover") == before + 2, "shop hovers 0.4 seconds apart play ui_hover each time")


func _step_count(prefix: String) -> int:
	var total := 0
	for cue in main.audio.history:
		if str(cue).begins_with(prefix):
			total += 1
	return total


func _tap_e() -> void:
	await _press_key(KEY_E)
	main.simulate(1.0 / 60.0)
	await _release_key(KEY_E)


func _tap_key(keycode: int) -> void:
	await _press_key(keycode)
	if main != null:
		main.simulate(1.0 / 60.0)
	await _release_key(keycode)


func _press_key(keycode: int) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = true
	Input.parse_input_event(event)
	await physics_frame


func _release_key(keycode: int) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = false
	Input.parse_input_event(event)
	await physics_frame


func _simulate_seconds(seconds: float) -> void:
	var left := seconds
	while left > 0.0:
		var dt := minf(1.0 / 60.0, left)
		main.simulate(dt)
		await physics_frame
		left -= dt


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
