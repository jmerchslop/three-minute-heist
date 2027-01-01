extends SceneTree

## Headless checks for H27 higher van shop prices.

var passed: int = 0
var failed: int = 0
var main: Node = null


func _initialize() -> void:
	await _run_all()
	print("")
	print("H27 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	test_price_table()
	await test_shop_shows_and_charges_new_prices()
	_free_main()


func test_price_table() -> void:
	_check(int(HeistConfig.UPGRADE_DEFS[HeistConfig.UPGRADE_BLUEPRINT_LENS]["price"]) == 6000, "Blueprint Lens costs $6,000")
	_check(int(HeistConfig.UPGRADE_DEFS[HeistConfig.UPGRADE_LOCKPICK_RIG]["price"]) == 7000, "Lockpick Rig costs $7,000")
	_check(int(HeistConfig.UPGRADE_DEFS[HeistConfig.UPGRADE_ADRENALINE]["price"]) == 7000, "Adrenaline Rush costs $7,000")
	_check(int(HeistConfig.UPGRADE_DEFS[HeistConfig.UPGRADE_BIGGER_DUFFEL]["price"]) == 8000, "Gym Bag costs $8,000")
	_check(int(HeistConfig.UPGRADE_DEFS[HeistConfig.UPGRADE_SOFT_SOLES]["price"]) == 8000, "Soft Soles costs $8,000")
	_check(int(HeistConfig.UPGRADE_DEFS[HeistConfig.UPGRADE_SIGNAL_JAMMER]["price"]) == 10000, "Signal Jammer costs $10,000")
	_check(int(HeistConfig.UPGRADE_DEFS[HeistConfig.UPGRADE_PRO_DUFFEL]["price"]) == 12000, "Pro Duffel costs $12,000")
	_check(HeistConfig.SMOKE_PRICE == 3000, "Smoke Bomb costs $3,000")
	_check(HeistConfig.EMP_PRICE == 3500, "EMP Pulse costs $3,500")
	_check(HeistConfig.REROLL_COST == 500, "reroll costs $500")
	_check(HeistConfig.GYM_BAG_PRICE == 8000, "unused Gym Bag price matches the shop")
	_check(HeistConfig.PRO_DUFFEL_PRICE == 12000, "unused Pro Duffel price matches the shop")
	var upgrade_total := 0
	for upgrade_id in HeistConfig.UPGRADE_DEFS.keys():
		upgrade_total += int(HeistConfig.UPGRADE_DEFS[upgrade_id]["price"])
	_check(upgrade_total == 58000, "the 7 upgrades cost $58,000")
	_check(3 * HeistConfig.SMOKE_PRICE + 3 * HeistConfig.EMP_PRICE == 19500, "3 Smoke plus 3 EMP cost $19,500")


func test_shop_shows_and_charges_new_prices() -> void:
	await load_main()
	main.mask_up()
	main.player.add_loot(800, 1)
	main.player.global_position = HeistConfig.VAN_CENTER
	main.try_escape()
	main.simulate(HeistConfig.ESCAPE_BANNER_TIME + 0.05)
	_check(main.get_phase_name() == "SHOP", "the shop opens after escape")
	main.run_state.banked_cash = 20000
	main.van_shop.refresh()
	_check(main.van_shop.smoke_button.text == "BUY SMOKE - $3000", "the smoke button shows $3,000")
	_check(main.van_shop.emp_button.text == "BUY EMP - $3500", "the EMP button shows $3,500")
	_check(main.van_shop.reroll_button.text == "REROLL - $500", "the reroll button shows $500")
	var saw_price := false
	for i in main.van_shop.offers.size():
		var upgrade_id: String = main.van_shop.offers[i]
		var price := int(HeistConfig.UPGRADE_DEFS[upgrade_id]["price"])
		if str(main.van_shop.cards[i]["price"].text) == "$%d" % price:
			saw_price = true
		_check(price >= 6000 and price <= 12000, "offered upgrade prices stay between $6,000 and $12,000")
	_check(saw_price, "upgrade cards show the new prices")
	var before: int = main.run_state.banked_cash
	var bought_price := int(HeistConfig.UPGRADE_DEFS[main.van_shop.offers[0]]["price"])
	_check(main.van_shop.buy_offer(0), "a $20,000 bank can buy one upgrade")
	_check(main.run_state.banked_cash == before - bought_price, "buying deducts the new upgrade price")
	main.run_state.banked_cash = 1000
	main.van_shop.refresh()
	_check(main.van_shop.smoke_button.disabled, "Smoke stays greyed out when cash is short")
	_check(not main.van_shop.buy_smoke(), "an unaffordable Smoke purchase fails")
	_check(main.run_state.banked_cash == 1000, "a failed purchase does not change cash")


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
