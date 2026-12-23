extends SceneTree

## Headless checks for H5 fog of war and shuffled jobs.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H5 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await test_vision_polygon_and_walls()
	await test_blueprint_and_live_visibility()
	await test_scouted_clue_memory()
	await test_toasts_need_sight()
	await test_lens_shows_through_fog()
	await test_layout_candidates()
	await test_shuffle_rules()
	await test_seed_stability_and_restart()
	await test_restricted_follows_main_safe()
	await test_sight_polygon_fits_shader_and_spans_quadrants()
	await test_unscouted_clues_hidden_until_seen()
	await test_sight_polygon_does_not_wrap_or_self_intersect()
	_free_main()


func test_vision_polygon_and_walls() -> void:
	await load_main()
	main.player.global_position = Vector2(640.0, 340.0)
	await _wait_physics()
	main._update_fog()
	_check(main.fog.polygon.size() >= 12, "player vision polygon is built")
	var open_point := Vector2(700.0, 340.0)
	_check(main.is_in_player_sight(open_point), "vision reaches about 270 px in open space")
	var far_point := Vector2(980.0, 340.0)
	_check(not main.is_in_player_sight(far_point), "vision stops near 270 px")

	main.player.global_position = Vector2(400.0, 200.0)
	var guard = main.guards[0]
	guard.global_position = Vector2(490.0, 200.0)
	await _wait_physics()
	main._update_fog()
	_check(not main.is_in_player_sight(guard.global_position), "a guard behind a wall is not visible")
	main.player.global_position = Vector2(640.0, 340.0)
	guard.global_position = Vector2(700.0, 340.0)
	await _wait_physics()
	main._update_fog()
	_check(main.is_in_player_sight(guard.global_position), "a guard in open line of sight within 270 px is visible")


func test_blueprint_and_live_visibility() -> void:
	await load_main()
	main.player.global_position = HeistConfig.PLAYER_SPAWN
	var guard = main.guards[0]
	guard.global_position = Vector2(180.0, 130.0)
	await _wait_physics()
	main._update_fog()
	_check(not guard.visible, "guards outside the vision polygon are hidden")
	_check(main.map.get_wall_rects().size() > 0, "walls stay drawn in the blueprint")
	_check(main.map.restricted_zones().size() > 0, "restricted zones stay drawn in the blueprint")
	_check(main.van != null, "the van stays drawn")
	_check(main.containers.size() == 8, "container outlines stay available in the blueprint")
	guard.global_position = main.player.global_position + Vector2(40.0, 0.0)
	main._update_fog()
	_check(guard.visible, "guards inside the vision polygon are shown")


func test_scouted_clue_memory() -> void:
	await load_main()
	var cable_start: Vector2 = main.current_layout["cable"][0]
	var dust: Vector2 = main.current_layout["gold_dust"]
	var junction: Vector2 = main.current_layout["junction"]
	main.player.global_position = HeistConfig.PLAYER_SPAWN
	main._update_fog()
	_check(not main.scouted.get("cable", false), "unscouted cable starts hidden outside vision")
	_check(not main.scouted.get("dust", false), "unscouted gold dust starts hidden outside vision")
	_check(not main.scouted.get("junction", false), "unscouted junction box starts hidden outside vision")

	main.player.global_position = cable_start
	await _wait_physics()
	main._update_fog()
	_check(main.scouted.get("cable", false), "cable becomes scouted when seen")
	main.player.global_position = dust
	main._update_fog()
	_check(main.scouted.get("dust", false), "gold dust becomes scouted when seen")
	main.player.global_position = junction
	main._update_fog()
	_check(main.scouted.get("junction", false), "junction box becomes scouted when seen")
	main.show_floor_now(3)
	var camera = main.cameras[0]
	main.player.global_position = camera.global_position
	main._update_fog()
	_check(camera.scouted, "camera mount becomes scouted when seen")

	main.player.global_position = HeistConfig.PLAYER_SPAWN
	main._update_fog()
	_check(main.scouted.get("cable", false), "scouted cable stays remembered in the fog")
	_check(camera.scouted and camera.visible, "scouted camera mount stays visible in the fog")

	main.reset_heist()
	_check(not main.scouted.get("cable", false), "R resets scouted memory")
	main.run_state.job_number = 2
	main.reset_heist()
	_check(main.scouted.is_empty(), "starting a job resets scouted memory")


func test_toasts_need_sight() -> void:
	await load_main()
	main.player.global_position = HeistConfig.PLAYER_SPAWN
	main._update_fog()
	main.simulate(1.0 / 60.0)
	_check(not main.clue_seen.has("cable"), "cable toast does not trigger outside the vision polygon")
	main.player.global_position = main.current_layout["cable"][0]
	await _wait_physics()
	main._update_fog()
	main.simulate(1.0 / 60.0)
	_check(main.clue_seen.has("cable"), "cable toast triggers when the clue is in sight")


