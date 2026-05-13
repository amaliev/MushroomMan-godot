@tool
extends EditorPlugin

var _save_watcher: Timer

func _enter_tree():
	#_save_watcher = Timer.new()
	#_save_watcher.wait_time = 0.5
	#_save_watcher.one_shot = true
	#add_child(_save_watcher)
	#_save_watcher.timeout.connect(_sync_all_levels)

	# TODO: Check which files changed
	#get_editor_interface().get_resource_filesystem().filesystem_changed.connect(
		#_on_filesystem_changed
	#)

	#add_tool_menu_item("Sync Levels to JSON", _sync_all_levels)
	
	add_tool_menu_item("Sync Levels to JSON", _sync_bin)

func _exit_tree() -> void:
	remove_tool_menu_item("Sync Levels to JSON")
	if _save_watcher:
		_save_watcher.queue_free()

func _on_filesystem_changed() -> void:
	_save_watcher.start()

func _sync_all_levels() -> void:
	var dir = DirAccess.open(C.LEVEL_TILEMAP_DIR)
	if dir == null:
		return
	dir.list_dir_begin()
	var fname = dir.get_next()
	var new_data = {}
	while fname != "":
		if fname.begins_with("l_") and fname.ends_with(".tscn"):
			var level = fname.substr(fname.find("l_")+2, 3)
			new_data[level] = _file_to_json(C.LEVEL_TILEMAP_DIR + "/" + fname)
		fname = dir.get_next()
	_write_json(new_data)

func _file_to_json(scene_path):
	var packed = load(scene_path) as PackedScene
	if packed == null:
		return
	var instance = packed.instantiate()
	var json = TilemapConverter.tilemap_to_json(instance)
	instance.free()
	return json

func _sync_bin():
	var file = FileAccess.open(C.LEVEL_DATA_BIN_FILE, FileAccess.READ)
	if not file:
		return
	
	var json = TilemapConverter.bin_data_to_json(file.get_as_text())
	_write_json(json, true)

func _write_json(data, temp=false):
	var file = FileAccess.open(C.LEVEL_DATA_TEMP_FILE if temp else C.LEVEL_DATA_FILE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()
		print("Synced level data.")
