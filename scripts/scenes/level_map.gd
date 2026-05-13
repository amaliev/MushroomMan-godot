extends TileMapLayer

@export var title = ""
var grid = null

signal game_state_updated
signal level_finished

var player_pos : Vector2i
var is_gone = false
var nav_input := RepeatInput.new(0.4, 0.08)

func _ready():
	player_pos = get_used_cells_by_id(-1, C.ATLAS_TO_ENUM.find_key(C.Cell.Mush))[0]

func _process(delta):
	if is_gone:
		return

	var dir = Vector2i(0,0)
	var action = ""
	if Input.is_action_pressed("move_right"):
		dir = Vector2i(1,0)
		action = "right"
	if Input.is_action_pressed("move_left"):
		dir = Vector2i(-1,0)
		action = "left"
	if Input.is_action_pressed("move_down"):
		dir = Vector2i(0,1)
		action = "down"
	if Input.is_action_pressed("move_up"):
		dir = Vector2i(0,-1)
		action = "up"

	if nav_input.update_and_should_fire(delta, action):
		move(dir, player_pos + dir)

func move(dir, dest):
	var new_state = MapNav.next_state(grid, GameState.items, dir, dest)
	MapNav.update_grid(grid, {}, new_state, player_pos)
	if new_state.is_player_removed:
		remove_player()
	if new_state.new_player_coords != null:
		add_player(new_state.new_player_coords)
	if new_state.new_jelly_coords != null:
		set_cell(new_state.new_jelly_coords, 0, C.ATLAS_TO_ENUM.find_key(C.Cell.Jelly))
	for coord in new_state.destroyed_coords:
		erase_cell(coord)
	GameState.items.add(new_state.item_delta)
	if new_state.is_won:
		game_win()
	if new_state.is_lost:
		game_over()

	game_state_updated.emit()

func remove_player():
	var player_enum = C.ATLAS_TO_ENUM[get_cell_atlas_coords(player_pos)]
	if player_enum == C.Cell.Mush:
		erase_cell(player_pos)
	else:
		set_cell(player_pos, 0, C.ATLAS_TO_ENUM.find_key(C.Cell.Water))

func add_player(new_pos):
	var dest_enum = C.ATLAS_TO_ENUM[get_cell_atlas_coords(new_pos)]
	var mush_enum = C.Cell.Mush
	if dest_enum == C.Cell.Water:
		mush_enum = C.Cell.MushWater
	set_cell(new_pos, 0, C.ATLAS_TO_ENUM.find_key(mush_enum))
	player_pos = new_pos

func game_win():
	# TODO: ToastParty warnings / customize
	ToastParty.show({
		"text": "You win!",
		"bgcolor": Color("white"),
		"color": Color("black"),
		"gravity": "top",
		"direction": "center",
		"text_size": 36,
		"use_font": true
	})
	set_cell(get_used_cells_by_id(-1, C.ATLAS_TO_ENUM.find_key(C.Cell.Exit))[0], 0, C.ATLAS_TO_ENUM.find_key(C.Cell.ExitOpen))
	is_gone = true
	GameState.level += 1
	SaveManager.unlock_level(GameState.level)
	level_finished.emit()

func game_over():
	ToastParty.show({
		"text": "You died!",
		"bgcolor": Color("white"),
		"color": Color("black"),
		"gravity": "top",
		"direction": "center",
		"text_size": 36,
		"use_font": true
	})
	is_gone = true
	level_finished.emit()
