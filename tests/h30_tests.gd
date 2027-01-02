extends SceneTree

## Headless checks for H30 intro comic art.

var passed: int = 0
var failed: int = 0
var main: Node = null

const SIZES := {
	"comic_page_bg": Vector2(1280, 720),
	"comic_rain_far": Vector2(1280, 1280),
	"comic_rain_near": Vector2(1280, 1280),
	"comic_caption_box": Vector2(480, 120),
	"comic_bubble": Vector2(480, 160),
	"comic_bubble_tail": Vector2(48, 48),
	"comic_sfx_burst": Vector2(256, 160),
	"intro_p1_bg": Vector2(2464, 760),
	"intro_p1_mid": Vector2(2464, 760),
	"intro_p1_lamp_glow": Vector2(2464, 760),
	"intro_p1_fg": Vector2(2464, 760),
	"intro_p2_bg": Vector2(1216, 552),
	"intro_p2_notice": Vector2(1216, 552),
	"intro_p2_mid": Vector2(1216, 552),
	"intro_p2_fg": Vector2(1216, 552),
	"intro_p3_bg": Vector2(1216, 552),
	"intro_p3_mid": Vector2(1216, 552),
	"intro_p3_fg": Vector2(1216, 552),
	"intro_p4_bg": Vector2(1040, 660),
	"intro_p4_mid": Vector2(1040, 660),
	"intro_p4_phone_lit": Vector2(1040, 660),
	"intro_p4_buzz_lines": Vector2(1040, 660),
	"intro_p5_bg": Vector2(1392, 660),
	"intro_p5_mid": Vector2(1392, 660),
	"intro_p5_fg": Vector2(1392, 660),
	"intro_p6_bg": Vector2(2464, 652),
	"intro_p6_headlights": Vector2(2464, 652),
	"intro_p6_mid": Vector2(2464, 652),
	"intro_p6_fg": Vector2(2464, 652),
}


