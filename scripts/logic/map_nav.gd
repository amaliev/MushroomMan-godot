class_name MapNav

static var new_state = null
static var grid = null

static func next_state(gr, items, dir, dest):
	new_state = MapNavState.new()
	grid = gr

	if not _in_bounds(dest):
		return new_state

	match C.int_to_cell(grid[dest[0]][dest[1]])[0]:
		C.Cell.Empty:
			new_state.is_player_removed = true
			new_state.new_player_coords = dest
		C.Cell.Exit:
			new_state.is_player_removed = true
			new_state.is_won = true
		C.Cell.Key:
			new_state.is_player_removed = true
			new_state.new_player_coords = dest
			new_state.item_delta.keys += 1
		C.Cell.Lock:
			if items.keys > 0:
				new_state.is_player_removed = true
				new_state.new_player_coords = dest
				new_state.item_delta.keys -= 1
		C.Cell.Dollar:
			new_state.is_player_removed = true
			new_state.new_player_coords = dest
			new_state.item_delta.dollars += 1
		C.Cell.Guard:
			if items.dollars > 0:
				new_state.is_player_removed = true
				new_state.new_player_coords = dest
				new_state.item_delta.dollars -= 1
		C.Cell.Cement:
			new_state.is_player_removed = true
			new_state.new_player_coords = dest
			new_state.item_delta.cements += 1
		C.Cell.Hole:
			if items.cements > 0:
				new_state.is_player_removed = true
				new_state.new_player_coords = dest
				new_state.item_delta.cements -= 1
			else:
				new_state.is_player_removed = true
				new_state.is_lost = true
		C.Cell.Air:
			new_state.is_player_removed = true
			new_state.new_player_coords = dest
			new_state.item_delta.airs += 3
		C.Cell.Water:
			if items.airs > 0:
				new_state.is_player_removed = true
				new_state.new_player_coords = dest
				new_state.item_delta.airs -= 1
			else:
				new_state.is_player_removed = true
				new_state.is_lost = true
		C.Cell.Jelly:
			_handle_jelly(dir, dest)
		C.Cell.Bomb:
			_handle_bomb(dest)
		C.Cell.Gun:
			_handle_gun(dir, dest)
		var v when v in C.portal_cells:
			_handle_portal(dest, items)
		_:
			pass

	return new_state

static func update_grid(gr, pos, state, prev_pos):
	if state.is_player_removed:
		pos.erase(prev_pos)
		if gr[prev_pos[0]][prev_pos[1]] == C.Cell.MushWater:
			gr[prev_pos[0]][prev_pos[1]] = C.Cell.Water
		else:
			gr[prev_pos[0]][prev_pos[1]] = C.Cell.Empty
	if state.new_player_coords != null:
		pos[state.new_player_coords] = true
		if gr[state.new_player_coords[0]][state.new_player_coords[1]] == C.Cell.Water:
			gr[state.new_player_coords[0]][state.new_player_coords[1]] = C.Cell.MushWater
		else:
			gr[state.new_player_coords[0]][state.new_player_coords[1]] = C.Cell.Mush
	if state.new_jelly_coords != null:
		gr[state.new_jelly_coords[0]][state.new_jelly_coords[1]] = C.Cell.Jelly
	for cell in state.destroyed_coords:
		gr[cell[0]][cell[1]] = 0

static func _handle_jelly(dir, dest):
	var next_dest = dir + dest
	if not _in_bounds(next_dest):
		return
	if grid[next_dest[0]][next_dest[1]] != 0:
		return
	
	new_state.is_player_removed = true
	new_state.new_player_coords = dest
	new_state.new_jelly_coords = next_dest

static func _handle_bomb(dest):
	new_state.is_player_removed = true
	new_state.new_player_coords = dest
	
	var died = false
	for dir in [Vector2i(0,1), Vector2i(0,-1),
		Vector2i(1,1), Vector2i(1,0), Vector2i(1,-1),
		Vector2i(-1,1), Vector2i(-1,0), Vector2i(-1,-1),]:
			died = died or _destroy_cell_is_game_over(dir + dest)
	
	if died:
		new_state.is_lost = true

static func _handle_gun(dir, dest):
	new_state.is_player_removed = true
	new_state.new_player_coords = dest

	if _destroy_cell_is_game_over(dir + dest):
		new_state.is_lost = true

static func _handle_portal(dest, items):
	var partner = _find_portal_partner(dest)
	var partner_cell = C.int_to_cell(grid[partner[0]][partner[1]])
	
	var dir = Vector2i(0,0)
	match partner_cell[1]:
		1:
			dir = Vector2i(0,-1)
		2:
			dir = Vector2i(0,1)
		3:
			dir = Vector2i(-1,0)
		4:
			dir = Vector2i(1,0)

	next_state(grid, items, dir, partner + dir)

static func _destroy_cell_is_game_over(cell):
	var cell_enum = C.int_to_cell(grid[cell[0]][cell[1]])[0]
	if cell_enum == C.Cell.Steel:
		return false
	new_state.destroyed_coords.append(cell)
	if cell_enum == C.Cell.Exit or cell_enum == C.Cell.Tnt:
		return true
	if cell_enum in C.portal_cells:
		new_state.destroyed_coords.append(_find_portal_partner(cell))
	return false

static func _in_bounds(dest):
	return dest[0] >= 0 and dest[0] < len(grid) and dest[1] >= 0 and dest[1] < len(grid[0])

static func _find_portal_partner(dest):
	var first = C.int_to_cell(grid[dest[0]][dest[1]])
	var partner = null
	for x in range(len(grid)):
		for y in range(len(grid[0])):
			var cand = Vector2i(x,y)
			var cand_cell = C.int_to_cell(grid[x][y])
			if cand_cell[0] == first[0] and cand != dest:
				partner = cand
				break
		if partner != null:
			break
	return partner
