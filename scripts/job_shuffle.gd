class_name JobShuffle
extends RefCounted

## Builds one job's shuffled safes, clues, cameras, and restricted rooms from a seed.


static func apply(base: Dictionary, job_number: int, seed: int, camera_count: int = -1) -> Dictionary:
	var layout: Dictionary = base.duplicate(true)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var slots: Array = layout["slots"]
	var order: Array = []
	for i in slots.size():
		order.append(i)
	_shuffle(order, rng)

	var main_i: int = order[0]
	var dust_i: int = order[1]
	var watch_i: int = order[2]
	var decoy_a: int = order[3]
	var decoy_b: int = order[4]

	layout["main_safe"] = slots[main_i]["pos"]
	layout["high_dust"] = slots[dust_i]["pos"]
	layout["high_watch"] = slots[watch_i]["pos"]
	layout["decoy_a"] = slots[decoy_a]["pos"]
	layout["decoy_b"] = slots[decoy_b]["pos"]
	layout["cable"] = slots[main_i]["cable"]
	layout["gold_dust"] = slots[dust_i]["dust"]
	layout["watch_waypoint"] = slots[watch_i]["watch"]
	layout["slot_kinds"] = _kinds_for(slots.size(), main_i, dust_i, watch_i, decoy_a, decoy_b)
	layout["restricted"] = _restricted_for(layout, slots[main_i])
	var need := camera_count
	if need < 0:
		need = int(HeistConfig.job_data(job_number)["cameras"])
	layout["cameras"] = _pick_cameras(layout, need, main_i, dust_i, watch_i, rng)
	layout["patrols"] = _patrols_with_watch(layout, slots[watch_i])
	layout["watch_guard_index"] = layout["patrols_watch_index"]
	layout["shuffle_seed"] = seed
	layout["main_slot"] = main_i
	layout["dust_slot"] = dust_i
	layout["watch_slot"] = watch_i
	return layout


static func _kinds_for(count: int, main_i: int, dust_i: int, watch_i: int, decoy_a: int, decoy_b: int) -> Array:
	var kinds: Array = []
	for i in count:
		if i == main_i:
			kinds.append(LootContainer.Kind.MAIN_WIRED)
		elif i == dust_i or i == watch_i:
			kinds.append(LootContainer.Kind.HIGH_TIER)
		else:
			kinds.append(LootContainer.Kind.DECOY)
	return kinds


static func _restricted_for(layout: Dictionary, main_slot: Dictionary) -> Array:
	var floor_number := int(layout.get("floor", 1))
	if floor_number >= 3:
		return [Rect2(HeistConfig.BUILDING_LEFT, HeistConfig.BUILDING_TOP, HeistConfig.BUILDING_RIGHT - HeistConfig.BUILDING_LEFT, HeistConfig.BUILDING_BOTTOM - HeistConfig.BUILDING_TOP)]
	if str(layout.get("id", "")).begins_with("vault_hq"):
		var wings: Array = layout.get("vault_wings", []).duplicate()
		if floor_number == 2:
			wings.append(main_slot["room"])
		return wings
	return [main_slot["room"]]


static func _pick_cameras(layout: Dictionary, need: int, main_i: int, dust_i: int, watch_i: int, rng: RandomNumberGenerator) -> Array:
	if need <= 0:
		return []
	var mounts: Array = layout["mounts"]
	var valuable := [main_i, dust_i, watch_i]
	var eligible: Array = []
	var main_watchers: Array = []
	for i in mounts.size():
		var watched: Array = mounts[i]["slots"]
		var sees_valuable := false
		var only_decoy := true
		for slot_i in watched:
			if valuable.has(int(slot_i)):
				sees_valuable = true
				only_decoy = false
			if int(slot_i) == main_i:
				main_watchers.append(i)
		if sees_valuable and not only_decoy:
			eligible.append(i)
	_shuffle(eligible, rng)
	var chosen: Array = []
	if not main_watchers.is_empty():
		var pick: int = main_watchers[rng.randi_range(0, main_watchers.size() - 1)]
		chosen.append(pick)
	for i in eligible:
		if chosen.size() >= need:
			break
		if not chosen.has(i):
			chosen.append(i)
	var cameras: Array = []
	for i in chosen:
		var mount: Dictionary = mounts[i]
		var watch_pos: Vector2 = layout["main_safe"]
		for slot_i in mount["slots"]:
			if valuable.has(int(slot_i)):
				watch_pos = layout["slots"][int(slot_i)]["pos"]
				break
		cameras.append({
			"pos": mount["pos"],
			"dir": mount["dir"],
			"watch": watch_pos,
			"mount": i,
		})
	return cameras


static func _patrols_with_watch(layout: Dictionary, watch_slot: Dictionary) -> Array:
	var patrols: Array = []
	for patrol in layout["base_patrols"]:
		var clean: Array = []
		for wp in patrol:
			if not bool(wp.get("watch", false)):
				clean.append(wp.duplicate(true))
		patrols.append(clean)
	var watch_pos: Vector2 = watch_slot["watch"]
	var best_i := 0
	var best_d := INF
	for i in patrols.size():
		for wp in patrols[i]:
			var d: float = watch_pos.distance_to(wp["pos"])
			if d < best_d:
				best_d = d
				best_i = i
	var insert_at := 1 if patrols[best_i].size() > 1 else 0
	patrols[best_i].insert(insert_at, {"pos": watch_pos, "pause": HeistConfig.GUARD_WATCH_PAUSE, "watch": true})
	layout["patrols_watch_index"] = best_i
	return patrols


static func _shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = items[i]
		items[i] = items[j]
		items[j] = tmp
