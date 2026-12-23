class_name FloorLayouts
extends RefCounted

## Hand-made Floor 2 and Floor 3 plans, plus Floor 1 stair spots.


static func floor1_stairs(job_number: int) -> Array:
	match job_number:
		2:
			return [_stair("up", Vector2(860.0, 530.0), 2, Vector2(160.0, 450.0))]
		3:
			return [_stair("up", Vector2(640.0, 500.0), 2, Vector2(180.0, 450.0))]
		_:
			return [_stair("up", Vector2(1120.0, 500.0), 2, Vector2(170.0, 450.0))]


static func vault_pos(job_number: int) -> Vector2:
	match job_number:
		2:
			return Vector2(1160.0, 520.0)
		3:
			return Vector2(1100.0, 500.0)
		_:
			return Vector2(1100.0, 500.0)


static func clue_spots(job_number: int, floor_number: int) -> Array:
	if floor_number >= 3:
		return []
	if job_number == 2:
		if floor_number == 1:
			return [Vector2(400.0, 180.0), Vector2(640.0, 300.0), Vector2(880.0, 180.0), Vector2(640.0, 460.0)]
		return [Vector2(400.0, 180.0), Vector2(700.0, 180.0), Vector2(500.0, 360.0), Vector2(800.0, 360.0)]
	if job_number == 3:
		if floor_number == 1:
			return [Vector2(480.0, 200.0), Vector2(800.0, 200.0), Vector2(480.0, 420.0), Vector2(800.0, 420.0)]
		return [Vector2(480.0, 180.0), Vector2(800.0, 180.0), Vector2(760.0, 400.0), Vector2(640.0, 500.0)]
	if floor_number == 1:
		return [Vector2(320.0, 180.0), Vector2(760.0, 180.0), Vector2(320.0, 470.0), Vector2(860.0, 360.0)]
	return [Vector2(300.0, 160.0), Vector2(700.0, 160.0), Vector2(560.0, 360.0), Vector2(980.0, 500.0)]


static func for_floor(job_number: int, floor_number: int) -> Dictionary:
	match job_number:
		2:
			return gallery_floor(floor_number)
		3:
			return vault_floor(floor_number)
		_:
			return bank_floor(floor_number)


static func bank_floor(floor_number: int) -> Dictionary:
	if floor_number == 2:
		return _floor(
			"corner_bank_f2",
			"Corner Bank",
			_bank_f2_walls(),
			Vector2(170.0, 500.0),
			[
				_stair("down", Vector2(170.0, 500.0), 1, Vector2(1120.0, 450.0)),
				_stair("up", Vector2(1100.0, 150.0), 3, Vector2(200.0, 220.0)),
			],
			Vector2(200.0, 300.0),
			[Vector2(200.0, 160.0), Vector2(560.0, 150.0), Vector2(900.0, 160.0), Vector2(560.0, 470.0), Vector2(1040.0, 470.0)],
			[Vector2(200.0, 360.0), Vector2(700.0, 300.0), Vector2(1040.0, 300.0)],
			[
				_patrol([Vector2(240.0, 220.0), Vector2(400.0, 220.0), Vector2(400.0, 360.0), Vector2(240.0, 360.0)]),
			],
			[
				_mount(Vector2(72.0, 160.0), Vector2.RIGHT, [0]),
				_mount(Vector2(520.0, 150.0), Vector2.RIGHT, [1]),
				_mount(Vector2(860.0, 160.0), Vector2.RIGHT, [2]),
				_mount(Vector2(520.0, 470.0), Vector2.UP, [3]),
				_mount(Vector2(1208.0, 470.0), Vector2.LEFT, [4]),
			]
		)
	return _floor(
		"corner_bank_f3",
		"Corner Bank",
		_bank_f3_walls(),
		Vector2(200.0, 160.0),
		[_stair("down", Vector2(200.0, 160.0), 2, Vector2(1100.0, 210.0))],
		Vector2(640.0, 120.0),
		[Vector2(180.0, 320.0), Vector2(420.0, 320.0), Vector2(860.0, 180.0), Vector2(1100.0, 320.0), Vector2(640.0, 500.0)],
		[Vector2(300.0, 480.0), Vector2(640.0, 300.0), Vector2(980.0, 480.0)],
		[_patrol([Vector2(300.0, 240.0), Vector2(500.0, 240.0), Vector2(500.0, 400.0), Vector2(300.0, 400.0)])],
		[
			_mount(Vector2(72.0, 320.0), Vector2.RIGHT, [0]),
			_mount(Vector2(400.0, 320.0), Vector2.RIGHT, [1]),
			_mount(Vector2(820.0, 180.0), Vector2.RIGHT, [2]),
			_mount(Vector2(1208.0, 320.0), Vector2.LEFT, [3]),
			_mount(Vector2(640.0, 560.0), Vector2.UP, [4]),
		]
	)


