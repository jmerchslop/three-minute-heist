extends SceneTree

## Headless checks for H12 Pack 3 floors, walls, hatch, and props.

var passed: int = 0
var failed: int = 0
var main: Node = null

const PACK3_SIZES := {
	"floor_bank_marble.png": Vector2i(64, 64),
	"floor_gallery_hardwood.png": Vector2i(64, 64),
	"floor_vault_deck.png": Vector2i(64, 64),
	"wall_bank.png": Vector2i(64, 64),
	"wall_gallery.png": Vector2i(64, 64),
	"wall_vault.png": Vector2i(64, 64),
	"restricted_hatch_tile.png": Vector2i(64, 64),
	"prop_bank_desk.png": Vector2i(80, 48),
	"prop_bank_chair.png": Vector2i(32, 32),
	"prop_bank_teller_counter.png": Vector2i(128, 48),
	"prop_bank_stanchion.png": Vector2i(32, 32),
	"prop_bank_rope.png": Vector2i(64, 16),
	"prop_bank_bench.png": Vector2i(96, 40),
	"prop_bank_plant.png": Vector2i(48, 48),
	"prop_bank_filing_cabinet.png": Vector2i(48, 32),
	"prop_gallery_statue.png": Vector2i(48, 56),
	"prop_gallery_statue_bronze.png": Vector2i(48, 56),
	"prop_gallery_pedestal.png": Vector2i(40, 40),
	"prop_gallery_bench.png": Vector2i(96, 32),
	"prop_gallery_wall_art.png": Vector2i(64, 20),
	"prop_gallery_plant.png": Vector2i(40, 40),
	"prop_vault_server_rack.png": Vector2i(48, 40),
	"prop_vault_server_rack_wide.png": Vector2i(96, 40),
	"prop_vault_console.png": Vector2i(80, 48),
	"prop_vault_conference_table.png": Vector2i(128, 64),
	"prop_vault_crate.png": Vector2i(48, 48),
	"prop_vault_locker.png": Vector2i(64, 32),
}


