extends SceneTree

## Headless checks for H29 loot containers per floor.

var passed: int = 0
var failed: int = 0
var main: Node = null

const COUNTS := {
	1: {"main": 1, "high": 2, "decoy": 1, "drawer": 1, "total": 5},
	2: {"main": 1, "high": 2, "decoy": 2, "drawer": 2, "total": 7},
	3: {"main": 1, "high": 2, "decoy": 2, "drawer": 5, "total": 10},
}


func _initialize() -> void:
	await _run_all()
	print("")
	print("H29 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await load_main()
	for building in [1, 2, 3]:
		for floor_n in [1, 2, 3]:
			await test_floor_counts(building, floor_n)
	await test_seed_and_return()
	_free_main()


func test_floor_counts(building: int, floor_n: int) -> void:
	main.run_state.job_number = building
	main.start_job_with_seed(70)
	await physics_frame
	main.show_floor_now(floor_n)
	await physics_frame
	var want: Dictionary = COUNTS[floor_n]
	_check(main.get_containers_by_kind(LootContainer.Kind.MAIN_WIRED).size() == int(want["main"]), "Building %d floor %d has the main safe" % [building, floor_n])
	_check(main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER).size() == int(want["high"]), "Building %d floor %d has both high-tier safes" % [building, floor_n])
	_check(main.get_containers_by_kind(LootContainer.Kind.DECOY).size() == int(want["decoy"]), "Building %d floor %d has %d decoys" % [building, floor_n, int(want["decoy"])])
	_check(main.get_containers_by_kind(LootContainer.Kind.DRAWER).size() == int(want["drawer"]), "Building %d floor %d has %d drawers" % [building, floor_n, int(want["drawer"])])
	_check(main.containers.size() == int(want["total"]), "Building %d floor %d has %d containers" % [building, floor_n, int(want["total"])])
	var extras := 0
	for drawer in main.get_containers_by_kind(LootContainer.Kind.DRAWER):
		if drawer.global_position.distance_to(Vector2(170.0, 520.0)) <= 1.0 or drawer.global_position.distance_to(Vector2(1130.0, 140.0)) <= 1.0:
			extras += 1
	if floor_n == 3:
		_check(extras == 2, "Building %d floor 3 has the two extra drawers" % building)
		_check(main.grand_vault != null, "Building %d floor 3 still has the Grand Vault" % building)
	else:
		_check(extras == 0, "Building %d floor %d has no extra drawers" % [building, floor_n])


func test_seed_and_return() -> void:
	main.run_state.job_number = 1
	main.start_job_with_seed(70)
	await physics_frame
	var first: Array = _positions()
	main.start_job_with_seed(70)
	await physics_frame
	_check(_same_positions(first, _positions()), "the same seed gives the same active containers")
	main.mask_up()
	main.show_floor_now(2)
	await physics_frame
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	main.finish_container(drawer)
	_check(drawer.opened, "a Floor 2 drawer can be opened")
	var opened_pos: Vector2 = drawer.global_position
	main.show_floor_now(3)
	await physics_frame
	main.show_floor_now(2)
	await physics_frame
	var still_open := false
	for item in main.get_containers_by_kind(LootContainer.Kind.DRAWER):
		if item.global_position.distance_to(opened_pos) <= 1.0 and item.opened:
			still_open = true
	_check(still_open, "an opened container stays open after leaving and returning")


func _positions() -> Array:
	var out: Array = []
	for container in main.containers:
		out.append(container.global_position)
	return out


func _same_positions(a: Array, b: Array) -> bool:
	if a.size() != b.size():
		return false
	for i in a.size():
		if Vector2(a[i]).distance_to(b[i]) > 0.1:
			return false
	return true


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
