extends SceneTree

## Headless checks for H16: loot pays more on higher floors.

var passed: int = 0
var failed: int = 0
var main: Node = null

const EXPECTED := {
	1: {
		1: {"drawer": 200, "decoy": 150, "high": 1200, "main": 2500},
		2: {"drawer": 300, "decoy": 230, "high": 1800, "main": 3750},
		3: {"drawer": 400, "decoy": 300, "high": 2400, "main": 5000},
	},
	2: {
		1: {"drawer": 250, "decoy": 190, "high": 1500, "main": 3130},
		2: {"drawer": 380, "decoy": 280, "high": 2250, "main": 4690},
		3: {"drawer": 500, "decoy": 380, "high": 3000, "main": 6250},
	},
	3: {
		1: {"drawer": 300, "decoy": 230, "high": 1800, "main": 3750},
		2: {"drawer": 450, "decoy": 340, "high": 2700, "main": 5630},
		3: {"drawer": 600, "decoy": 450, "high": 3600, "main": 7500},
	},
}


func _initialize() -> void:
	await _run_all()
	print("")
	print("H16 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	await load_main()
	_check(HeistConfig.floor_loot_mult(1) == 1.0, "Floor 1 loot multiplier is 1.0")
	_check(HeistConfig.floor_loot_mult(2) == 1.5, "Floor 2 loot multiplier is 1.5")
	_check(HeistConfig.floor_loot_mult(3) == 2.0, "Floor 3 loot multiplier is 2.0")
	_check(HeistConfig.VAULT_PAYOUTS == [0, 7500, 12000, 18000], "Grand Vault payouts are 7500 / 12000 / 18000")
	for building in [1, 2, 3]:
		await test_building(building)
	_free_main()


func test_building(building: int) -> void:
	main.run_state.job_number = building
	main.start_job_with_seed(70)
	await physics_frame
	for floor_n in [1, 2, 3]:
		main.show_floor_now(floor_n)
		_check_floor_values(building, floor_n)
		var wired = main.get_container_by_kind(LootContainer.Kind.MAIN_WIRED)
		var clue := "CLUE: Yellow cable leads to the Main Wired Safe ($%s)!" % main._format_cash(wired.cash_value)
		_check(main._cable_toast() == clue, "Building %d floor %d cable clue shows the Main Wired Safe value" % [building, floor_n])

	main.show_floor_now(2)
	main.mask_up()
	var drawer = main.get_containers_by_kind(LootContainer.Kind.DRAWER)[0]
	var before: int = main.player.bag_cash
	var drawer_value: int = drawer.cash_value
	main.finish_container(drawer)
	_check(main.player.bag_cash == before + drawer_value, "Building %d cracking a Floor 2 drawer adds its cash_value" % building)

	main.show_floor_now(3)
	main.mask_up()
	var high = main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER)[0]
	var floor3_value: int = high.cash_value
	main.player.add_loot(0, HeistConfig.BAG_CAPACITY - main.player.bag_slots)
	main.finish_container(high)
	_check(main.player.is_overloaded(), "Building %d Floor 3 high-tier becomes greed when the bag is full" % building)
	main.show_floor_now(1)
	_check(main.drop_greed(), "Building %d the Floor 3 greed item can be dropped on Floor 1" % building)
	_check(main.dropped_items.size() == 1 and int(main.dropped_items[0].item["cash"]) == floor3_value, "Building %d dropped greed keeps its Floor 3 value" % building)

	main.show_floor_now(3)
	_check_floor_values(building, 3)
	main.show_floor_now(1)
	_check_floor_values(building, 1)

	main.show_floor_now(3)
	main.mask_up()
	main.player.bag_cash = 0
	main.player.bag_slots = 0
	main.player.overloaded_item = null
	var vault_before: int = main.player.bag_cash
	_check(main.submit_vault_code(main.vault_code), "Building %d the correct vault code opens the vault" % building)
	_check(main.player.bag_cash == vault_before + int(HeistConfig.VAULT_PAYOUTS[building]), "Building %d the Grand Vault pays the new reward" % building)


func _check_floor_values(building: int, floor_n: int) -> void:
	var expected: Dictionary = EXPECTED[building][floor_n]
	for drawer in main.get_containers_by_kind(LootContainer.Kind.DRAWER):
		_check(drawer.cash_value == int(expected["drawer"]), "Building %d floor %d drawer pays $%d" % [building, floor_n, int(expected["drawer"])])
	for decoy in main.get_containers_by_kind(LootContainer.Kind.DECOY):
		_check(decoy.cash_value == int(expected["decoy"]), "Building %d floor %d decoy pays $%d" % [building, floor_n, int(expected["decoy"])])
	for high in main.get_containers_by_kind(LootContainer.Kind.HIGH_TIER):
		_check(high.cash_value == int(expected["high"]), "Building %d floor %d high-tier pays $%d" % [building, floor_n, int(expected["high"])])
	var wired = main.get_container_by_kind(LootContainer.Kind.MAIN_WIRED)
	_check(wired.cash_value == int(expected["main"]), "Building %d floor %d Main Wired Safe pays $%d" % [building, floor_n, int(expected["main"])])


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