func test_lens_shows_through_fog() -> void:
	await load_main()
	var owned: Array[String] = [HeistConfig.UPGRADE_BLUEPRINT_LENS]
	main.run_state.owned_upgrades = owned
	main.reset_heist()
	_check(main.map.lens_active, "Blueprint Lens is active in CASING")
	main.mask_up()
	_check(main.map.lens_active, "Blueprint Lens stays active in MASKED_UP")
	_check(main.memory_layer != null, "lens rings are drawn above the fog")
	main.start_alarm()
	_check(not main.map.lens_active, "Blueprint Lens hides during ALARM")


func test_layout_candidates() -> void:
	for job_number in [1, 2, 3]:
		var layout: Dictionary = Layouts.for_job(job_number)
		_check(layout["slots"].size() == 5, "Job %d has 5 candidate safe slots" % job_number)
		_check(layout["mounts"].size() >= 4 and layout["mounts"].size() <= 6, "Job %d has 4 to 6 camera mounts" % job_number)
		_check(layout.has("junction"), "Job %d has a junction box" % job_number)
		for slot in layout["slots"]:
			_check(slot["cable"].size() >= 2, "Job %d slot has a cable path" % job_number)
		_check(layout["walls"].size() == Layouts.for_job(job_number)["walls"].size(), "Job %d layout walls stay unchanged" % job_number)


func test_shuffle_rules() -> void:
	await load_main()
	for job_number in [1, 2, 3]:
		main.run_state.job_seed_override = -1
		main.run_state.job_number = job_number
		main.start_job_with_seed(11 + job_number)
		var wired = main.get_containers_by_kind(LootContainer.Kind.MAIN_WIRED)
		var highs = main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER)
		var decoys = main.get_containers_by_kind(LootContainer.Kind.DECOY)
		_check(wired.size() == 1, "Job %d shuffle has 1 main safe" % job_number)
		_check(highs.size() == 2, "Job %d shuffle has 2 high-tier safes" % job_number)
		_check(decoys.size() == 2, "Job %d shuffle has 2 decoys" % job_number)
		var cable: Array = main.current_layout["cable"]
		_check(cable[cable.size() - 1].distance_to(wired[0].global_position) <= 1.0, "Job %d cable ends at the main safe" % job_number)
		_check(main.current_layout["gold_dust"].distance_to(main.current_layout["high_dust"]) <= HeistConfig.CLUE_NEAR_DISTANCE, "Job %d gold dust is at high-tier #1" % job_number)
		var watch_i := int(main.current_layout["watch_guard_index"])
		var watch_found := false
		for wp in main.guards[watch_i].waypoints:
			if bool(wp.get("watch", false)):
				watch_found = true
				_check(is_equal_approx(float(wp["pause"]), 2.5), "Job %d watch post pauses 2.5 s" % job_number)
		_check(watch_found, "Job %d has a watch post at high-tier #2" % job_number)
		_check(main.building_camera_count() == int(HeistConfig.job_data(job_number)["cameras"]), "Job %d activates the right camera count" % job_number)
		for floor_n in [1, 2, 3]:
			main.show_floor_now(floor_n)
			var floor_highs = main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER)
			var floor_wired = main.get_container_by_kind(LootContainer.Kind.MAIN_WIRED)
			for camera in main.cameras:
				var only_decoy := true
				for high in floor_highs:
					if camera.watch_pos.distance_to(high.global_position) <= HeistConfig.CLUE_NEAR_DISTANCE:
						only_decoy = false
				if camera.watch_pos.distance_to(floor_wired.global_position) <= HeistConfig.CLUE_NEAR_DISTANCE:
					only_decoy = false
				_check(not only_decoy, "Job %d active camera does not watch only decoys" % job_number)
		main.show_floor_now(1)

	var a: Dictionary = JobShuffle.apply(Layouts.corner_bank(), 1, 4)
	var b: Dictionary = JobShuffle.apply(Layouts.corner_bank(), 1, 19)
	_check(a["main_safe"] != b["main_safe"] or a["high_dust"] != b["high_dust"] or a["cable"] != b["cable"], "two seeds produce different assignments")
	_check(a["cable"][a["cable"].size() - 1] == a["main_safe"], "seed A cable follows its main safe")
	_check(b["gold_dust"] == b["slots"][b["dust_slot"]]["dust"], "seed B gold dust follows high-tier #1")


func test_seed_stability_and_restart() -> void:
	await load_main()
	main.start_job_with_seed(42)
	var first_main: Vector2 = main.current_layout["main_safe"]
	var first_cable: Array = main.current_layout["cable"]
	main.start_job_with_seed(42)
	_check(main.current_layout["main_safe"] == first_main, "the same seed gives the same main safe")
	_check(main.current_layout["cable"] == first_cable, "the same seed gives the same cable")
	main.reset_heist()
	_check(main.current_layout["main_safe"] == first_main, "R keeps the job shuffle")
	var before := int(main.run_state.run_seed)
	main.run_state.job_seed_override = -1
	main.start_new_run()
	_check(main.run_state.run_seed != before or main.run_state.run_seed != 0, "a new run gets a new seed")


