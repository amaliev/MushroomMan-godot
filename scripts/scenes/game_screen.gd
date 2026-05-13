extends ColorRect

var current_map : TileMapLayer = null

var undo_input := RepeatInput.new(0.4, 0.08)

# TODO: General layout improvements
# TODO: Get tile for opened door
# TODO: Add sound effects / music?
func _ready():
	GameState.clear()
	
	var file = FileAccess.open(C.LEVEL_DATA_FILE, FileAccess.READ)
	if not file:
		quit_to_menu()
		return
	var full_json_data = JSON.parse_string(file.get_as_text())
	if "%03d" % GameState.level not in full_json_data:
		quit_to_menu()
		return
	setup_map(full_json_data["%03d" % GameState.level])

	# TODO: Add author credits

	$Title.push_color(Color("black"))
	$Title.append_text("Level %d: %s" % [GameState.level, current_map.title])
	$Title.pop()
	
	$GridContainer/Key/Icon.texture.region = Rect2i(64*C.ATLAS_TO_ENUM.find_key(C.Cell.Key), Vector2i(64,64))
	$GridContainer/Dollar/Icon.texture.region = Rect2i(64*C.ATLAS_TO_ENUM.find_key(C.Cell.Dollar), Vector2i(64,64))
	$GridContainer/Cement/Icon.texture.region = Rect2i(64*C.ATLAS_TO_ENUM.find_key(C.Cell.Cement), Vector2i(64,64))
	$GridContainer/Air/Icon.texture.region = Rect2i(64*C.ATLAS_TO_ENUM.find_key(C.Cell.Air), Vector2i(64,64))
	
	var used_size = current_map.get_used_rect().size * current_map.tile_set.tile_size[0]
	$MapHolder/SubViewportContainer/SubViewport.size = used_size
	
	_update_state()

func _process(delta):
	if Input.is_action_pressed("quit"):
		quit_to_menu()
	if Input.is_action_pressed("restart"):
		reload()
	if Input.is_action_pressed("undo"):
		if undo_input.update_and_should_fire(delta, "undo"):
			undo()

func setup_map(json):
	# TODO: Can we undo without reinstantiating the map
	if current_map:
		current_map.queue_free()
		current_map = null

	current_map = TilemapConverter.json_to_tilemap(json)
	$MapHolder/SubViewportContainer/SubViewport.add_child(current_map)

	current_map.game_state_updated.connect(_update_state)
	current_map.level_finished.connect(_on_level_finished, ConnectFlags.CONNECT_DEFERRED)

func _update_state():
	update_item($GridContainer/Key/KeyNum, GameState.items.keys)
	update_item($GridContainer/Dollar/DollarNum, GameState.items.dollars)
	update_item($GridContainer/Cement/CementNum, GameState.items.cements)
	update_item($GridContainer/Air/AirNum, GameState.items.airs)
	
	var cur_grid = TilemapConverter.tilemap_to_json(current_map)["grid"]
	if GameState.grid_stack.is_empty() or cur_grid != GameState.grid_stack.back():
		GameState.grid_stack.append(cur_grid)
		if len(GameState.grid_stack) > 1000:
			GameState.grid_stack.pop_front()

func update_item(packed_scene, count):
	packed_scene.clear()
	packed_scene.push_color(Color("black"))
	packed_scene.append_text(": %d" % count)
	packed_scene.pop()

func _on_menu_pressed():
	quit_to_menu()

func _on_restart_pressed():
	reload()

func _on_solve_pressed() -> void:
	solve()

func _on_level_finished():
	await get_tree().create_timer(1.0).timeout
	reload()

func quit_to_menu():
	get_tree().change_scene_to_file("res://menu_screen.tscn")

func reload():
	get_tree().reload_current_scene()

func undo():
	if len(GameState.grid_stack) < 2:
		return
	GameState.grid_stack.pop_back()
	var new_json = {
		"title": current_map.title,
		"grid": GameState.grid_stack.back()
	}
	setup_map(new_json)

func solve():
	var solve_grid = current_map.grid.duplicate(true)
	var solution = MapSolver.solve_map_data(solve_grid, GameState.items.duplicate())
	print(solution)
	if solution == null:
		print("NO SOLUTION!")
		return

	# TODO: 51,78,80,83,84,86: times out
	# TODO: 64: can't get the air by itself
	# TODO: 80: goes off the screen
	# TODO: Keep testing 87 onwards
	for action in solution:
		solve_grid = current_map.grid.duplicate(true)
		var path = MapSolver.fill_action_path(solve_grid, action)
		for dir in path:
			current_map.move(dir, current_map.player_pos + dir)
			await get_tree().create_timer(0.2).timeout