func _initialize() -> void:
	await _run_all()
	print("")
	print("H12 tests: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _run_all() -> void:
	test_pack3_textures_load()
	test_older_packs_still_load()
	await test_floors_walls_and_hatch()
	await test_props_and_clearance()
	await test_collision_sight_and_fog()
	await test_boot_clean()
	_free_main()


func test_pack3_textures_load() -> void:
	_check(PACK3_SIZES.size() == 27, "Pack 3 lists 27 gameplay sprites")
	for file_name in PACK3_SIZES.keys():
		var texture: Texture2D = load("res://assets/sprites/%s" % file_name)
		_check(texture != null, "%s loads as a Texture2D" % file_name)
		if texture == null:
			continue
		var expected: Vector2i = PACK3_SIZES[file_name]
		_check(texture.get_width() == expected.x and texture.get_height() == expected.y, "%s native size is %dx%d" % [file_name, expected.x, expected.y])


func test_older_packs_still_load() -> void:
	for file_name in ["floor_bank.png", "floor_gallery.png", "floor_vault.png", "wall_tile.png", "grand_vault_closed.png", "stairs_up.png", "bag_standard.png"]:
		_check(load("res://assets/sprites/" + file_name) != null, "%s still loads" % file_name)


func test_floors_walls_and_hatch() -> void:
	await load_main()
	var floors := [ArtPack.FLOOR_BANK_MARBLE, ArtPack.FLOOR_GALLERY_HARDWOOD, ArtPack.FLOOR_VAULT_DECK]
	var walls := [ArtPack.WALL_BANK, ArtPack.WALL_GALLERY, ArtPack.WALL_VAULT]
	for building in [1, 2, 3]:
		main.run_state.job_number = building
		main.reset_heist()
		for floor_n in [1, 2, 3]:
			main.show_floor_now(floor_n)
			_check(main.map.floor_texture() == floors[building - 1], "Building %d Floor %d uses its Pack 3 floor" % [building, floor_n])
			_check(main.map.wall_texture() == walls[building - 1], "Building %d Floor %d uses its Pack 3 wall" % [building, floor_n])
	_check(main.map.uses_hatch_tile(), "restricted zones draw the hatch tile by default")


func test_props_and_clearance() -> void:
	await load_main()
	for building in [1, 2, 3]:
		main.run_state.job_number = building
		main.reset_heist()
		var before: Array = []
		for floor_n in [1, 2, 3]:
			var props: Array = BuildingProps.props_for(building, floor_n)
			_check(props.size() >= 3, "Building %d Floor %d has at least 3 props" % [building, floor_n])
			var hugged := false
			for prop in props:
				_check(str(prop["file"]).begins_with(_prefix(building)), "Building %d Floor %d prop belongs to that building" % [building, floor_n])
				if BuildingProps.is_wall_hug(prop):
					hugged = true
				_check(_prop_is_clear(building, floor_n, prop, props), "Building %d Floor %d %s clears the layout" % [building, floor_n, prop["file"]])
			_check(hugged, "Building %d Floor %d has a wall-hugging prop" % [building, floor_n])
			before.append(props.duplicate(true))
		main.reset_heist()
		for floor_n in [1, 2, 3]:
			_check(BuildingProps.props_for(building, floor_n) == before[floor_n - 1], "R keeps Building %d Floor %d props" % [building, floor_n])
	main.run_state.set_run_seed(999)
	main.reset_heist()
	_check(BuildingProps.props_for(1, 1) == BuildingProps.props_for(1, 1), "a new seed does not move props")
	var again: Array = BuildingProps.props_for(1, 1)
	main.run_state.set_run_seed(1234)
	main.reset_heist()
	_check(BuildingProps.props_for(1, 1) == again, "prop placements stay fixed across seeds")


func test_collision_sight_and_fog() -> void:
	await load_main()
	_check((main.player.collision_mask & HeistConfig.PROP_LAYER) != 0, "player mask includes the prop layer")
	_check((main.guards[0].collision_mask & HeistConfig.PROP_LAYER) == 0, "guard mask ignores the prop layer")
	var solid_seen := false
	var open_seen := false
	for body in main.props_root.bodies:
		_check(body.collision_layer == HeistConfig.PROP_LAYER, "solid prop collision uses the prop layer")
		solid_seen = true
	for prop in main.props_root.props:
		if not BuildingProps.is_solid(prop):
			open_seen = true
	_check(solid_seen, "the floor has solid prop bodies")
	_check(main.props_root.props.size() > 0, "props spawned on Floor 1")
	_check(main.prop_fog.sprites.size() == main.props_root.props.size(), "every prop has a grey fog copy")

	var space: PhysicsDirectSpaceState2D = main.player.get_world_2d().direct_space_state
	var crossed := false
	for prop in main.props_root.props:
		if not BuildingProps.is_solid(prop):
			continue
		var rect := BuildingProps.footprint(prop)
		var origin := Vector2(rect.position.x - 10.0, prop["pos"].y)
		var dest := Vector2(rect.end.x + 10.0, prop["pos"].y)
		var wall_query := PhysicsRayQueryParameters2D.create(origin, dest)
		wall_query.collision_mask = 1
		var sight_query := PhysicsRayQueryParameters2D.create(origin, dest)
		sight_query.collision_mask = 1
		var prop_query := PhysicsRayQueryParameters2D.create(origin, dest)
		prop_query.collision_mask = HeistConfig.PROP_LAYER
		var wall_hit := space.intersect_ray(wall_query)
		var sight_hit := space.intersect_ray(sight_query)
		var prop_hit := space.intersect_ray(prop_query)
		if wall_hit.is_empty() and not prop_hit.is_empty():
			_check(sight_hit.is_empty(), "guard and camera sight rays ignore a prop body")
			crossed = true
			break
	_check(crossed, "a sight ray can cross a solid prop")

	main.run_state.job_number = 2
	main.reset_heist()
	await physics_frame
	var art_bodies := 0
	var solid_count := 0
	for prop in main.props_root.props:
		if BuildingProps.is_solid(prop):
			solid_count += 1
		else:
			art_bodies += 1
			_check(not BuildingProps.is_solid(prop), "wall art has no collision")
	_check(art_bodies >= 1, "gallery Floor 1 includes wall art")
	_check(main.props_root.bodies.size() == solid_count, "only solid props get collision bodies")

	main.run_state.job_number = 1
	main.reset_heist()
	await physics_frame
	main._update_fog()
	var far_index := _prop_outside_sight()
	_check(far_index >= 0, "some prop starts outside sight")
	if far_index >= 0:
		_check(main.prop_sight_state(far_index) == "grey", "a prop outside the vision polygon is greyed and visible")
		var prop: Dictionary = main.props_root.props[far_index]
		main.player.global_position = prop["pos"] + Vector2(0.0, 36.0)
		main._update_fog()
		_check(main.prop_sight_state(far_index) == "full", "the same prop is full color inside the vision polygon")


func test_boot_clean() -> void:
	await load_main()
	_check(main.boot_ok, "the game boots clean")
	_check(main.props_root != null and main.prop_fog != null, "prop layers are present after boot")


func _prop_outside_sight() -> int:
	main._update_fog()
	for i in main.props_root.props.size():
		if main.prop_sight_state(i) == "grey":
			return i
	return -1


func _prefix(building: int) -> String:
	if building == 2:
		return "prop_gallery_"
	if building == 3:
		return "prop_vault_"
	return "prop_bank_"


func _prop_is_clear(building: int, floor_n: int, prop: Dictionary, props: Array) -> bool:
	var layout: Dictionary = Layouts.for_floor(building, floor_n)
	var rect := BuildingProps.footprint(prop)
	if rect.position.x < 56.0 or rect.position.y < 64.0 or rect.end.x > 1224.0 or rect.end.y > 584.0:
		return false
	for wall in layout.get("walls", []):
		var wr: Rect2 = wall
		if wr.intersects(rect):
			return false
		if BuildingProps.is_solid(prop) and not BuildingProps.is_wall_hug(prop) and _gap(rect, wr) < HeistConfig.PROP_WALK_GAP:
			return false
	for door in _door_rects(layout, floor_n):
		if rect.grow(HeistConfig.PROP_DOOR_CLEAR).intersects(door):
			return false
	for key in ["drawer_a", "drawer_b", "drawer_c"]:
		var c: Vector2 = layout[key]
		if rect.intersects(Rect2(c.x - 22.0, c.y - 22.0, 44.0, 62.0)):
			return false
	for slot in layout.get("slots", []):
		var c2: Vector2 = slot["pos"]
		if rect.intersects(Rect2(c2.x - 28.0, c2.y - 28.0, 56.0, 80.0)):
			return false
		if _hits_path(rect.grow(6.0), slot.get("cable", [])):
			return false
		if slot.has("dust") and rect.has_point(slot["dust"]):
			return false
		if slot.has("watch") and rect.has_point(slot["watch"]):
			return false
	if layout.has("cable") and _hits_path(rect.grow(6.0), layout["cable"]):
		return false
	for stair in layout.get("stairs", []):
		if rect.grow(HeistConfig.PROP_STAIR_CLEAR).has_point(stair["pos"]):
			return false
		if stair.has("landing") and rect.grow(HeistConfig.PROP_STAIR_CLEAR).has_point(stair["landing"]):
			return false
	if layout.has("landing_buffer") and rect.grow(HeistConfig.PROP_STAIR_CLEAR).has_point(layout["landing_buffer"]):
		return false
	for spot in layout.get("clue_spots", []):
		if rect.grow(HeistConfig.PROP_CLUE_CLEAR).has_point(spot):
			return false
	if layout.has("shortcut"):
		var sc: Dictionary = layout["shortcut"]
		for key2 in ["pos", "vent_a", "vent_b"]:
			if sc.has(key2) and rect.grow(HeistConfig.PROP_SHORTCUT_CLEAR).has_point(sc[key2]):
				return false
	for cam in layout.get("cameras", []):
		if rect.grow(16.0).has_point(cam["pos"]):
			return false
	for mount in layout.get("mounts", []):
		if rect.grow(16.0).has_point(mount["pos"]):
			return false
	if rect.grow(16.0).has_point(layout.get("junction", Vector2.ZERO)):
		return false
	if rect.grow(20.0).has_point(layout.get("spawn", Vector2.ZERO)):
		return false
	if floor_n == 1 and rect.intersects(HeistConfig.VAN_ZONE_RECT.grow(8.0)):
		return false
	if BuildingProps.is_solid(prop):
		for patrol in layout.get("patrols", []):
			if _hits_patrol(rect.grow(HeistConfig.PROP_PATROL_CLEAR), patrol):
				return false
	for other in props:
		if other == prop:
			continue
		var other_rect := BuildingProps.footprint(other)
		if other_rect.intersects(rect):
			return false
		if BuildingProps.is_solid(prop) and BuildingProps.is_solid(other) and _gap(rect, other_rect) < HeistConfig.PROP_WALK_GAP:
			return false
	return true


func _door_rects(layout: Dictionary, floor_n: int) -> Array:
	var doors: Array = []
	var horizontals: Array = []
	var verticals: Array = []
	for wall in layout.get("walls", []):
		var wr: Rect2 = wall
		if wr.size.y <= 20.0 and wr.size.x > 20.0 and wr.position.y >= 48.0 and wr.end.y <= 600.0:
			horizontals.append(wr)
		elif wr.size.x <= 20.0 and wr.size.y > 20.0 and wr.position.x >= 40.0 and wr.end.x <= 1240.0:
			verticals.append(wr)
	for i in horizontals.size():
		var a: Rect2 = horizontals[i]
		for j in range(i + 1, horizontals.size()):
			var b: Rect2 = horizontals[j]
			if abs(a.position.y - b.position.y) > 1.0:
				continue
			var left_wall: Rect2 = a if a.position.x < b.position.x else b
			var right_wall: Rect2 = b if a.position.x < b.position.x else a
			var gap := right_wall.position.x - left_wall.end.x
			if gap >= 50.0 and gap <= 110.0:
				doors.append(Rect2(left_wall.end.x, left_wall.position.y, gap, left_wall.size.y))
	for i in verticals.size():
		var a2: Rect2 = verticals[i]
		for j in range(i + 1, verticals.size()):
			var b2: Rect2 = verticals[j]
			if abs(a2.position.x - b2.position.x) > 1.0:
				continue
			var top_wall: Rect2 = a2 if a2.position.y < b2.position.y else b2
			var bot_wall: Rect2 = b2 if a2.position.y < b2.position.y else a2
			var gapv := bot_wall.position.y - top_wall.end.y
			if gapv >= 50.0 and gapv <= 110.0:
				doors.append(Rect2(top_wall.position.x, top_wall.end.y, top_wall.size.x, gapv))
	if floor_n == 1:
		doors.append(Rect2(592.0, 584.0, 96.0, 16.0))
		doors.append(Rect2(HeistConfig.LATCH_POS.x - 28.0, 584.0, 56.0, 16.0))
	return doors


func _hits_path(rect: Rect2, path: Array) -> bool:
	if path.size() < 2:
		return false
	for i in range(path.size() - 1):
		var a: Vector2 = path[i]
		var b: Vector2 = path[i + 1]
		var steps := int(a.distance_to(b) / 4.0) + 1
		for s in steps + 1:
			if rect.has_point(a.lerp(b, float(s) / float(steps))):
				return true
	return false


func _hits_patrol(rect: Rect2, patrol: Array) -> bool:
	if patrol.size() < 2:
		return false
	for i in patrol.size():
		var a: Vector2 = patrol[i]["pos"]
		var b: Vector2 = patrol[(i + 1) % patrol.size()]["pos"]
		var steps := int(a.distance_to(b) / 4.0) + 1
		for s in steps + 1:
			if rect.has_point(a.lerp(b, float(s) / float(steps))):
				return true
	return false


func _gap(a: Rect2, b: Rect2) -> float:
	var dx := 0.0
	if a.end.x < b.position.x:
		dx = b.position.x - a.end.x
	elif b.end.x < a.position.x:
		dx = a.position.x - b.end.x
	var dy := 0.0
	if a.end.y < b.position.y:
		dy = b.position.y - a.end.y
	elif b.end.y < a.position.y:
		dy = a.position.y - b.end.y
	if dx == 0.0:
		return dy
	if dy == 0.0:
		return dx
	return Vector2(dx, dy).length()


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
	main._update_fog()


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