static func gallery_floor(floor_number: int) -> Dictionary:
	if floor_number == 2:
		return _floor(
			"art_gallery_f2",
			"Art Gallery",
			_gallery_f2_walls(),
			Vector2(160.0, 500.0),
			[
				_stair("down", Vector2(160.0, 500.0), 1, Vector2(1120.0, 450.0)),
				_stair("up", Vector2(1120.0, 160.0), 3, Vector2(180.0, 240.0)),
			],
			Vector2(640.0, 140.0),
			[Vector2(180.0, 180.0), Vector2(640.0, 180.0), Vector2(1040.0, 300.0), Vector2(400.0, 420.0), Vector2(860.0, 460.0)],
			[Vector2(300.0, 280.0), Vector2(640.0, 340.0), Vector2(980.0, 280.0)],
			[_patrol([Vector2(360.0, 240.0), Vector2(900.0, 240.0), Vector2(900.0, 400.0), Vector2(360.0, 400.0)])],
			[
				_mount(Vector2(72.0, 180.0), Vector2.RIGHT, [0]),
				_mount(Vector2(600.0, 180.0), Vector2.RIGHT, [1]),
				_mount(Vector2(1208.0, 300.0), Vector2.LEFT, [2]),
				_mount(Vector2(400.0, 500.0), Vector2.UP, [3]),
				_mount(Vector2(860.0, 520.0), Vector2.UP, [4]),
			]
		)
	return _floor(
		"art_gallery_f3",
		"Art Gallery",
		_gallery_f3_walls(),
		Vector2(180.0, 180.0),
		[_stair("down", Vector2(180.0, 180.0), 2, Vector2(1120.0, 220.0))],
		Vector2(200.0, 360.0),
		[Vector2(200.0, 360.0), Vector2(520.0, 160.0), Vector2(900.0, 160.0), Vector2(1100.0, 360.0), Vector2(640.0, 500.0)],
		[Vector2(360.0, 480.0), Vector2(700.0, 300.0), Vector2(1040.0, 500.0)],
		[
			_patrol([Vector2(280.0, 280.0), Vector2(480.0, 280.0), Vector2(480.0, 420.0)]),
			_patrol([Vector2(800.0, 280.0), Vector2(1040.0, 280.0), Vector2(1040.0, 430.0)]),
		],
		[
			_mount(Vector2(72.0, 360.0), Vector2.RIGHT, [0]),
			_mount(Vector2(520.0, 100.0), Vector2.DOWN, [1]),
			_mount(Vector2(900.0, 100.0), Vector2.DOWN, [2]),
			_mount(Vector2(1208.0, 360.0), Vector2.LEFT, [3]),
			_mount(Vector2(640.0, 560.0), Vector2.UP, [4]),
		]
	)


