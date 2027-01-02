extends SceneTree

## Headless checks for H28 detection hold and slow drain.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H28 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await test_hold_and_slow_drain()
	await test_seen_again_and_sneak_and_alarm()
	_free_main()


func test_hold_and_slow_drain() -> void:
	await load_main()
	main.player.detection = 0.5
	main.player.drain_hold = HeistConfig.DETECT_DRAIN_DELAY
	main.player.update_detection(0.9, false)
	_check(is_equal_approx(main.player.detection, 0.5), "the meter does not drop during the first 1.0 s after sight is lost")
	main.player.update_detection(0.2, false)
	_check(is_equal_approx(main.player.detection, 0.5), "the hold finishes before the slow drain starts")
	var before: float = main.player.detection
	main.player.update_detection(1.0, false)
	var dropped: float = before - main.player.detection
	_check(is_equal_approx(dropped, 1.0 / HeistConfig.DETECT_DRAIN_TIME), "after the hold the meter drains at the 6.0 s rate")
	_check(is_equal_approx(HeistConfig.DETECT_DRAIN_TIME, 6.0), "full to empty drain takes 6.0 s")
	_check(is_equal_approx(HeistConfig.DETECT_DRAIN_DELAY, 1.0), "the hold lasts 1.0 s")


func test_seen_again_and_sneak_and_alarm() -> void:
	await load_main()
	main.player.detection = 0.4
	main.player.drain_hold = HeistConfig.DETECT_DRAIN_DELAY
	main.player.update_detection(0.4, false)
	var held: float = main.player.detection
	main.player.sneaking = false
	main.player.update_detection(0.12, true)
	_check(main.player.detection > held, "being seen again during the hold resumes filling from the current value")

	main.player.detection = 0.5
	main.player.drain_hold = 0.0
	main.player.sneaking = true
	main.player.update_detection(1.0, false)
	var sneak_drop: float = 0.5 - main.player.detection
	main.player.detection = 0.5
	main.player.drain_hold = 0.0
	main.player.sneaking = false
	main.player.update_detection(1.0, false)
	var walk_drop: float = 0.5 - main.player.detection
	_check(is_equal_approx(sneak_drop, walk_drop), "sneaking does not change the drain")

	main.mask_up()
	main.player.detection = 1.0
	main.start_alarm()
	_check(main.player.detection == 0.0, "the alarm start still resets the meter to 0")
	_check(is_equal_approx(main.player.drain_hold, HeistConfig.DETECT_DRAIN_DELAY), "the alarm start clears the hold timer")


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
