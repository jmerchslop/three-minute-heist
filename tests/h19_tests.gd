extends SceneTree

## Headless checks for H19 must-have sound effects and ambience.

var passed: int = 0
var failed: int = 0
var main: Node = null

const AUDIO_FILES := [
	"res://audio/ambience/amb_alarm_siren.ogg",
	"res://audio/ambience/amb_art_gallery.ogg",
	"res://audio/ambience/amb_corner_bank.ogg",
	"res://audio/ambience/amb_vault_hq.ogg",
	"res://audio/sfx/alarm_start.ogg",
	"res://audio/sfx/bag_full.ogg",
	"res://audio/sfx/breaker_flip.ogg",
	"res://audio/sfx/camera_disabled.ogg",
	"res://audio/sfx/caught.ogg",
	"res://audio/sfx/clue_found.ogg",
	"res://audio/sfx/code_clue_read.ogg",
	"res://audio/sfx/countdown_paused.ogg",
	"res://audio/sfx/countdown_tick.ogg",
	"res://audio/sfx/crack_drawer_loop.ogg",
	"res://audio/sfx/crack_safe_loop.ogg",
	"res://audio/sfx/denied.ogg",
	"res://audio/sfx/detect_start.ogg",
	"res://audio/sfx/drawer_open.ogg",
	"res://audio/sfx/emp_pulse.ogg",
	"res://audio/sfx/go_criminal.ogg",
	"res://audio/sfx/greed_drop.ogg",
	"res://audio/sfx/greed_overload.ogg",
	"res://audio/sfx/greed_pickup.ogg",
	"res://audio/sfx/keypad_digit.ogg",
	"res://audio/sfx/keypad_open.ogg",
	"res://audio/sfx/keypad_wrong.ogg",
	"res://audio/sfx/latch_open.ogg",
	"res://audio/sfx/loot_cash.ogg",
	"res://audio/sfx/main_safe_open.ogg",
	"res://audio/sfx/safe_open.ogg",
	"res://audio/sfx/shop_buy.ogg",
	"res://audio/sfx/shop_next_heist.ogg",
	"res://audio/sfx/shop_reroll.ogg",
	"res://audio/sfx/smoke_throw.ogg",
	"res://audio/sfx/spotted_alarm.ogg",
	"res://audio/sfx/stairs_down.ogg",
	"res://audio/sfx/stairs_up.ogg",
	"res://audio/sfx/step_sneak_1.ogg",
	"res://audio/sfx/step_sneak_2.ogg",
	"res://audio/sfx/step_sneak_3.ogg",
	"res://audio/sfx/step_walk_1.ogg",
	"res://audio/sfx/step_walk_2.ogg",
	"res://audio/sfx/step_walk_3.ogg",
	"res://audio/sfx/time_up.ogg",
	"res://audio/sfx/ui_click.ogg",
	"res://audio/sfx/van_escape.ogg",
	"res://audio/sfx/vault_open.ogg",
	"res://audio/sfx/vault_ping.ogg",
	"res://audio/sfx/vent_crawl.ogg",
]
const LOOP_FILES := [
	"amb_corner_bank",
	"amb_art_gallery",
	"amb_vault_hq",
	"amb_alarm_siren",
	"crack_drawer_loop",
	"crack_safe_loop",
]