static func vault_floor(floor_number: int) -> Dictionary:
	if floor_number == 2:
		return _floor(
			"vault_hq_f2",
			"Vault HQ",
			_vault_f2_walls(),
			Vector2(180.0, 500.0),
			[
				_stair("down", Vector2(180.0, 500.0), 1, Vector2(640.0, 450.0)),
				_stair("up", Vector2(1100.0, 150.0), 3, Vector2(180.0, 220.0)),
			],
			Vector2(300.0, 150.0),
			[Vector2(180.0, 160.0), Vector2(640.0, 150.0), Vector2(1100.0, 320.0), Vector2(400.0, 400.0), Vector2(860.0, 460.0)],
			[Vector2(180.0, 320.0), Vector2(640.0, 320.0), Vector2(1100.0, 480.0)],
			[
				_patrol([Vector2(220.0, 240.0), Vector2(340.0, 240.0), Vector2(340.0, 380.0)]),
				_patrol([Vector2(760.0, 240.0), Vector2(980.0, 240.0), Vector2(980.0, 400.0)]),
			],
			[
				_mount(Vector2(72.0, 160.0), Vector2.RIGHT, [0]),
				_mount(Vector2(600.0, 150.0), Vector2.RIGHT, [1]),
				_mount(Vector2(1208.0, 320.0), Vector2.LEFT, [2]),
				_mount(Vector2(400.0, 480.0), Vector2.UP, [3]),
				_mount(Vector2(860.0, 520.0), Vector2.UP, [4]),
			],
			[Rect2(56.0, 64.0, 248.0, 200.0), Rect2(976.0, 64.0, 248.0, 220.0)]
		)
	return _floor(
		"vault_hq_f3",
		"Vault HQ",
		_vault_f3_walls(),
		Vector2(180.0, 160.0),
		[_stair("down", Vector2(180.0, 160.0), 2, Vector2(1100.0, 210.0))],
		Vector2(640.0, 300.0),
		[Vector2(180.0, 340.0), Vector2(420.0, 180.0), Vector2(860.0, 180.0), Vector2(1100.0, 360.0), Vector2(640.0, 500.0)],
		[Vector2(300.0, 480.0), Vector2(640.0, 400.0), Vector2(980.0, 480.0)],
		[
			_patrol([Vector2(260.0, 260.0), Vector2(420.0, 260.0), Vector2(420.0, 400.0)]),
			_patrol([Vector2(860.0, 260.0), Vector2(1040.0, 260.0), Vector2(1040.0, 420.0)]),
		],
		[
			_mount(Vector2(72.0, 340.0), Vector2.RIGHT, [0]),
			_mount(Vector2(420.0, 120.0), Vector2.DOWN, [1]),
			_mount(Vector2(860.0, 120.0), Vector2.DOWN, [2]),
			_mount(Vector2(1208.0, 360.0), Vector2.LEFT, [3]),
			_mount(Vector2(640.0, 560.0), Vector2.UP, [4]),
		],
		[Rect2(56.0, 64.0, 1168.0, 536.0)]
	)


static func _floor(
	id: String,
	name: String,
	walls: Array,
	spawn: Vector2,
	stairs: Array,
	junction: Vector2,
	slot_positions: Array,
	drawers: Array,
	patrols: Array,
	mounts: Array,
	vault_wings: Array = []
) -> Dictionary:
	var slots: Array = []
	for pos in slot_positions:
		var p: Vector2 = pos
		slots.append({
			"pos": p,
			"room": Rect2(p.x - 70.0, p.y - 50.0, 140.0, 110.0),
			"watch": p + Vector2(0.0, 46.0),
			"dust": p + Vector2(0.0, 40.0),
			"cable": _cable_to(junction, p),
		})
	var layout := {
		"id": id,
		"name": name,
		"spawn": spawn,
		"walls": walls,
		"stairs": stairs,
		"junction": junction,
		"cable": slots[0]["cable"],
		"gold_dust": slots[1]["dust"],
		"drawer_a": drawers[0],
		"drawer_b": drawers[1],
		"drawer_c": drawers[2],
		"main_safe": slots[0]["pos"],
		"high_dust": slots[1]["pos"],
		"high_watch": slots[2]["pos"],
		"decoy_a": slots[3]["pos"],
		"decoy_b": slots[4]["pos"],
		"watch_waypoint": slots[2]["watch"],
		"watch_guard_index": 0,
		"slots": slots,
		"mounts": mounts,
		"base_patrols": patrols,
		"patrols": patrols,
		"restricted": [],
		"cameras": [],
	}
	if not vault_wings.is_empty():
		layout["vault_wings"] = vault_wings
	return layout


static func _cable_to(junction: Vector2, target: Vector2) -> Array:
	return [junction, Vector2(target.x, junction.y), target]


static func _stair(dir: String, pos: Vector2, to_floor: int, landing: Vector2) -> Dictionary:
	return {"dir": dir, "pos": pos, "to_floor": to_floor, "landing": landing, "size": HeistConfig.STAIR_ZONE}


static func _patrol(points: Array) -> Array:
	var route: Array = []
	for point in points:
		route.append({"pos": point, "pause": 0.6, "watch": false})
	return route


static func _mount(pos: Vector2, dir: Vector2, slots: Array) -> Dictionary:
	return {"pos": pos, "dir": dir, "slots": slots}


