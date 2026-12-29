extends SceneTree

## Headless checks for H24 fixed patrols and last-seen investigation.

var passed: int = 0
var failed: int = 0
var main: Node = null

const SEEDS := [1, 2, 5, 7, 8, 11, 42, 70, 99]
const PATROL_SECONDS := 90.0
const STEP := 1.0 / 60.0


func _initialize() -> void:
	await _run_all()
	print("")
	print("H24 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await load_main()
	for building in [1, 2, 3]:
		for floor_n in [1, 2, 3]:
			await test_fixed_patrols(building, floor_n)
	await test_suspicion()
	_free_main()


func test_fixed_patrols(building: int, floor_n: int) -> void:
	var reference: Array = []
	for seed in SEEDS:
		await _start_floor(building, floor_n, seed)
		var loops: Array = []
		for guard in main.guards:
			loops.append(_base_stops(guard))
		if reference.is_empty():
			reference = loops
		else:
			_check(_same_loops(reference, loops), "Building %d floor %d seed %d keeps the same base loops" % [building, floor_n, seed])

		var reached: Array = []
		var stuck_for: Array = []
		var last_pos: Array = []
		var watch_paused := false
		var watch_faced := false
		for guard in main.guards:
			var marks: Array = []
			for i in guard.base_indices.size():
				marks.append(false)
			if marks.size() > 0:
				marks[0] = true
			reached.append(marks)
			stuck_for.append(0.0)
			last_pos.append(guard.global_position)

		var overlap := false
		var stuck := false
		var steps := int(PATROL_SECONDS / STEP)
		for step in steps:
			for i in main.guards.size():
				var guard = main.guards[i]
				guard.tick_patrol(STEP)
				if guard.pause_left > 0.0:
					for b in guard.base_indices.size():
						if guard.waypoint_index == guard.base_indices[b]:
							reached[i][b] = true
					if guard.watch_index >= 0 and guard.waypoint_index == guard.watch_index:
						watch_paused = true
						var to_safe: Vector2 = guard.watch_safe_pos - guard.global_position
						if to_safe.length() > 0.0 and guard.facing.dot(to_safe.normalized()) > 0.9:
							watch_faced = true
				if main.guard_nav.body_overlaps_wall(guard.global_position):
					overlap = true
				var wants_move: bool = (not guard.frozen) and guard.pause_left <= 0.0 and not (guard.investigating and guard.investigate_left > 0.0)
				if wants_move and guard.global_position.distance_to(last_pos[i]) < 0.5:
					stuck_for[i] = float(stuck_for[i]) + STEP
					if float(stuck_for[i]) >= 3.0:
						stuck = true
				else:
					stuck_for[i] = 0.0
				last_pos[i] = guard.global_position
			if overlap or stuck:
				break

		_check(not overlap, "Building %d floor %d seed %d guards never overlap a wall" % [building, floor_n, seed])
		_check(not stuck, "Building %d floor %d seed %d no moving guard stays still for 3 s" % [building, floor_n, seed])
		for i in main.guards.size():
			var all_reached := true
			for mark in reached[i]:
				if not bool(mark):
					all_reached = false
			_check(all_reached, "Building %d floor %d seed %d guard %d reaches every base stop" % [building, floor_n, seed, i])
		_check(watch_paused, "Building %d floor %d seed %d watch guard pauses at its watch stop" % [building, floor_n, seed])
		_check(watch_faced, "Building %d floor %d seed %d watch guard faces the watched safe" % [building, floor_n, seed])


func test_suspicion() -> void:
	await load_main()
	main.mask_up()
	var guard = main.guards[0]
	guard.frozen = true
	guard.facing = Vector2.RIGHT
	main.player.global_position = guard.global_position + Vector2(40.0, 0.0)
	await physics_frame
	for i in 30:
		main.simulate(STEP)
	_check(guard.can_see(main.player), "the guard can see the player during the glimpse setup")
	main.player.global_position = Vector2(40.0, 40.0)
	main.simulate(STEP)
	_check(guard.suspicious, "a 0.5 s sighting that breaks becomes suspicion")
	_check(guard.show_question, "a suspicious guard shows a question mark")
	var last_seen: Vector2 = guard.last_seen
	guard.frozen = false
	var arrived := false
	for i in 600:
		main.simulate(STEP)
		if guard.global_position.distance_to(last_seen) <= 16.0:
			arrived = true
			break
	_check(arrived, "the suspicious guard reaches the last-seen spot")
	var looked := false
	for i in 200:
		main.simulate(STEP)
		if guard.investigate_left > 0.0:
			looked = true
		if looked and not guard.suspicious:
			break
	_check(looked, "the suspicious guard looks around at the last-seen spot")
	_check(not guard.suspicious, "the guard returns to patrol after looking")

	await load_main()
	main.mask_up()
	guard = main.guards[0]
	guard.frozen = true
	guard.facing = Vector2.RIGHT
	main.player.global_position = guard.global_position + Vector2(40.0, 0.0)
	for i in 12:
		main.simulate(STEP)
	main.player.global_position = Vector2(40.0, 40.0)
	main.simulate(STEP)
	_check(not guard.suspicious, "a glimpse under 0.4 s does not start suspicion")

	await load_main()
	guard = main.guards[0]
	guard.frozen = true
	guard.facing = Vector2.RIGHT
	main.player.global_position = guard.global_position + Vector2(40.0, 0.0)
	for i in 40:
		main.simulate(STEP)
	main.player.global_position = Vector2(40.0, 40.0)
	main.simulate(STEP)
	_check(not guard.suspicious, "casing in a public area does not start suspicion")

	await load_main()
	main.mask_up()
	guard = main.guards[0]
	guard.frozen = true
	guard.facing = Vector2.RIGHT
	main.player.global_position = guard.global_position + Vector2(36.0, 0.0)
	for i in 90:
		main.simulate(STEP)
		if main.alarm_started:
			break
	_check(main.alarm_started, "a full detection meter still starts the alarm")
	_check(not guard.suspicious, "the alarm clears suspicion")


func _base_stops(guard: Node) -> Array:
	var stops: Array = []
	for wp in guard.waypoints:
		if not bool(wp.get("watch", false)):
			stops.append(wp["pos"])
	return stops


func _same_loops(a: Array, b: Array) -> bool:
	if a.size() != b.size():
		return false
	for i in a.size():
		if a[i].size() != b[i].size():
			return false
		for j in a[i].size():
			if Vector2(a[i][j]).distance_to(b[i][j]) > 0.1:
				return false
	return true


func _start_floor(building: int, floor_n: int, seed: int) -> void:
	main.run_state.job_number = building
	main.start_job_with_seed(seed)
	await physics_frame
	main.show_floor_now(floor_n)
	await physics_frame
	for guard in main.guards:
		guard.frozen = false
		guard.set_nav(main.guard_nav)
		guard.player_ref = main.player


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
