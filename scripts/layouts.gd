class_name Layouts
extends RefCounted

## Hand-made floorplans for the three jobs. Job 1 stays the Prompt 1 Corner Bank.


static func for_job(job_number: int) -> Dictionary:
	return for_floor(job_number, 1)


static func for_floor(job_number: int, floor_number: int) -> Dictionary:
	var layout: Dictionary
	if floor_number <= 1:
		match job_number:
			2:
				layout = art_gallery()
			3:
				layout = vault_hq()
			_:
				layout = corner_bank()
	else:
		layout = FloorLayouts.for_floor(job_number, floor_number)
	layout["floor"] = floor_number
	layout["building"] = job_number
	if floor_number == 1 and not layout.has("stairs"):
		layout["stairs"] = FloorLayouts.floor1_stairs(job_number)
	if floor_number == 1:
		var keep := int(HeistConfig.FLOOR_GUARDS[job_number][0])
		layout["base_patrols"] = layout["base_patrols"].slice(0, keep)
		layout["patrols"] = layout["patrols"].slice(0, keep)
	layout["clue_spots"] = FloorLayouts.clue_spots(job_number, floor_number)
	if floor_number == 3:
		layout["vault_pos"] = FloorLayouts.vault_pos(job_number)
	return layout


static func corner_bank() -> Dictionary:
	return {
		"id": "corner_bank",
		"name": "Corner Bank",
		"spawn": HeistConfig.PLAYER_SPAWN,
		"walls": _corner_bank_walls(),
		"main_safe": HeistConfig.MAIN_SAFE_POS,
		"high_watch": HeistConfig.HIGH_TIER_WATCH_POS,
		"high_dust": HeistConfig.HIGH_TIER_DUST_POS,
		"decoy_a": HeistConfig.DECOY_POS_A,
		"decoy_b": HeistConfig.DECOY_POS_B,
		"drawer_a": HeistConfig.DRAWER_POS_A,
		"drawer_b": HeistConfig.DRAWER_POS_B,
		"drawer_c": HeistConfig.DRAWER_POS_C,
		"junction": HeistConfig.JUNCTION_BOX_POS,
		"cable": HeistConfig.CABLE_PATH,
		"gold_dust": HeistConfig.GOLD_DUST_POS,
		"watch_waypoint": HeistConfig.WATCH_WAYPOINT,
		"watch_guard_index": HeistConfig.WATCH_GUARD_INDEX,
		"restricted": [
			Rect2(56.0, 64.0, 368.0, 160.0),
			Rect2(456.0, 64.0, 368.0, 160.0),
		],
		"patrols": HeistConfig.GUARD_PATROLS,
		"cameras": [
			{
				"pos": Vector2(1208.0, 300.0),
				"dir": Vector2.LEFT,
				"watch": HeistConfig.HIGH_TIER_DUST_POS,
			},
		],
		"base_patrols": HeistConfig.GUARD_PATROLS,
		"slots": [
			{"pos": Vector2(180.0, 130.0), "room": Rect2(56.0, 64.0, 368.0, 160.0), "watch": Vector2(180.0, 176.0), "dust": Vector2(180.0, 168.0), "cable": [Vector2(120.0, 300.0), Vector2(240.0, 300.0), Vector2(240.0, 200.0), Vector2(180.0, 200.0), Vector2(180.0, 130.0)]},
			{"pos": Vector2(640.0, 120.0), "room": Rect2(456.0, 64.0, 368.0, 160.0), "watch": Vector2(640.0, 176.0), "dust": Vector2(640.0, 168.0), "cable": [Vector2(120.0, 300.0), Vector2(240.0, 300.0), Vector2(240.0, 268.0), Vector2(640.0, 268.0), Vector2(640.0, 120.0)]},
			{"pos": Vector2(1040.0, 300.0), "room": Rect2(856.0, 248.0, 368.0, 160.0), "watch": Vector2(1040.0, 348.0), "dust": Vector2(1040.0, 348.0), "cable": [Vector2(120.0, 300.0), Vector2(1040.0, 300.0)]},
			{"pos": Vector2(1040.0, 130.0), "room": Rect2(856.0, 64.0, 368.0, 160.0), "watch": Vector2(1040.0, 176.0), "dust": Vector2(1040.0, 168.0), "cable": [Vector2(120.0, 300.0), Vector2(1040.0, 300.0), Vector2(1040.0, 130.0)]},
			{"pos": Vector2(200.0, 500.0), "room": Rect2(56.0, 432.0, 568.0, 152.0), "watch": Vector2(200.0, 460.0), "dust": Vector2(200.0, 460.0), "cable": [Vector2(120.0, 300.0), Vector2(120.0, 500.0), Vector2(200.0, 500.0)]},
		],
		"mounts": [
			{"pos": Vector2(72.0, 130.0), "dir": Vector2.RIGHT, "slots": [0]},
			{"pos": Vector2(472.0, 120.0), "dir": Vector2.RIGHT, "slots": [1]},
			{"pos": Vector2(1208.0, 300.0), "dir": Vector2.LEFT, "slots": [2]},
			{"pos": Vector2(1208.0, 130.0), "dir": Vector2.LEFT, "slots": [3]},
			{"pos": Vector2(72.0, 500.0), "dir": Vector2.RIGHT, "slots": [4]},
		],
		"shortcut": {
			"kind": "latch",
			"pos": HeistConfig.LATCH_POS,
		},
	}


