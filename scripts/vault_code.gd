class_name VaultCode
extends RefCounted

## Deterministic 3-digit vault codes and clue assignments for one building.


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


static func assign_clues(seed: int, floor1_spots: Array, floor2_spots: Array) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 17
	var spots1: Array = floor1_spots.duplicate()
	var spots2: Array = floor2_spots.duplicate()
	_shuffle(spots1, rng)
	_shuffle(spots2, rng)
	var positions: Array = [0, 1, 2]
	_shuffle(positions, rng)
	return [
		{"floor": 1, "pos": spots1[0], "digit": positions[0], "read": false},
		{"floor": 1, "pos": spots1[1], "digit": positions[1], "read": false},
		{"floor": 2, "pos": spots2[0], "digit": positions[2], "read": false},
	]


static func _shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = items[i]
		items[i] = items[j]
		items[j] = tmp