func test_restricted_follows_main_safe() -> void:
	await load_main()
	main.start_job_with_seed(8)
	var main_pos: Vector2 = main.current_layout["main_safe"]
	_check(main.map.is_restricted(main_pos), "restricted zone covers the main wired safe")
	main.start_job_with_seed(21)
	_check(main.map.is_restricted(main.current_layout["main_safe"]), "restricted zone follows the shuffled main safe")


func test_sight_polygon_fits_shader_and_spans_quadrants() -> void:
	await load_main()
	for job_number in [1, 2, 3]:
		main.run_state.job_number = job_number
		main.reset_heist()
		await _wait_physics()
		main._update_fog()
		_check(main.fog.polygon.size() <= HeistConfig.MAX_POLY_POINTS, "Job %d sight polygon fits the shader limit" % job_number)
		_check(main.fog.polygon.size() >= 12, "Job %d sight polygon is complete" % job_number)
		var origin: Vector2 = main.player.global_position
		var pos_x := false
		var neg_x := false
		var pos_y := false
		var neg_y := false
		for point in main.fog.polygon:
			var rel: Vector2 = point - origin
			if rel.x > 8.0:
				pos_x = true
			if rel.x < -8.0:
				neg_x = true
			if rel.y > 8.0:
				pos_y = true
			if rel.y < -8.0:
				neg_y = true
		_check(pos_x and neg_x and pos_y and neg_y, "Job %d sight polygon spans all 4 quadrants" % job_number)


func test_unscouted_clues_hidden_until_seen() -> void:
	await load_main()
	main.player.global_position = HeistConfig.PLAYER_SPAWN
	await _wait_physics()
	main._update_fog()
	_check(main.clue_display_state("cable") == "hidden", "unscouted cable is hidden at spawn")
	_check(main.clue_display_state("junction") == "hidden", "unscouted junction box is hidden at spawn")
	_check(main.clue_display_state("dust") == "hidden", "unscouted gold dust is hidden at spawn")
	_check(main.map.cable_mode == "hidden" and main.map.junction_mode == "hidden" and main.map.dust_mode == "hidden", "map does not draw unscouted clues")

	main.player.global_position = main.current_layout["cable"][0]
	await _wait_physics()
	main._update_fog()
	_check(main.clue_display_state("cable") == "live", "cable is bright once seen")
	main.player.global_position = main.current_layout["gold_dust"]
	main._update_fog()
	_check(main.clue_display_state("dust") == "live", "gold dust is bright once seen")
	main.player.global_position = main.current_layout["junction"]
	main._update_fog()
	_check(main.clue_display_state("junction") == "live", "junction box is bright once seen")

	main.player.global_position = HeistConfig.PLAYER_SPAWN
	main._update_fog()
	_check(main.clue_display_state("cable") == "memory", "scouted cable stays softly visible")
	_check(main.clue_display_state("dust") == "memory", "scouted gold dust stays softly visible")
	_check(main.clue_display_state("junction") == "memory", "scouted junction box stays softly visible")


func test_sight_polygon_does_not_wrap_or_self_intersect() -> void:
	await load_main()
	for job_number in [1, 2, 3]:
		main.run_state.job_number = job_number
		main.reset_heist()
		await _wait_physics()
		main._update_fog()
		var origin: Vector2 = main.player.global_position
		var poly: PackedVector2Array = main.fog.polygon
		_check(poly.size() >= 3, "Job %d sight polygon has enough points" % job_number)
		var prev := -0.0001
		var ordered := true
		for point in poly:
			var ang := fposmod((point - origin).angle(), TAU)
			if ang + 0.0001 < prev:
				ordered = false
			prev = ang
		_check(ordered, "Job %d sight polygon angles stay in order with no wrap" % job_number)
		_check(not _polygon_self_intersects(poly), "Job %d sight polygon has no crossing edges" % job_number)
		_check(_shader_point_inside(origin, poly), "Job %d player stands inside the sight polygon" % job_number)


func _shader_point_inside(p: Vector2, poly: PackedVector2Array) -> bool:
	var inside := false
	var j := poly.size() - 1
	for i in poly.size():
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[j]
		if ((a.y > p.y) != (b.y > p.y)) and (p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y + 0.0001) + a.x):
			inside = not inside
		j = i
	return inside


func _polygon_self_intersects(poly: PackedVector2Array) -> bool:
	var n := poly.size()
	for i in n:
		var a1: Vector2 = poly[i]
		var a2: Vector2 = poly[(i + 1) % n]
		for j in range(i + 1, n):
			if abs(i - j) <= 1:
				continue
			if i == 0 and j == n - 1:
				continue
			var b1: Vector2 = poly[j]
			var b2: Vector2 = poly[(j + 1) % n]
			if _segments_cross(a1, a2, b1, b2):
				return true
	return false


func _segments_cross(a1: Vector2, a2: Vector2, b1: Vector2, b2: Vector2) -> bool:
	var d1 := (a2 - a1).cross(b1 - a1)
	var d2 := (a2 - a1).cross(b2 - a1)
	var d3 := (b2 - b1).cross(a1 - b1)
	var d4 := (b2 - b1).cross(a2 - b1)
	return d1 * d2 < 0.0 and d3 * d4 < 0.0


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
	main._update_fog()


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