static func art_gallery() -> Dictionary:
	var main_safe := Vector2(170.0, 140.0)
	var high_watch := Vector2(1110.0, 140.0)
	var high_dust := Vector2(1110.0, 300.0)
	var watch_wp := Vector2(1110.0, 196.0)
	return {
		"id": "art_gallery",
		"name": "Art Gallery",
		"spawn": Vector2(640.0, 530.0),
		"walls": _art_gallery_walls(),
		"main_safe": main_safe,
		"high_watch": high_watch,
		"high_dust": high_dust,
		"decoy_a": Vector2(500.0, 240.0),
		"decoy_b": Vector2(780.0, 400.0),
		"drawer_a": Vector2(170.0, 300.0),
		"drawer_b": Vector2(170.0, 470.0),
		"drawer_c": Vector2(1110.0, 470.0),
		"junction": Vector2(360.0, 140.0),
		"cable": [
			Vector2(360.0, 140.0),
			Vector2(300.0, 140.0),
			Vector2(170.0, 140.0),
		],
		"gold_dust": Vector2(1110.0, 348.0),
		"watch_waypoint": watch_wp,
		"watch_guard_index": 1,
		"restricted": [
			Rect2(56.0, 64.0, 248.0, 148.0),
			Rect2(976.0, 64.0, 248.0, 148.0),
			Rect2(976.0, 236.0, 248.0, 136.0),
		],
		"patrols": [
			[
				{"pos": Vector2(420.0, 220.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(860.0, 220.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(860.0, 420.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(420.0, 420.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(1040.0, 180.0), "pause": 0.6, "watch": false},
				{"pos": watch_wp, "pause": 2.5, "watch": true},
				{"pos": Vector2(1180.0, 180.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(1040.0, 300.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(100.0, 300.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(240.0, 300.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(240.0, 470.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(100.0, 470.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(500.0, 500.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(780.0, 500.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(780.0, 300.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(500.0, 300.0), "pause": 0.6, "watch": false},
			],
		],
		"cameras": [
			{"pos": Vector2(72.0, 140.0), "dir": Vector2.RIGHT, "watch": main_safe},
			{"pos": Vector2(1208.0, 140.0), "dir": Vector2.LEFT, "watch": high_watch},
		],
		"base_patrols": [
			[
				{"pos": Vector2(420.0, 220.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(860.0, 220.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(860.0, 420.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(420.0, 420.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(1040.0, 180.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(1180.0, 180.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(1040.0, 300.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(100.0, 300.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(240.0, 300.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(240.0, 470.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(100.0, 470.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(500.0, 500.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(780.0, 500.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(780.0, 300.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(500.0, 300.0), "pause": 0.6, "watch": false},
			],
		],
		"slots": [
			{"pos": Vector2(170.0, 140.0), "room": Rect2(56.0, 64.0, 248.0, 148.0), "watch": Vector2(170.0, 186.0), "dust": Vector2(170.0, 178.0), "cable": [Vector2(360.0, 140.0), Vector2(300.0, 140.0), Vector2(170.0, 140.0)]},
			{"pos": Vector2(1110.0, 140.0), "room": Rect2(976.0, 64.0, 248.0, 148.0), "watch": Vector2(1110.0, 196.0), "dust": Vector2(1110.0, 178.0), "cable": [Vector2(360.0, 140.0), Vector2(960.0, 140.0), Vector2(1110.0, 140.0)]},
			{"pos": Vector2(1110.0, 300.0), "room": Rect2(976.0, 236.0, 248.0, 136.0), "watch": Vector2(1110.0, 348.0), "dust": Vector2(1110.0, 348.0), "cable": [Vector2(360.0, 140.0), Vector2(360.0, 300.0), Vector2(960.0, 300.0), Vector2(1110.0, 300.0)]},
			{"pos": Vector2(500.0, 240.0), "room": Rect2(336.0, 64.0, 608.0, 448.0), "watch": Vector2(500.0, 286.0), "dust": Vector2(500.0, 278.0), "cable": [Vector2(360.0, 140.0), Vector2(360.0, 240.0), Vector2(500.0, 240.0)]},
			{"pos": Vector2(780.0, 400.0), "room": Rect2(336.0, 64.0, 608.0, 448.0), "watch": Vector2(780.0, 446.0), "dust": Vector2(780.0, 438.0), "cable": [Vector2(360.0, 140.0), Vector2(360.0, 400.0), Vector2(780.0, 400.0)]},
		],
		"mounts": [
			{"pos": Vector2(72.0, 140.0), "dir": Vector2.RIGHT, "slots": [0]},
			{"pos": Vector2(1208.0, 140.0), "dir": Vector2.LEFT, "slots": [1]},
			{"pos": Vector2(1208.0, 300.0), "dir": Vector2.LEFT, "slots": [2]},
			{"pos": Vector2(336.0, 240.0), "dir": Vector2.RIGHT, "slots": [3]},
			{"pos": Vector2(944.0, 400.0), "dir": Vector2.LEFT, "slots": [4]},
		],
		"shortcut": {
			"kind": "breaker",
			"pos": HeistConfig.BREAKER_POS,
		},
	}


static func vault_hq() -> Dictionary:
	var main_safe := Vector2(180.0, 150.0)
	var high_watch := Vector2(1100.0, 150.0)
	var high_dust := Vector2(1100.0, 360.0)
	var watch_wp := Vector2(1100.0, 206.0)
	return {
		"id": "vault_hq",
		"name": "Vault HQ",
		"spawn": Vector2(640.0, 540.0),
		"walls": _vault_hq_walls(),
		"main_safe": main_safe,
		"high_watch": high_watch,
		"high_dust": high_dust,
		"decoy_a": Vector2(560.0, 240.0),
		"decoy_b": Vector2(720.0, 340.0),
		"drawer_a": Vector2(180.0, 400.0),
		"drawer_b": Vector2(640.0, 300.0),
		"drawer_c": Vector2(1100.0, 470.0),
		"junction": Vector2(300.0, 150.0),
		"cable": [
			Vector2(300.0, 150.0),
			Vector2(180.0, 150.0),
		],
		"gold_dust": Vector2(1100.0, 408.0),
		"watch_waypoint": watch_wp,
		"watch_guard_index": 1,
		"restricted": [
			Rect2(56.0, 64.0, 288.0, 448.0),
			Rect2(936.0, 64.0, 288.0, 448.0),
		],
		"patrols": [
			[
				{"pos": Vector2(120.0, 200.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(280.0, 200.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(280.0, 400.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(120.0, 400.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(1020.0, 180.0), "pause": 0.6, "watch": false},
				{"pos": watch_wp, "pause": 2.5, "watch": true},
				{"pos": Vector2(1180.0, 180.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(1100.0, 360.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(500.0, 220.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(780.0, 220.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(780.0, 380.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(500.0, 380.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(420.0, 500.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(860.0, 500.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(640.0, 460.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(1020.0, 470.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(1180.0, 470.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(1100.0, 300.0), "pause": 0.6, "watch": false},
			],
		],
		"cameras": [
			{"pos": Vector2(72.0, 150.0), "dir": Vector2.RIGHT, "watch": main_safe},
			{"pos": Vector2(1208.0, 150.0), "dir": Vector2.LEFT, "watch": high_watch},
			{"pos": Vector2(1208.0, 360.0), "dir": Vector2.LEFT, "watch": high_dust},
		],
		"vault_wings": [
			Rect2(56.0, 64.0, 288.0, 448.0),
			Rect2(936.0, 64.0, 288.0, 448.0),
		],
		"base_patrols": [
			[
				{"pos": Vector2(120.0, 200.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(280.0, 200.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(280.0, 400.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(120.0, 400.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(1020.0, 180.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(1180.0, 180.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(1100.0, 360.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(500.0, 220.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(780.0, 220.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(780.0, 380.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(500.0, 380.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(420.0, 500.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(860.0, 500.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(640.0, 460.0), "pause": 0.6, "watch": false},
			],
			[
				{"pos": Vector2(1020.0, 470.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(1180.0, 470.0), "pause": 0.6, "watch": false},
				{"pos": Vector2(1100.0, 300.0), "pause": 0.6, "watch": false},
			],
		],
		"slots": [
			{"pos": Vector2(180.0, 150.0), "room": Rect2(56.0, 64.0, 288.0, 200.0), "watch": Vector2(180.0, 196.0), "dust": Vector2(180.0, 188.0), "cable": [Vector2(300.0, 150.0), Vector2(180.0, 150.0)]},
			{"pos": Vector2(1100.0, 150.0), "room": Rect2(936.0, 64.0, 288.0, 200.0), "watch": Vector2(1100.0, 206.0), "dust": Vector2(1100.0, 188.0), "cable": [Vector2(300.0, 150.0), Vector2(300.0, 100.0), Vector2(920.0, 100.0), Vector2(1100.0, 100.0), Vector2(1100.0, 150.0)]},
			{"pos": Vector2(1100.0, 360.0), "room": Rect2(936.0, 296.0, 288.0, 216.0), "watch": Vector2(1100.0, 408.0), "dust": Vector2(1100.0, 408.0), "cable": [Vector2(300.0, 150.0), Vector2(300.0, 360.0), Vector2(920.0, 360.0), Vector2(1100.0, 360.0)]},
			{"pos": Vector2(560.0, 240.0), "room": Rect2(516.0, 156.0, 248.0, 268.0), "watch": Vector2(560.0, 286.0), "dust": Vector2(560.0, 278.0), "cable": [Vector2(300.0, 150.0), Vector2(360.0, 150.0), Vector2(360.0, 240.0), Vector2(560.0, 240.0)]},
			{"pos": Vector2(720.0, 340.0), "room": Rect2(516.0, 156.0, 248.0, 268.0), "watch": Vector2(720.0, 386.0), "dust": Vector2(720.0, 378.0), "cable": [Vector2(300.0, 150.0), Vector2(360.0, 150.0), Vector2(360.0, 340.0), Vector2(720.0, 340.0)]},
		],
		"mounts": [
			{"pos": Vector2(72.0, 150.0), "dir": Vector2.RIGHT, "slots": [0]},
			{"pos": Vector2(1208.0, 150.0), "dir": Vector2.LEFT, "slots": [1]},
			{"pos": Vector2(1208.0, 360.0), "dir": Vector2.LEFT, "slots": [2]},
			{"pos": Vector2(516.0, 240.0), "dir": Vector2.RIGHT, "slots": [3]},
			{"pos": Vector2(764.0, 340.0), "dir": Vector2.LEFT, "slots": [4]},
		],
		"shortcut": {
			"kind": "vents",
			"vent_a": HeistConfig.VENT_A_POS,
			"vent_b": HeistConfig.VENT_B_POS,
		},
	}


static func _corner_bank_walls() -> Array[Rect2]:
	var t := HeistConfig.WALL_THICKNESS
	var left := HeistConfig.BUILDING_LEFT
	var top := HeistConfig.BUILDING_TOP
	var right := HeistConfig.BUILDING_RIGHT
	var bottom := HeistConfig.BUILDING_BOTTOM
	var door := HeistConfig.DOOR_WIDTH
	var rects: Array[Rect2] = []
	_add_outer(rects)
	_cut_latch_gap(rects)
	_add_horizontal_with_doors(rects, 232.0, [240.0, 640.0, 1040.0], door, t, left, right)
	_add_horizontal_with_doors(rects, 416.0, [240.0, 540.0, 740.0, 1040.0], door, t, left, right)
	_add_vertical_with_doors(rects, 440.0, [140.0, 324.0], door, t, top, 416.0)
	_add_vertical_with_doors(rects, 840.0, [140.0, 324.0], door, t, top, 416.0)
	rects.append(Rect2(640.0 - t * 0.5, 416.0, t, 104.0))
	return rects


static func _art_gallery_walls() -> Array[Rect2]:
	var t := HeistConfig.WALL_THICKNESS
	var left := HeistConfig.BUILDING_LEFT
	var right := HeistConfig.BUILDING_RIGHT
	var door := HeistConfig.DOOR_WIDTH
	var rects: Array[Rect2] = []
	_add_outer(rects)
	# Side alcove columns with doors into the open hall.
	_add_vertical_with_doors(rects, 320.0, [140.0, 300.0, 460.0], door, t, 48.0, 520.0)
	_add_vertical_with_doors(rects, 960.0, [140.0, 300.0, 460.0], door, t, 48.0, 520.0)
	# Alcove dividers.
	rects.append(Rect2(left, 220.0, 320.0 - left, t))
	rects.append(Rect2(left, 380.0, 320.0 - left, t))
	rects.append(Rect2(960.0, 220.0, right - 960.0, t))
	rects.append(Rect2(960.0, 380.0, right - 960.0, t))
	return rects


static func _vault_hq_walls() -> Array[Rect2]:
	var t := HeistConfig.WALL_THICKNESS
	var door := HeistConfig.DOOR_WIDTH
	var rects: Array[Rect2] = []
	_add_outer(rects)
	# Left and right vault wings.
	_add_vertical_with_doors(rects, 360.0, [160.0, 400.0], door, t, 48.0, 520.0)
	_add_vertical_with_doors(rects, 920.0, [160.0, 400.0], door, t, 48.0, 520.0)
	_add_horizontal_with_doors(rects, 280.0, [200.0], door, t, 40.0, 360.0)
	_add_horizontal_with_doors(rects, 280.0, [1100.0], door, t, 920.0, 1240.0)
	# Central control room.
	_add_horizontal_with_doors(rects, 140.0, [640.0], door, t, 360.0, 920.0)
	_add_horizontal_with_doors(rects, 440.0, [640.0], door, t, 360.0, 920.0)
	_add_vertical_with_doors(rects, 500.0, [300.0], door, t, 140.0, 440.0)
	_add_vertical_with_doors(rects, 780.0, [300.0], door, t, 140.0, 440.0)
	return rects


static func _cut_latch_gap(rects: Array[Rect2]) -> void:
	var t := HeistConfig.WALL_THICKNESS
	var y := HeistConfig.BUILDING_BOTTOM - t
	var south := Rect2(HeistConfig.BUILDING_LEFT, y, HeistConfig.VAN_CENTER.x - HeistConfig.VAN_ZONE_SIZE.x * 0.5 - HeistConfig.BUILDING_LEFT, t)
	var index := rects.find(south)
	if index >= 0:
		rects.remove_at(index)
	var gap_left := HeistConfig.LATCH_POS.x - HeistConfig.LATCH_SIZE.x * 0.5
	var gap_right := HeistConfig.LATCH_POS.x + HeistConfig.LATCH_SIZE.x * 0.5
	rects.append(Rect2(HeistConfig.BUILDING_LEFT, y, gap_left - HeistConfig.BUILDING_LEFT, t))
	rects.append(Rect2(gap_right, y, south.end.x - gap_right, t))


static func _add_outer(rects: Array[Rect2]) -> void:
	var t := HeistConfig.WALL_THICKNESS
	var left := HeistConfig.BUILDING_LEFT
	var top := HeistConfig.BUILDING_TOP
	var right := HeistConfig.BUILDING_RIGHT
	var bottom := HeistConfig.BUILDING_BOTTOM
	rects.append(Rect2(left, top, right - left, t))
	rects.append(Rect2(left, top, t, bottom - top))
	rects.append(Rect2(right - t, top, t, bottom - top))
	var entrance_left := HeistConfig.VAN_CENTER.x - HeistConfig.VAN_ZONE_SIZE.x * 0.5
	var entrance_right := HeistConfig.VAN_CENTER.x + HeistConfig.VAN_ZONE_SIZE.x * 0.5
	rects.append(Rect2(left, bottom - t, entrance_left - left, t))
	rects.append(Rect2(entrance_right, bottom - t, right - entrance_right, t))
	rects.append(Rect2(-t, -t, HeistConfig.VIEW_WIDTH + t * 2.0, t))
	rects.append(Rect2(-t, HeistConfig.VIEW_HEIGHT, HeistConfig.VIEW_WIDTH + t * 2.0, t))
	rects.append(Rect2(-t, 0.0, t, HeistConfig.VIEW_HEIGHT))
	rects.append(Rect2(HeistConfig.VIEW_WIDTH, 0.0, t, HeistConfig.VIEW_HEIGHT))


static func _add_horizontal_with_doors(
	rects: Array[Rect2],
	y: float,
	door_centers: Array,
	door_width: float,
	thickness: float,
	x0: float,
	x1: float
) -> void:
	var cursor := x0
	var sorted_doors: Array = door_centers.duplicate()
	sorted_doors.sort()
	for center in sorted_doors:
		var door_left: float = float(center) - door_width * 0.5
		var door_right: float = float(center) + door_width * 0.5
		if door_left > cursor:
			rects.append(Rect2(cursor, y, door_left - cursor, thickness))
		cursor = door_right
	if cursor < x1:
		rects.append(Rect2(cursor, y, x1 - cursor, thickness))


static func _add_vertical_with_doors(
	rects: Array[Rect2],
	x: float,
	door_centers: Array,
	door_width: float,
	thickness: float,
	y0: float,
	y1: float
) -> void:
	var cursor := y0
	var sorted_doors: Array = door_centers.duplicate()
	sorted_doors.sort()
	var wall_x := x - thickness * 0.5
	for center in sorted_doors:
		var door_top: float = float(center) - door_width * 0.5
		var door_bottom: float = float(center) + door_width * 0.5
		if door_top > cursor:
			rects.append(Rect2(wall_x, cursor, thickness, door_top - cursor))
		cursor = door_bottom
	if cursor < y1:
		rects.append(Rect2(wall_x, cursor, thickness, y1 - cursor))