static func _closed_outer() -> Array[Rect2]:
	var t := HeistConfig.WALL_THICKNESS
	var rects: Array[Rect2] = []
	rects.append(Rect2(HeistConfig.BUILDING_LEFT, HeistConfig.BUILDING_TOP, HeistConfig.BUILDING_RIGHT - HeistConfig.BUILDING_LEFT, t))
	rects.append(Rect2(HeistConfig.BUILDING_LEFT, HeistConfig.BUILDING_TOP, t, HeistConfig.BUILDING_BOTTOM - HeistConfig.BUILDING_TOP))
	rects.append(Rect2(HeistConfig.BUILDING_RIGHT - t, HeistConfig.BUILDING_TOP, t, HeistConfig.BUILDING_BOTTOM - HeistConfig.BUILDING_TOP))
	rects.append(Rect2(HeistConfig.BUILDING_LEFT, HeistConfig.BUILDING_BOTTOM - t, HeistConfig.BUILDING_RIGHT - HeistConfig.BUILDING_LEFT, t))
	rects.append(Rect2(-t, -t, HeistConfig.VIEW_WIDTH + t * 2.0, t))
	rects.append(Rect2(-t, HeistConfig.VIEW_HEIGHT, HeistConfig.VIEW_WIDTH + t * 2.0, t))
	rects.append(Rect2(-t, 0.0, t, HeistConfig.VIEW_HEIGHT))
	rects.append(Rect2(HeistConfig.VIEW_WIDTH, 0.0, t, HeistConfig.VIEW_HEIGHT))
	return rects


static func _bank_f2_walls() -> Array[Rect2]:
	var rects := _closed_outer()
	Layouts._add_horizontal_with_doors(rects, 240.0, [240.0, 640.0, 1040.0], 72.0, 16.0, 40.0, 1240.0)
	Layouts._add_vertical_with_doors(rects, 440.0, [140.0, 360.0], 72.0, 16.0, 48.0, 600.0)
	Layouts._add_vertical_with_doors(rects, 840.0, [140.0, 360.0], 72.0, 16.0, 48.0, 600.0)
	return rects


static func _bank_f3_walls() -> Array[Rect2]:
	var rects := _closed_outer()
	Layouts._add_horizontal_with_doors(rects, 220.0, [200.0, 640.0, 1080.0], 72.0, 16.0, 40.0, 1240.0)
	Layouts._add_horizontal_with_doors(rects, 420.0, [320.0, 960.0], 72.0, 16.0, 40.0, 1240.0)
	Layouts._add_vertical_with_doors(rects, 640.0, [120.0, 320.0, 510.0], 72.0, 16.0, 48.0, 600.0)
	return rects


static func _gallery_f2_walls() -> Array[Rect2]:
	var rects := _closed_outer()
	Layouts._add_vertical_with_doors(rects, 300.0, [180.0, 420.0], 72.0, 16.0, 48.0, 600.0)
	Layouts._add_vertical_with_doors(rects, 980.0, [180.0, 420.0], 72.0, 16.0, 48.0, 600.0)
	return rects


static func _gallery_f3_walls() -> Array[Rect2]:
	var rects := _closed_outer()
	Layouts._add_horizontal_with_doors(rects, 260.0, [320.0, 960.0], 72.0, 16.0, 40.0, 1240.0)
	Layouts._add_vertical_with_doors(rects, 640.0, [140.0, 420.0], 72.0, 16.0, 48.0, 600.0)
	return rects


static func _vault_f2_walls() -> Array[Rect2]:
	var rects := _closed_outer()
	Layouts._add_vertical_with_doors(rects, 320.0, [160.0, 400.0], 72.0, 16.0, 48.0, 600.0)
	Layouts._add_vertical_with_doors(rects, 960.0, [160.0, 400.0], 72.0, 16.0, 48.0, 600.0)
	Layouts._add_horizontal_with_doors(rects, 280.0, [180.0, 1100.0], 72.0, 16.0, 40.0, 1240.0)
	return rects


static func _vault_f3_walls() -> Array[Rect2]:
	var rects := _closed_outer()
	Layouts._add_vertical_with_doors(rects, 360.0, [180.0, 420.0], 72.0, 16.0, 48.0, 600.0)
	Layouts._add_vertical_with_doors(rects, 920.0, [180.0, 420.0], 72.0, 16.0, 48.0, 600.0)
	Layouts._add_horizontal_with_doors(rects, 300.0, [640.0], 72.0, 16.0, 360.0, 920.0)
	return rects
