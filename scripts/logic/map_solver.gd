class_name MapSolver

static func solve_map_data(init_grid, start_items):
	var queue = []
	var win_actions = null
	var hash_dict = {}

	var init_pos = Vector2i(-1,-1)
	for x in range(len(init_grid)):
		for y in range(len(init_grid[0])):
			if init_grid[x][y] in [C.Cell.Mush, C.Cell.MushWater]:
				init_pos = Vector2i(x,y)
	
	var init_pos_dict = {init_pos: true}
	var init_state = MSState.new(init_grid, init_pos_dict, start_items, [])
	_flood_fill(init_state, init_pos)
	queue.push_back(init_state)
	#print(init_state)
	hash_dict[queue[0].hash_code()] = true
	var search_lim = 500000
	var update_freq = int(search_lim / 100)
	# TODO: Consider double-search backward from exit
	while not queue.is_empty() and win_actions == null and search_lim > 0:
		search_lim -= 1
		if search_lim % update_freq == 0:
			print(search_lim)
		var cur = queue.pop_front()
		#print(cur)
		var next_states = _calculate_next_states(cur)
		for next_state in next_states:
			if next_state.door_found:
				win_actions = next_state.action_stack
				break
			var next_code = next_state.hash_code()
			if next_code not in hash_dict:
				queue.push_back(next_state)
				hash_dict[next_code] = true

	if search_lim == 0:
		print("EXHAUSTED SEARCH")
	return win_actions

static func fill_action_path(grid, action):
	var dir_path = []
	
	var cur_queue = [[action[0], []]]
	var visited = {action[0] : true}
	var found_path = null
	while !cur_queue.is_empty():
		var cur = cur_queue.pop_front()
		if cur[0] == action[1]:
			found_path = cur[1]
			break
		for dir in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
			var new = cur[0] + dir
			if new in visited or not _in_bounds(new, grid):
				continue
			visited[new] = true
			if grid[new[0]][new[1]] == C.Cell.Empty:
				cur_queue.push_back([new, cur[1] + [dir]])
	dir_path.append_array(found_path)
	dir_path.push_back(action[2])

	return dir_path

static func _calculate_next_states(state):
	var next_states = []
	for action in state.next_actions:
		var nav_state = MapNav.next_state(state.grid, state.items, action[2], action[1] + action[2])
		if nav_state.is_lost:
			continue

		var new_grid = state.grid.duplicate(true)
		var new_pos = state.pos.duplicate(true)
		MapNav.update_grid(new_grid, new_pos, nav_state, action[1])
		nav_state.item_delta.add(state.items)
		var action_stack = state.action_stack + [action]

		var new_state = MSState.new(new_grid, new_pos, nav_state.item_delta, action_stack, nav_state.is_won)

		var init_pos = nav_state.new_player_coords if nav_state.new_player_coords != null else action[1]
		_flood_fill(new_state, init_pos)

		next_states.append(new_state)
	
	return next_states

static func _flood_fill(state, origin):
	var is_water = state.grid[origin[0]][origin[1]] == C.Cell.MushWater
	
	# TODO: Maybe these can be merged?
	for p in state.pos:
		if state.grid[p[0]][p[1]] == C.Cell.MushWater:
			state.grid[p[0]][p[1]] = C.Cell.Water
		else:
			state.grid[p[0]][p[1]] = C.Cell.Empty
	state.pos.clear()

	# TODO: More efficient water traversal (goal-oriented)
	if is_water:
		state.grid[origin[0]][origin[1]] = C.Cell.MushWater
		state.pos[origin] = true
		for dir in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
			var new = origin + dir
			if not _in_bounds(new, state.grid):
				continue
			var next_state = MapNav.next_state(state.grid, state.items, dir, new)
			if next_state.is_player_removed:
				state.next_actions.push_back([origin, origin, dir])
		return

	var queue = [origin]
	var fill = {origin: true}
	var action_dests = {}
	var item_delta = ItemState.new()

	while not queue.is_empty():
		var cur = queue.pop_front()
		for dir in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
			var new = cur + dir
			if new in fill or not _in_bounds(new, state.grid):
				continue
			
			match state.grid[new[0]][new[1]]:
				C.Cell.Empty:
					pass
				# TODO: Could we grab the pickups in a smarter order?
				C.Cell.Key:
					state.action_stack.push_back([origin, cur, dir])
					origin = cur + dir
					item_delta.keys += 1
				C.Cell.Dollar:
					state.action_stack.push_back([origin, cur, dir])
					origin = cur + dir
					item_delta.dollars += 1
				C.Cell.Cement:
					state.action_stack.push_back([origin, cur, dir])
					origin = cur + dir
					item_delta.cements += 1
				C.Cell.Air:
					state.action_stack.push_back([origin, cur, dir])
					origin = cur + dir
					item_delta.airs += 3
				C.Cell.Brick, C.Cell.Steel:
					continue
				_:
					if new not in action_dests:
						action_dests[new] = []
						action_dests[new].push_back([cur, dir])
					elif state.grid[new[0]][new[1]] in [C.Cell.Jelly, C.Cell.Gun]:
						action_dests[new].push_back([cur, dir])
					continue
			
			fill[new] = true
			queue.push_back(new)

	state.items.add(item_delta)

	# TODO: More efficient water traversal
	# TODO: Skip deadend pickup users (against corner or wall)
	for action_dest in action_dests:
		for action in action_dests[action_dest]:
			var cur = action[0]
			var dir = action[1]
			var next_state = MapNav.next_state(state.grid, state.items, dir, action_dest)
			if next_state.is_player_removed:
				state.next_actions.push_back([origin, cur, dir])

	for f in fill.keys():
		state.grid[f[0]][f[1]] = C.Cell.Mush
		state.pos[f] = true

static func _in_bounds(dest, grid):
	return dest[0] >= 0 and dest[0] < len(grid) and dest[1] >= 0 and dest[1] < len(grid[0])
