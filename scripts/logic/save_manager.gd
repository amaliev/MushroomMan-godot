extends Node

const SAVE_PATH = "user://save.cfg"
const ENCRYPTION_KEY = "OARZrwGiF5+07mJr"

var max_level_reached: int = 1

func _ready() -> void:
	load_save()

func save() -> void:
	var file = FileAccess.open_encrypted_with_pass(SAVE_PATH, FileAccess.WRITE, ENCRYPTION_KEY)
	file.store_string(JSON.stringify({"max_level": max_level_reached}))
	file.close()

func load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file = FileAccess.open_encrypted_with_pass(SAVE_PATH, FileAccess.READ, ENCRYPTION_KEY)
	var data = JSON.parse_string(file.get_as_text())
	file.close()
	max_level_reached = data.get("max_level", 0)

func unlock_level(level: int) -> void:
	if level > max_level_reached:
		max_level_reached = level
		save()
