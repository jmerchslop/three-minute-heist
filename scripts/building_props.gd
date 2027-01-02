class_name BuildingProps
extends RefCounted

## Fixed decorative props for each building floor. Placements never shuffle.

const WALL_HUG := [
	"prop_bank_filing_cabinet.png",
	"prop_gallery_statue.png",
	"prop_gallery_statue_bronze.png",
	"prop_gallery_wall_art.png",
	"prop_vault_server_rack.png",
	"prop_vault_server_rack_wide.png",
	"prop_vault_locker.png",
]

const NO_COLLISION := [
	"prop_gallery_wall_art.png",
	"prop_bank_rope.png",
]

const SIZES := {
	"prop_bank_desk.png": Vector2(80, 48),
	"prop_bank_chair.png": Vector2(32, 32),
	"prop_bank_teller_counter.png": Vector2(128, 48),
	"prop_bank_stanchion.png": Vector2(32, 32),
	"prop_bank_rope.png": Vector2(64, 16),
	"prop_bank_bench.png": Vector2(96, 40),
	"prop_bank_plant.png": Vector2(48, 48),
	"prop_bank_filing_cabinet.png": Vector2(48, 32),
	"prop_gallery_statue.png": Vector2(48, 56),
	"prop_gallery_statue_bronze.png": Vector2(48, 56),
	"prop_gallery_pedestal.png": Vector2(40, 40),
	"prop_gallery_bench.png": Vector2(96, 32),
	"prop_gallery_wall_art.png": Vector2(64, 20),
	"prop_gallery_plant.png": Vector2(40, 40),
	"prop_vault_server_rack.png": Vector2(48, 40),
	"prop_vault_server_rack_wide.png": Vector2(96, 40),
	"prop_vault_console.png": Vector2(80, 48),
	"prop_vault_conference_table.png": Vector2(128, 64),
	"prop_vault_crate.png": Vector2(48, 48),
	"prop_vault_locker.png": Vector2(64, 32),
}


static func props_for(building: int, floor_number: int) -> Array:
	var key := "%d_%d" % [building, floor_number]
	var table := _table()
	if table.has(key):
		return table[key]
	return []


static func footprint(prop: Dictionary) -> Rect2:
	var size: Vector2 = SIZES.get(str(prop["file"]), Vector2(32, 32))
	var rot := int(prop.get("rot", 0)) % 360
	if rot == 90 or rot == 270:
		size = Vector2(size.y, size.x)
	var pos: Vector2 = prop["pos"]
	return Rect2(pos - size * 0.5, size)


static func is_solid(prop: Dictionary) -> bool:
	return not NO_COLLISION.has(str(prop["file"]))


static func is_wall_hug(prop: Dictionary) -> bool:
	return WALL_HUG.has(str(prop["file"]))


static func _p(file_name: String, pos: Vector2, rot: int = 0) -> Dictionary:
	return {"file": file_name, "pos": pos, "rot": rot}


static func _table() -> Dictionary:
	return {
		"1_1": [
			_p("prop_bank_filing_cabinet.png", Vector2(800.0, 568.0), 180),
			_p("prop_bank_desk.png", Vector2(248.0, 128.0), 0),
			_p("prop_bank_chair.png", Vector2(352.0, 128.0), 0),
			_p("prop_bank_teller_counter.png", Vector2(640.0, 336.0), 0),
			_p("prop_bank_bench.png", Vector2(430.0, 500.0), 0),
			_p("prop_bank_plant.png", Vector2(952.0, 512.0), 0),
		],
		"1_2": [
			_p("prop_bank_filing_cabinet.png", Vector2(80.0, 568.0), 180),
			_p("prop_bank_desk.png", Vector2(1128.0, 320.0), 0),
			_p("prop_bank_chair.png", Vector2(512.0, 184.0), 0),
			_p("prop_bank_bench.png", Vector2(736.0, 508.0), 0),
			_p("prop_bank_plant.png", Vector2(360.0, 512.0), 0),
		],
		"1_3": [
			_p("prop_bank_filing_cabinet.png", Vector2(80.0, 568.0), 180),
			_p("prop_bank_desk.png", Vector2(1128.0, 512.0), 0),
			_p("prop_bank_chair.png", Vector2(576.0, 152.0), 0),
			_p("prop_bank_bench.png", Vector2(736.0, 508.0), 0),
			_p("prop_bank_plant.png", Vector2(408.0, 512.0), 0),
		],
		"2_1": [
			_p("prop_gallery_statue.png", Vector2(80.0, 556.0), 180),
			_p("prop_gallery_statue_bronze.png", Vector2(800.0, 92.0), 0),
			_p("prop_gallery_wall_art.png", Vector2(752.0, 574.0), 180),
			_p("prop_gallery_pedestal.png", Vector2(640.0, 176.0), 0),
			_p("prop_gallery_bench.png", Vector2(416.0, 520.0), 0),
			_p("prop_gallery_plant.png", Vector2(1156.0, 508.0), 0),
		],
		"2_2": [
			_p("prop_gallery_statue.png", Vector2(264.0, 560.0), 90),
			_p("prop_gallery_statue_bronze.png", Vector2(1196.0, 248.0), 90),
			_p("prop_gallery_wall_art.png", Vector2(616.0, 74.0), 0),
			_p("prop_gallery_pedestal.png", Vector2(804.0, 508.0), 0),
			_p("prop_gallery_bench.png", Vector2(1104.0, 520.0), 0),
			_p("prop_gallery_plant.png", Vector2(532.0, 508.0), 0),
		],
		"2_3": [
			_p("prop_gallery_statue.png", Vector2(80.0, 556.0), 180),
			_p("prop_gallery_statue_bronze.png", Vector2(1196.0, 300.0), 90),
			_p("prop_gallery_wall_art.png", Vector2(744.0, 574.0), 180),
			_p("prop_gallery_pedestal.png", Vector2(420.0, 124.0), 0),
			_p("prop_gallery_bench.png", Vector2(1120.0, 520.0), 0),
			_p("prop_gallery_plant.png", Vector2(420.0, 508.0), 0),
		],
		"3_1": [
			_p("prop_vault_server_rack.png", Vector2(80.0, 564.0), 180),
			_p("prop_vault_locker.png", Vector2(1208.0, 200.0), 90),
			_p("prop_vault_console.png", Vector2(632.0, 240.0), 0),
			_p("prop_vault_crate.png", Vector2(1016.0, 512.0), 0),
		],
		"3_2": [
			_p("prop_vault_server_rack.png", Vector2(80.0, 564.0), 180),
			_p("prop_vault_locker.png", Vector2(1208.0, 200.0), 90),
			_p("prop_vault_console.png", Vector2(760.0, 470.0), 0),
			_p("prop_vault_crate.png", Vector2(1048.0, 512.0), 0),
			_p("prop_vault_conference_table.png", Vector2(496.0, 376.0), 0),
		],
		"3_3": [
			_p("prop_vault_server_rack.png", Vector2(80.0, 564.0), 180),
			_p("prop_vault_locker.png", Vector2(1208.0, 200.0), 90),
			_p("prop_vault_console.png", Vector2(552.0, 128.0), 0),
			_p("prop_vault_crate.png", Vector2(840.0, 512.0), 0),
			_p("prop_vault_conference_table.png", Vector2(480.0, 488.0), 0),
		],
	}
