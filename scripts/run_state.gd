class_name RunState
extends Node

## Holds job number, banked cash, owned upgrades, and run totals across heists.

var job_number: int = 1
var banked_cash: int = 0
var owned_upgrades: Array[String] = []
var total_haul: int = 0
var heists_cleared: int = 0
var upgrades_bought: int = 0
var smoke_charges: int = 0
var emp_charges: int = 0
var job_start_smoke: int = 0
var job_start_emp: int = 0
var run_seed: int = 0
var job_seed_override: int = -1
var bag_tier: int = HeistConfig.BAG_TIER_STANDARD


func start_new_run() -> void:
	job_number = 1
	banked_cash = 0
	owned_upgrades.clear()
	total_haul = 0
	heists_cleared = 0
	upgrades_bought = 0
	smoke_charges = 0
	emp_charges = 0
	job_start_smoke = 0
	job_start_emp = 0
	run_seed = randi()
	job_seed_override = -1
	bag_tier = HeistConfig.BAG_TIER_STANDARD


func set_run_seed(seed: int) -> void:
	run_seed = seed
	job_seed_override = -1


func vault_seed(building: int) -> int:
	return int(run_seed) * 1009 + building * 4243 + 91


func job_seed(job_number: int) -> int:
	if job_seed_override >= 0:
		return job_seed_override
	return int(run_seed) * 1009 + job_number * 9176 + 17


func floor_seed(building: int, floor_number: int) -> int:
	if floor_number <= 1:
		return job_seed(building)
	return job_seed(building) * 31 + floor_number * 17 + building * 13


func snapshot_job_charges() -> void:
	job_start_smoke = smoke_charges
	job_start_emp = emp_charges


func restore_job_charges() -> void:
	smoke_charges = job_start_smoke
	emp_charges = job_start_emp


func buy_smoke() -> bool:
	if smoke_charges >= HeistConfig.GADGET_MAX_CHARGES:
		return false
	if banked_cash < HeistConfig.SMOKE_PRICE:
		return false
	banked_cash -= HeistConfig.SMOKE_PRICE
	smoke_charges += 1
	return true


func buy_emp() -> bool:
	if emp_charges >= HeistConfig.GADGET_MAX_CHARGES:
		return false
	if banked_cash < HeistConfig.EMP_PRICE:
		return false
	banked_cash -= HeistConfig.EMP_PRICE
	emp_charges += 1
	return true


func spend_smoke() -> bool:
	if smoke_charges <= 0:
		return false
	smoke_charges -= 1
	return true


func spend_emp() -> bool:
	if emp_charges <= 0:
		return false
	emp_charges -= 1
	return true


func has_upgrade(upgrade_id: String) -> bool:
	return owned_upgrades.has(upgrade_id)


func unowned_upgrades() -> Array[String]:
	var left: Array[String] = []
	for upgrade_id in HeistConfig.UPGRADE_IDS:
		if upgrade_id == HeistConfig.UPGRADE_PRO_DUFFEL and not has_upgrade(HeistConfig.UPGRADE_BIGGER_DUFFEL):
			continue
		if not has_upgrade(upgrade_id):
			left.append(upgrade_id)
	return left


func bank_escape(carried_cash: int) -> void:
	banked_cash += carried_cash
	total_haul = banked_cash
	heists_cleared += 1


func buy_upgrade(upgrade_id: String) -> bool:
	if has_upgrade(upgrade_id):
		return false
	if not HeistConfig.UPGRADE_DEFS.has(upgrade_id):
		return false
	if upgrade_id == HeistConfig.UPGRADE_PRO_DUFFEL and not has_upgrade(HeistConfig.UPGRADE_BIGGER_DUFFEL):
		return false
	var price: int = int(HeistConfig.UPGRADE_DEFS[upgrade_id]["price"])
	if banked_cash < price:
		return false
	banked_cash -= price
	owned_upgrades.append(upgrade_id)
	upgrades_bought += 1
	_sync_bag_tier()
	return true


func spend_reroll() -> bool:
	if banked_cash < HeistConfig.REROLL_COST:
		return false
	banked_cash -= HeistConfig.REROLL_COST
	return true


func bag_capacity() -> int:
	_sync_bag_tier()
	if bag_tier >= HeistConfig.BAG_TIER_PRO:
		return HeistConfig.BAG_SLOTS_PRO
	if bag_tier >= HeistConfig.BAG_TIER_GYM:
		return HeistConfig.BAG_SLOTS_GYM
	return HeistConfig.BAG_CAPACITY


func bag_tier_name() -> String:
	_sync_bag_tier()
	if bag_tier >= HeistConfig.BAG_TIER_PRO:
		return "PRO DUFFEL"
	if bag_tier >= HeistConfig.BAG_TIER_GYM:
		return "GYM BAG"
	return "STANDARD BAG"


func _sync_bag_tier() -> void:
	if has_upgrade(HeistConfig.UPGRADE_PRO_DUFFEL):
		bag_tier = HeistConfig.BAG_TIER_PRO
	elif has_upgrade(HeistConfig.UPGRADE_BIGGER_DUFFEL):
		bag_tier = HeistConfig.BAG_TIER_GYM
	else:
		bag_tier = HeistConfig.BAG_TIER_STANDARD


func countdown_start() -> float:
	if has_upgrade(HeistConfig.UPGRADE_SIGNAL_JAMMER):
		return HeistConfig.JAMMER_COUNTDOWN
	return HeistConfig.COUNTDOWN_START


func hold_multiplier() -> float:
	if has_upgrade(HeistConfig.UPGRADE_LOCKPICK_RIG):
		return HeistConfig.LOCKPICK_HOLD_MULT
	return 1.0


func owned_upgrade_names() -> Array[String]:
	var names: Array[String] = []
	for upgrade_id in owned_upgrades:
		names.append(str(HeistConfig.UPGRADE_DEFS[upgrade_id]["name"]))
	return names
