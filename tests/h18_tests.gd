extends SceneTree

## Headless checks for H18 story save and intro cutscene.

var passed: int = 0
var failed: int = 0
var main: Node = null
const TEST_SAVE := "user://h18_test_save.json"


func _initialize() -> void:
	await _run_all()
	print("")
	print("H18 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	test_save_defaults_and_round_trip()
	await load_main()
	test_intro_does_not_autoplay()
	await test_cutscene_flow()
	await test_dialogue_after_cutscene()
	_free_main()
	_delete_test_save()


func test_save_defaults_and_round_trip() -> void:
	_delete_test_save()
	var save = load("res://scripts/story_save.gd").new()
	save.save_path = TEST_SAVE
	save.load_save()
	_check(save.intro_seen() == false, "a missing save loads intro_seen false")
	_check(int(save.data.get("offshore_cash", -1)) == 0, "a missing save loads offshore_cash 0")
	save.data["intro_seen"] = true
	save.data["future_flag"] = "keep-me"
	save.save()
	var again = load("res://scripts/story_save.gd").new()
	again.save_path = TEST_SAVE
	again.load_save()
	_check(again.intro_seen() == true, "saving and loading keeps intro_seen")
	_check(str(again.data.get("future_flag", "")) == "keep-me", "saving and loading keeps an unknown key")
	var broken := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	broken.store_string("{not json")
	broken.close()
	var recovered = load("res://scripts/story_save.gd").new()
	recovered.save_path = TEST_SAVE
	recovered.load_save()
	_check(recovered.intro_seen() == false, "a broken save loads the defaults")


func test_intro_does_not_autoplay() -> void:
	_check(OS.get_cmdline_args().has("--script"), "this test run was started with --script")
	_check(not main.is_cutscene_playing(), "the intro does not auto-play during a --script test run")


func test_cutscene_flow() -> void:
	_delete_test_save()
	main.story_save.save_path = TEST_SAVE
	main.story_save.load_save()
	main.play_intro(true)
	_check(main.is_cutscene_playing(), "the intro cutscene can be started from code")
	_check(main.cutscene.current_panel_id() == 1, "the intro shows Page 1 Panel 1 first")
	_check(main.cutscene.covers_viewport() and not main.hud.controls_label.visible, "panel 1 focus covers the viewport and hides the HUD controls")
	var seen: Array = [1]
	var captions_on_screen := true
	var viewport_covered := true
	var controls_hidden := true
	var start_pos: Vector2 = main.player.global_position
	Input.action_press("move_right")
	main.simulate(0.2)
	Input.action_release("move_right")
	_check(main.player.global_position.distance_to(start_pos) < 0.5, "the player cannot move while the cutscene plays")
	var elapsed := 0.0
	while main.is_cutscene_playing() and elapsed < 35.0:
		main.cutscene.tick(1.0 / 60.0)
		elapsed += 1.0 / 60.0
		var panel_id: int = main.cutscene.current_panel_id()
		if panel_id > 0 and not seen.has(panel_id):
			seen.append(panel_id)
			if not main.cutscene.covers_viewport():
				viewport_covered = false
			if main.hud.controls_label.visible:
				controls_hidden = false
		for caption_rect in main.cutscene.visible_caption_rects():
			var box: Rect2 = caption_rect
			if box.position.x < 16.0 or box.position.y < 16.0 or box.end.x > 1264.0 or box.end.y > 704.0:
				captions_on_screen = false
	_check(seen == [1, 2, 3, 4, 5, 6], "the intro moves through all 6 panels")
	_check(captions_on_screen, "every caption stays fully on screen through each panel zoom")
	_check(viewport_covered and controls_hidden, "each panel focus covers the full viewport and hides the HUD controls")
	_check(main.hud.controls_label.visible, "the HUD controls are visible again after the cutscene")
	_check(elapsed >= 20.0 and elapsed <= 30.0, "the full intro length with no input is between 20 and 30 seconds")
	_check(not main.is_cutscene_playing(), "the intro finishes on its own")
	main.story_save.load_save()
	_check(main.story_save.intro_seen(), "finishing the intro sets intro_seen in the test save")

	main.story_save.data["intro_seen"] = false
	main.story_save.save()
	main.play_intro(true)
	main.cutscene.skip()
	main.cutscene.tick(0.5)
	_check(not main.is_cutscene_playing(), "skipping ends the cutscene")
	main.story_save.load_save()
	_check(main.story_save.intro_seen(), "skipping sets intro_seen in the test save")

	var before: Vector2 = main.player.global_position
	Input.action_press("move_down")
	await physics_frame
	main.simulate(0.2)
	Input.action_release("move_down")
	_check(main.player.global_position.distance_to(before) > 1.0, "the player can move after the cutscene ends")


func test_dialogue_after_cutscene() -> void:
	_check(main.start_conversation("preview"), "F8 dialogue still opens after the cutscene")
	_check(main.is_dialogue_open(), "the dialogue box is open")
	main.dialogue.skip()
	main.dialogue._process(0.25)
	_check(not main.is_dialogue_open(), "the dialogue box closes after the cutscene")


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))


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