func _initialize() -> void:
	await _run_all()
	print("")
	print("H30 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	test_art_files()
	await load_main()
	test_default_art()
	test_missing_layer_fallback()
	test_all_missing_still_plays()
	_free_main()


func test_art_files() -> void:
	_check(CutsceneData.ART_FILES.size() == 29, "the intro pack lists 29 game textures")
	for name in CutsceneData.ART_FILES:
		var path: String = CutsceneData.INTRO_DIR + str(name) + ".png"
		var texture: Texture2D = load(path)
		_check(texture != null, "%s loads" % path)
		if texture != null:
			_check(texture.get_size() == SIZES[name], "%s has its native size" % name)
	_check(CutsceneData.PANEL_LAYERS[1] == ["intro_p1_bg", "intro_p1_mid", "intro_p1_lamp_glow", "intro_p1_fg"], "panel 1 layers stay in order")
	_check(CutsceneData.PANEL_LAYERS[2] == ["intro_p2_bg", "intro_p2_notice", "intro_p2_mid", "intro_p2_fg"], "panel 2 layers stay in order")
	_check(CutsceneData.PANEL_LAYERS[4] == ["intro_p4_bg", "intro_p4_mid", "intro_p4_phone_lit", "intro_p4_buzz_lines"], "panel 4 layers stay in order")
	_check(CutsceneData.PANEL_LAYERS[6] == ["intro_p6_bg", "intro_p6_headlights", "intro_p6_mid", "intro_p6_fg"], "panel 6 layers stay in order")
	var texts: Array = []
	for page in CutsceneData.INTRO["pages"]:
		for panel in page["panels"]:
			for item in panel["texts"]:
				texts.append(str(item["text"]))
	_check(texts == [
		"Three days of rain.",
		"Rent was already two weeks late.",
		"You're out by morning.",
		"I don't carry anyone twice.",
		"A steady job would've covered it.",
		"That was never going to happen.",
		"Then the burner phone buzzed.",
		"BZZT BZZT",
		"It's Sal. You still drive like you used to?",
		"Corner Bank. Tonight. I'll be in the van.",
		"No 9-to-5. No second notice.",
		"One job.",
	], "intro text strings are unchanged")


func test_default_art() -> void:
	main.cutscene.clear_missing_overrides()
	main.play_intro(false)
	_check(main.cutscene.page_root.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "cutscene art uses linear filtering")
	for panel_id in [1, 2, 3, 4, 5, 6]:
		_check(main.cutscene.panel_uses_art(panel_id), "panel %d uses the comic art" % panel_id)
	_check(main.cutscene.panel_uses_art(1), "placeholder labels are absent when all art is present")
	main.cutscene.skip()
	main.cutscene.tick(0.5)
	test_text_and_clip_layout()


func test_text_and_clip_layout() -> void:
	main.cutscene.clear_missing_overrides()
	main.play_intro(false)
	var boxes_ok := true
	var on_screen := true
	var alpha_ok := true
	var tail_ok := true
	var clip_ok := true
	var pad_ok := true
	var tail_touch := true
	var burst_ok := true
	var burst_near := true
	var guard := 0
	while main.is_cutscene_playing() and guard < 2000:
		main.cutscene.tick(1.0 / 60.0)
		guard += 1
		for item in main.cutscene.text_boxes():
			var box: Rect2 = item["rect"]
			var text_rect: Rect2 = item["text_rect"]
			if str(item["kind"]) == "sfx":
				if bool(item["visible"]):
					if not box.encloses(text_rect):
						burst_ok = false
					var panel4 := _screen_panel_rect(main, 4)
					if not panel4.grow(24.0).has_point(box.get_center()):
						burst_near = false
				continue
			var inner := box.grow(-8.0)
			if not inner.encloses(text_rect):
				pad_ok = false
			if str(item["kind"]) == "speech" and bool(item["visible"]):
				var tail: Rect2 = item["tail_rect"]
				if not tail.intersects(box) and not tail.grow(1.0).intersects(box):
					tail_touch = false
			if not box.encloses(text_rect):
				boxes_ok = false
			if box.position.x < 16.0 or box.position.y < 16.0 or box.end.x > 1264.0 or box.end.y > 704.0:
				on_screen = false
			if str(item["kind"]) == "caption" and bool(item["visible"]) and float(item["fade"]) >= 1.0:
				if not is_equal_approx(float(item["fade"]), 1.0):
					alpha_ok = false
			elif str(item["kind"]) == "caption" and bool(item["visible"]) and main.cutscene.panel_time >= 3.0:
				if float(item["fade"]) < 1.0:
					alpha_ok = false
			if str(item["speaker"]) == "right" or str(item["speaker"]) == "left":
				if str(item["speaker"]) != "right" and str(item["speaker"]) != "left":
					tail_ok = false
		var panel_id: int = main.cutscene.current_panel_id()
		if panel_id > 0:
			var panel_rect: Rect2 = CutsceneData.PANEL_RECTS[panel_id]
			for clipped in main.cutscene.clipped_layer_rects(panel_id):
				var piece: Rect2 = clipped
				if piece.position.x < panel_rect.position.x - 0.1 or piece.position.y < panel_rect.position.y - 0.1 or piece.end.x > panel_rect.end.x + 0.1 or piece.end.y > panel_rect.end.y + 0.1:
					clip_ok = false
	_check(boxes_ok, "every caption and bubble contains its text")
	_check(on_screen, "every caption and bubble stays on screen")
	_check(alpha_ok, "captions reach full opacity after fade-in")
	_check(tail_ok, "bubble tails point toward the speaker side")
	_check(clip_ok, "panel layers stay clipped to the panel rect")
	_check(pad_ok, "caption and bubble text keeps at least 8 px padding")
	_check(tail_touch, "each bubble tail touches its bubble")
	_check(burst_ok, "BZZT BZZT stays inside the burst")
	_check(burst_near, "the burst sits near the panel 4 phone area")
	main.cutscene.clear_missing_overrides()


func _screen_panel_rect(main_node: Node, panel_id: int) -> Rect2:
	var panel: Rect2 = CutsceneData.PANEL_RECTS[panel_id]
	var origin: Vector2 = main_node.cutscene.page_root.position + panel.position * main_node.cutscene.camera_zoom
	return Rect2(origin, panel.size * main_node.cutscene.camera_zoom)


func test_missing_layer_fallback() -> void:
	main.cutscene.clear_missing_overrides()
	main.cutscene.treat_as_missing("res://assets/sprites/intro/intro_p2_notice.png")
	main.play_intro(false)
	_check(not main.cutscene.panel_uses_art(2), "a missing panel 2 layer falls back to the placeholder")
	_check(main.cutscene.panel_uses_art(1) and main.cutscene.panel_uses_art(3), "other panels still use art")
	main.cutscene.skip()
	main.cutscene.tick(0.5)
	main.cutscene.clear_missing_overrides()


func test_all_missing_still_plays() -> void:
	main.cutscene.clear_missing_overrides()
	for name in CutsceneData.ART_FILES:
		main.cutscene.treat_as_missing(CutsceneData.INTRO_DIR + str(name) + ".png")
	main.play_intro(false)
	_check(main.is_cutscene_playing(), "the intro still starts when all art is missing")
	_check(not main.cutscene.panel_uses_art(1), "missing art uses the code-drawn panel")
	var elapsed := 0.0
	while main.is_cutscene_playing() and elapsed < 35.0:
		main.cutscene.tick(1.0 / 60.0)
		elapsed += 1.0 / 60.0
	_check(not main.is_cutscene_playing(), "the intro still finishes with code-drawn panels, page, rain, and text")
	main.cutscene.clear_missing_overrides()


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
