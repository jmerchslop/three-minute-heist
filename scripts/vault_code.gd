class_name VaultCode
extends RefCounted

## Deterministic 3-digit vault codes and the one clue spot for one building.


static func code_for(seed: int) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var code := ""
	while true:
		var a := rng.randi_range(0, 9)
		var b := rng.randi_range(0, 9)
		var c := rng.randi_range(0, 9)
		if a == b and b == c:
			continue
		code = "%d%d%d" % [a, b, c]
		break
	return code


static func pick_clue(seed: int, floor1_spots: Array, floor2_spots: Array) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 17
	var floor_number := 1 if rng.randi_range(0, 1) == 0 else 2
	var spots: Array = floor1_spots if floor_number == 1 else floor2_spots
	var index := rng.randi_range(0, spots.size() - 1)
	return {"floor": floor_number, "pos": spots[index], "read": false}


static func format_code(code: String) -> String:
	if code.length() < 3:
		return code
	return "%s-%s-%s" % [code[0], code[1], code[2]]
