extends SceneTree

## Headless checks for H15: guards walk around walls and never stay stuck.

var passed: int = 0
var failed: int = 0
var main: Node = null

const SEEDS := [1, 2, 5, 7, 8, 11, 42, 70, 99]
const PATROL_SECONDS := 90.0
const STEP := 1.0 / 60.0


func _initialize() -> void:
	await _run_all()
	print("")
	print("H15 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await load_main()
	for building in [1, 2, 3]:
		for floor_n in [1, 2, 3]:
			for seed in SEEDS:
				await test_patrol(building, floor_n, seed)
		await test_investigate_vault(building)
	_free_main()


func test_patrol(building: int, floor_n: int, seed: int) -> void:
	await _start_floor(building, floor_n, seed)
	_check(main.guards.size() > 0, "Building %d floor %d seed %d has guards" % [building, floor_n, seed])
	_check(main.guard_nav != null, "Building %d floor %d seed %d builds a guard grid" % [building, floor_n, seed])

	var reached: Array = []
	var stuck_for: Array = []
	var last_pos: Array = []
	for guard in main.guards:
		var marks: Array = []
		for i in guard.waypoints.size():
			marks.append(false)
		if guard.waypoints.size() > 0:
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
			if guard.pause_left > 0.0 and guard.waypoint_index < reached[i].size():
				reached[i][guard.waypoint_index] = true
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
		var guard = main.guards[i]
		var all_reached := true
		var watch_reached := false
		var has_watch := false
		for w in guard.waypoints.size():
			if not bool(reached[i][w]):
				all_reached = false
			if bool(guard.waypoints[w].get("watch", false)):
				has_watch = true
				watch_reached = bool(reached[i][w])
		_check(all_reached, "Building %d floor %d seed %d guard %d reaches every patrol stop" % [building, floor_n, seed, i])
		if has_watch:
			_check(watch_reached, "Building %d floor %d seed %d guard %d reaches its watch stop" % [building, floor_n, seed, i])


func test_investigate_vault(building: int) -> void:
	await _start_floor(building, 3, 7)
	_check(main.grand_vault != null, "Building %d Floor 3 has the Grand Vault" % building)
	for guard in main.guards:
		guard.investigate(main.grand_vault.global_position)

	var last_pos: Array = []
	var stuck_for: Array = []
	for guard in main.guards:
		last_pos.append(guard.global_position)
		stuck_for.append(0.0)

	var overlap := false
	var stuck := false
	var closest: Array = []
	for guard in main.guards:
		closest.append(guard.global_position.distance_to(main.grand_vault.global_position))
	var steps := int(30.0 / STEP)
	for step in steps:
		var all_arrived := true
		for i in main.guards.size():
			var guard = main.guards[i]
			guard.tick_patrol(STEP)
			if main.guard_nav.body_overlaps_wall(guard.global_position):
				overlap = true
			var walking: bool = guard.investigating and guard.investigate_left <= 0.0
			if walking and guard.global_position.distance_to(last_pos[i]) < 0.5:
				stuck_for[i] = float(stuck_for[i]) + STEP
				if float(stuck_for[i]) >= 3.0:
					stuck = true
			else:
				stuck_for[i] = 0.0
			last_pos[i] = guard.global_position
			var dist: float = guard.global_position.distance_to(main.grand_vault.global_position)
			if dist < float(closest[i]):
				closest[i] = dist
			if float(closest[i]) > 48.0:
				all_arrived = false
		if all_arrived:
			break
		if overlap or stuck:
			break

	var close_enough := true
	for dist in closest:
		if float(dist) > 48.0:
			close_enough = false
	_check(not overlap, "Building %d Floor 3 investigating guards never overlap a wall" % building)
	_check(not stuck, "Building %d Floor 3 investigating guards do not stay stuck" % building)
	_check(close_enough, "Building %d Floor 3 guards get close to the vault" % building)


func _start_floor(building: int, floor_n: int, seed: int) -> void:
	main.run_state.job_number = building
	main.start_job_with_seed(seed)
	await physics_frame
	main.show_floor_now(floor_n)
	await physics_frame
	for guard in main.guards:
		guard.frozen = false
		guard.set_nav(main.guard_nav)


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