func _initialize() -> void:
	await _run_all()
	print("")
	print("H19 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	test_audio_files()
	await load_main()
	test_players_and_loops()
	await test_ambience_per_building()
	await test_footsteps_and_denied()
	await test_crack_vault_stairs_greed_escape()
	await test_alarm_countdown_pause_and_bust()
	await test_shop_sounds()
	await test_end_of_job_ambience_and_delayed_sounds()
	_free_main()


func test_audio_files() -> void:
	_check(AUDIO_FILES.size() == 49, "the must-have pack lists 49 audio files")
	for path in AUDIO_FILES:
		_check(load(path) != null, "%s loads" % path)
	_check(FileAccess.file_exists("res://audio/licenses.md"), "audio/licenses.md is present")


func test_players_and_loops() -> void:
	for cue in main.audio.STREAMS.keys():
		var stream: AudioStream = main.audio.STREAMS[cue]
		var should_loop: bool = LOOP_FILES.has(cue)
		_check(stream is AudioStreamOggVorbis and (stream as AudioStreamOggVorbis).loop == should_loop, "%s loop flag is %s" % [cue, should_loop])
	for player in main.audio.all_players():
		_check(is_equal_approx(player.pitch_scale, 1.0), "audio player pitch_scale stays 1.0")


func test_ambience_per_building() -> void:
	for building in [1, 2, 3]:
		main.run_state.job_number = building
		main.start_job_with_seed(70)
		await physics_frame
		var cue: String = main._ambience_for_job(building)
		_check(main.audio.ambience_cue == cue, "Building %d starts %s" % [building, cue])
		var before: int = main.audio.count_cue(cue)
		main.show_floor_now(2)
		main.show_floor_now(3)
		main.show_floor_now(1)
		_check(main.audio.ambience_cue == cue, "Building %d keeps the same ambience across floors" % building)
		_check(main.audio.ambience_player.playing, "Building %d ambience stays playing after stairs" % building)
		_check(main.audio.count_cue(cue) == before, "Building %d does not restart ambience between floors" % building)


func test_footsteps_and_denied() -> void:
	await load_main()
	main.player.global_position = HeistConfig.PLAYER_SPAWN
	await physics_frame
	var walk_before: int = _step_count("step_marble_")
	Input.action_press("move_down")
	await physics_frame
	await _simulate_seconds(0.6)
	Input.action_release("move_down")
	_check(_step_count("step_marble_") > walk_before, "walking plays a walk footstep")
	main.player.global_position = HeistConfig.PLAYER_SPAWN
	await physics_frame
	var sneak_before: int = _step_count("step_sneak_")
	Input.action_press("sneak")
	Input.action_press("move_down")
	await physics_frame
	await _simulate_seconds(0.8)
	Input.action_release("move_down")
	Input.action_release("sneak")
	_check(_step_count("step_sneak_") > sneak_before, "sneaking plays a sneak footstep")
	main.player.global_position = Vector2(56.0, 320.0)
	var blocked_before: int = _step_count("step_walk_")
	Input.action_press("move_left")
	await _simulate_seconds(0.4)
	Input.action_release("move_left")
	_check(_step_count("step_walk_") == blocked_before, "walking into a wall plays no footstep")
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.player.global_position = drawer.global_position
	var denied_before: int = main.audio.count_cue("denied")
	await _tap_e()
	_check(main.audio.count_cue("denied") == denied_before + 1, "casing E at a container plays denied")


func test_crack_vault_stairs_greed_escape() -> void:
	await load_main()
	main.mask_up()
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.player.global_position = drawer.global_position
	Input.action_press("interact")
	await _simulate_seconds(0.15)
	_check(main.audio.crack_player.playing, "holding E starts the cracking loop")
	Input.action_release("interact")
	await _simulate_seconds(0.05)
	_check(not main.audio.crack_player.playing, "releasing E stops the cracking loop")
	Input.action_press("interact")
	await _simulate_seconds(drawer.hold_time + 0.1)
	Input.action_release("interact")
	_check(drawer.opened, "holding E finishes the drawer")
	_check(main.audio.heard("drawer_open"), "finishing a drawer plays drawer_open")
	_check(main.audio.heard("loot_cash"), "finishing a drawer plays loot_cash")

	main.show_floor_now(3)
	main.player.global_position = main.grand_vault.global_position
	await _tap_e()
	_check(main.audio.heard("keypad_open"), "opening the vault keypad plays keypad_open")
	await _tap_key(KEY_1)
	_check(main.audio.heard("keypad_digit"), "a keypad digit plays keypad_digit")
	await _tap_key(KEY_2)
	await _tap_key(KEY_3)
	await _tap_key(KEY_4)
	_check(main.audio.count_cue("keypad_digit") == 3, "a fourth ignored digit makes no extra keypad sound")
	await _tap_key(KEY_BACKSPACE)
	await _tap_key(KEY_BACKSPACE)
	await _tap_key(KEY_BACKSPACE)
	await _tap_key(KEY_0)
	await _tap_key(KEY_0)
	await _tap_key(KEY_0)
	await _tap_key(KEY_ENTER)
	_check(main.audio.heard("keypad_wrong"), "a wrong vault code plays keypad_wrong")
	await _simulate_seconds(0.3)
	_check(main.audio.heard("vault_ping"), "the wrong-code ping plays shortly after")
	await _simulate_seconds(HeistConfig.VAULT_WRONG_CLEAR + 0.05)
	for ch in main.vault_code:
		await _tap_key(KEY_0 + int(ch))
	await _tap_key(KEY_ENTER)
	_check(main.vault_opened, "the correct code opens the vault")
	_check(main.audio.heard("vault_open"), "opening the vault plays vault_open")

	main.show_floor_now(1)
	main.player.global_position = main.stair_nodes[0].global_position
	await _tap_e()
	_check(main.audio.heard("stairs_up"), "using the stairs plays stairs_up")
	await _simulate_seconds(0.4)

	main.show_floor_now(1)
	main.mask_up()
	main.player.add_loot(0, HeistConfig.BAG_CAPACITY)
	main.player.take_greed_carry({"kind": "cash", "name": "Cash Bundle", "cash": 250, "slots": 1, "tier": 1})
	await _tap_key(KEY_G)
	_check(main.audio.heard("greed_drop"), "dropping greed plays greed_drop")
	main.player.global_position = main.dropped_items[0].global_position
	await _tap_e()
	_check(main.audio.heard("greed_pickup"), "picking up greed plays greed_pickup")

	main.player.bag_cash = 200
	main.player.global_position = HeistConfig.VAN_CENTER
	await _tap_e()
	_check(main.get_phase_name() == "ESCAPED", "E at the van escapes")
	_check(main.audio.heard("van_escape"), "escaping plays van_escape")
	_check(not main.audio.siren_player.playing, "escape stops the siren")


func test_alarm_countdown_pause_and_bust() -> void:
	await load_main()
	main.start_alarm()
	_check(main.audio.count_cue("alarm_start") == 1, "the alarm start sound plays once")
	_check(main.audio.siren_player.playing, "the alarm siren starts looping")
	main.start_alarm()
	_check(main.audio.count_cue("alarm_start") == 1, "starting the alarm again does not replay alarm_start")
	main.countdown = 30.0
	main.last_countdown_second = -1
	var ticks_before: int = main.audio.count_cue("countdown_tick")
	await _simulate_seconds(19.2)
	_check(main.audio.count_cue("countdown_tick") >= ticks_before + 19, "countdown ticks play once per second from 30 through 11")
	main.set_paused(true)
	_check(main.audio.audio_paused, "pause freezes audio")
	main.set_paused(false)
	_check(not main.audio.audio_paused, "unpausing resumes audio")
	main.force_bust()
	_check(not main.audio.siren_player.playing, "a bust stops the siren")
	main.reset_heist()
	await physics_frame
	_check(not main.audio.siren_player.playing, "restart stops the siren")
	_check(main.audio.ambience_cue == "amb_corner_bank", "restart starts the building ambience again")


func test_shop_sounds() -> void:
	await load_main()
	main.mask_up()
	main.player.add_loot(800, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	main.try_escape()
	main.simulate(HeistConfig.ESCAPE_BANNER_TIME + 0.05)
	_check(main.get_phase_name() == "SHOP", "the shop opens after escape")
	main.run_state.banked_cash = 20000
	main.van_shop.refresh()
	main._on_shop_buy(0)
	_check(main.audio.heard("ui_click"), "a shop button click plays ui_click")
	_check(main.audio.heard("shop_buy"), "a successful shop purchase plays shop_buy")
	main._on_shop_reroll()
	_check(main.audio.heard("shop_reroll"), "a successful reroll plays shop_reroll")
	main.go_to_next_heist()
	_check(main.audio.heard("shop_next_heist"), "NEXT HEIST plays shop_next_heist")
	_check(main.audio.ambience_cue == "amb_art_gallery", "Art Gallery starts its own ambience")


func test_end_of_job_ambience_and_delayed_sounds() -> void:
	await load_main()
	main.mask_up()
	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	_check(main.try_escape(), "escape succeeds for the ambience fade check")
	await _simulate_seconds(0.5)
	_check(not main.audio.ambience_player.playing, "escape fades the building ambience out within 0.5 seconds")
	await _simulate_seconds(HeistConfig.ESCAPE_BANNER_TIME)
	_check(main.get_phase_name() == "SHOP", "the shop opens after the escape fade")
	_check(not main.audio.ambience_player.playing, "the Van Shop stays silent after the ambience fade")

	await load_main()
	main.mask_up()
	main.force_bust()
	await _simulate_seconds(0.5)
	_check(not main.audio.ambience_player.playing, "a bust fades the building ambience out within 0.5 seconds")
	await _simulate_seconds(0.3)
	_check(not main.audio.ambience_player.playing, "ambience stays stopped after a bust")

	await load_main()
	main.mask_up()
	main.show_floor_now(3)
	main.player.global_position = main.grand_vault.global_position
	await _tap_e()
	main.submit_vault_code("000")
	_check(main.audio.heard("keypad_wrong"), "a wrong code schedules the delayed vault ping")
	_check(not main.audio.heard("vault_ping"), "the vault ping has not played yet")
	main.force_bust()
	await _simulate_seconds(0.4)
	_check(not main.audio.heard("vault_ping"), "ending the job cancels a pending vault ping")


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
