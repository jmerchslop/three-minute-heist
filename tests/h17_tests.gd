extends SceneTree

## Headless checks for H17 dialogue box preview.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H17 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await load_main()
	test_starts_closed()
	test_preview_opens_and_types()
	test_advance_and_speaker_change()
	test_skip_closes_from_middle()
	await test_dialogue_blocks_play()
	await test_escape_shop_and_run_complete()
	_free_main()


func test_starts_closed() -> void:
	_check(not main.is_dialogue_open(), "no dialogue is open when the main scene starts")
	_check(main.dialogue.layer == 18, "dialogue uses CanvasLayer 18")


func test_preview_opens_and_types() -> void:
	_check(main.start_conversation("preview"), "the sample conversation starts")
	_check(main.is_dialogue_open(), "starting the sample conversation opens the dialogue")
	main.dialogue._process(0.2)
	_check(main.dialogue.dim_alpha() > 0.3, "the background dim is showing")
	_check(main.dialogue.current_speaker() == "vale", "the first speaker is Ms. Vale")
	_check(main.dialogue.current_name() == "MS. VALE", "the name plate shows MS. VALE")
	var saw_open := false
	var saw_closed := false
	for i in 8:
		main.dialogue._process(0.12)
		if main.dialogue.portrait_mouth_open():
			saw_open = true
		else:
			saw_closed = true
	_check(saw_open and saw_closed, "the portrait mouth changes while the line is typing")
	if main.dialogue.line_is_complete():
		main.dialogue.skip()
		main.dialogue._process(0.25)
		main.start_conversation("preview")
		main.dialogue._process(0.05)
	_check(not main.dialogue.line_is_complete(), "the first line is still typing before the finish press")
	main.dialogue.advance()
	_check(main.dialogue.line_is_complete(), "the first advance finishes the typing line")
	main.dialogue._process(0.01)
	_check(not main.dialogue.portrait_mouth_open(), "the portrait holds the closed mouth when the line is done")


func test_advance_and_speaker_change() -> void:
	main.dialogue.advance()
	_check(main.dialogue.current_speaker() == "rookie", "the next line changes the speaker to the Rookie")
	_check(main.dialogue.current_name() == "ROOKIE", "the name plate changes to ROOKIE")
	_check(not main.dialogue.line_is_complete(), "the Rookie line starts out still typing")
	main.dialogue.advance()
	_check(main.dialogue.line_is_complete(), "advancing a typing line finishes it first")
	_check(main.dialogue.current_speaker() == "rookie", "finishing the typing line does not skip ahead")
	main.dialogue.advance()
	_check(main.dialogue.current_speaker() == "sal", "the third line changes the speaker to Sal")
	_check(main.dialogue.current_name() == "SAL", "the name plate changes to SAL")
	main.dialogue.advance()
	main.dialogue.advance()
	_check(main.dialogue.current_speaker() == "rookie", "the last line returns to the Rookie")
	main.dialogue.advance()
	main.dialogue.advance()
	_check(main.dialogue.closing, "advancing after the last line starts closing the dialogue")
	main.dialogue._process(0.25)
	_check(not main.is_dialogue_open(), "the dialogue closes after the last line")


func test_skip_closes_from_middle() -> void:
	_check(main.start_conversation("preview"), "F8-style preview can start again after closing")
	main.dialogue.advance()
	main.dialogue.advance()
	_check(main.dialogue.current_speaker() == "rookie", "skip test reaches the middle of the conversation")
	main.dialogue.skip()
	main.dialogue._process(0.25)
	_check(not main.is_dialogue_open(), "skip closes the conversation from the middle")


func test_dialogue_blocks_play() -> void:
	await load_main()
	main.mask_up()
	main.start_alarm()
	var countdown_before: float = main.countdown
	var pos_before: Vector2 = main.player.global_position
	_check(main.start_conversation("preview"), "dialogue can open during the alarm")
	Input.action_press("move_right")
	main.simulate(0.5)
	Input.action_release("move_right")
	_check(main.player.global_position.distance_to(pos_before) < 0.1, "player movement does nothing while dialogue is open")
	_check(is_equal_approx(main.countdown, countdown_before), "the alarm countdown does not go down while dialogue is open")
	var floor_before: int = main.floor_number
	var restart := InputEventKey.new()
	restart.keycode = KEY_R
	restart.physical_keycode = KEY_R
	restart.pressed = true
	Input.parse_input_event(restart)
	await process_frame
	_check(main.floor_number == floor_before and main.is_dialogue_open(), "R restart does nothing while dialogue is open")
	main.dialogue.skip()
	main.dialogue._process(0.25)
	_check(not main.is_dialogue_open(), "dialogue closes after skip")
	Input.action_press("move_right")
	main.simulate(0.25)
	Input.action_release("move_right")
	_check(main.player.global_position.x > pos_before.x + 1.0, "movement works again after dialogue closes")
	main.simulate(0.5)
	_check(main.countdown < countdown_before, "the alarm countdown works again after dialogue closes")


func test_escape_shop_and_run_complete() -> void:
	await load_main()
	_check(not main.is_dialogue_open(), "normal play starts with no dialogue")
	main.mask_up()
	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	_check(main.try_escape(), "Job 1 can still escape with loot")
	_check(main.get_phase_name() == "ESCAPED", "Job 1 escape still shows ESCAPED")
	main.simulate(HeistConfig.ESCAPE_BANNER_TIME + 0.05)
	_check(main.get_phase_name() == "SHOP", "the shop still opens after escape")
	main.run_state.job_number = 3
	main.start_job_with_seed(70)
	await physics_frame
	main.mask_up()
	main.player.add_loot(200, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	_check(main.try_escape(), "Job 3 can still escape with loot")
	_check(main.get_phase_name() == "RUN_COMPLETE", "Job 3 escape still completes the run")
	_check(not main.is_dialogue_open(), "escape and run complete do not open dialogue")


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
