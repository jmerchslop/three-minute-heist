extends RefCounted

## Small story save. Missing or broken files fall back to defaults.

const DEFAULT_PATH := "user://story_save.json"

var save_path: String = DEFAULT_PATH
var data: Dictionary = {}


func _init() -> void:
	data = defaults()


func defaults() -> Dictionary:
	return {
		"version": 1,
		"intro_seen": false,
		"offshore_cash": 0,
	}


func load_save() -> void:
	data = defaults()
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var loaded: Dictionary = parsed
	for key in loaded.keys():
		data[key] = loaded[key]
	if not data.has("version"):
		data["version"] = 1
	if not data.has("intro_seen"):
		data["intro_seen"] = false
	if not data.has("offshore_cash"):
		data["offshore_cash"] = 0


func save() -> void:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data))


func intro_seen() -> bool:
	return bool(data.get("intro_seen", false))


func mark_intro_seen() -> void:
	data["intro_seen"] = true
	save()
