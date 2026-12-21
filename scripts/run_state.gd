class_name RunState
extends Node

## Holds job number, banked cash, owned upgrades, and run totals across heists.

var job_number: int = 1
var banked_cash: int = 0
var owned_upgrades: Array[String] = []
var total_haul: int = 0
var heists_cleared: int = 0
var upgrades_bought: int = 0


func start_new_run() -> void:
	job_number = 1
	banked_cash = 0
	owned_upgrades.clear()
	total_haul = 0
	heists_cleared = 0
	upgrades_bought = 0


func has_upgrade(upgrade_id: String) -> bool:
	return owned_upgrades.has(upgrade_id)


func unowned_upgrades() -> Array[String]:
	var left: Array[String] = []
	for upgrade_id in HeistConfig.UPGRADE_IDS:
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
	var price: int = int(HeistConfig.UPGRADE_DEFS[upgrade_id]["price"])
	if banked_cash < price:
		return false
	banked_cash -= price
	owned_upgrades.append(upgrade_id)
	upgrades_bought += 1
	return true


func spend_reroll() -> bool:
	if banked_cash < HeistConfig.REROLL_COST:
		return false
	banked_cash -= HeistConfig.REROLL_COST
	return true


func bag_capacity() -> int:
	if has_upgrade(HeistConfig.UPGRADE_BIGGER_DUFFEL):
		return HeistConfig.BAG_CAPACITY + HeistConfig.BAG_CAPACITY_BONUS
	return HeistConfig.BAG_CAPACITY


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
