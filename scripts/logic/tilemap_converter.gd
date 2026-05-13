@tool
class_name TilemapConverter

static func tilemap_to_json(tilemap):
	var used_rec = tilemap.get_used_rect()

	var grid = []
	for y in used_rec.size.y:
		var row = []
		for x in used_rec.size.x:
			var coords = Vector2i(used_rec.position.x + x, used_rec.position.y + y)
			var c_enum = C.ATLAS_TO_ENUM[tilemap.get_cell_atlas_coords(coords)]
			if c_enum in C.portal_cells:
				c_enum = C.portal_cell_to_int(c_enum, tilemap.get_cell_alternative_tile(coords))
			row.append(c_enum)
		# TODO: Maybe condense rows
		grid.append(row)

	return {
		"title": tilemap.title,
		"grid": grid,
	}

static func json_to_tilemap(level_data):
	var path = C.LEVEL_TILEMAP_TEMPLATE_FILE
	if not ResourceLoader.exists(path):
		return
	var packed = load(path) as PackedScene
	var tilemap = packed.instantiate()
	
	tilemap.title = level_data.title
	
	var int_grid = []
	for row in len(level_data.grid[0]):
		int_grid.append([])
	for y in len(level_data.grid):
		for x in len(level_data.grid[0]):
			var grid_cell = int(level_data.grid[y][x])
			int_grid[x].append(grid_cell)

			var cell = C.int_to_cell(grid_cell)
			var c_enum = cell[0]
			var alt_id = cell[1]
			tilemap.set_cell(Vector2i(x,y), 0, C.ATLAS_TO_ENUM.find_key(c_enum), alt_id)
	
	tilemap.grid = int_grid
	return tilemap

static func bin_data_to_json(text):
	var json_map = {}
	var lines = text.split("\n")
	var start = 2
	var level = 0
	#print(len(lines))
	while start < len(lines)-1:
		start += 1
		#print("new level:")
		#print(lines[start])
		level += 1
		var title = lines[start].strip_edges()
		var author = lines[start+1].strip_edges()
		var grid = []
		start += 2
		var row_length = -1
		while start < len(lines) and lines[start].strip_edges() != "":
			#print("new row:")
			#print(start)
			var row = lines[start].strip_edges(false, true)
			if level == 80:
				print(row)
			#print(len(row))
			var json_row = []
			var chindex = 0
			while chindex < len(row):
				var ch = row[chindex]
				#if level == 80:
					#print(ch)
					#print(chindex)
				match ch:
					" ":
						json_row.push_back(C.Cell.Empty)
					"s":
						json_row.push_back(C.Cell.Mush)
					"w":
						json_row.push_back(C.Cell.Brick)
					"i":
						json_row.push_back(C.Cell.Steel)
					"e":
						json_row.push_back(C.Cell.Exit)
					"k":
						json_row.push_back(C.Cell.Key)
					"l":
						json_row.push_back(C.Cell.Lock)
					"f":
						json_row.push_back(C.Cell.Dollar)
					"g":
						json_row.push_back(C.Cell.Guard)
					"c":
						json_row.push_back(C.Cell.Cement)
					"h":
						json_row.push_back(C.Cell.Hole)
					"o":
						json_row.push_back(C.Cell.Air)
					"~":
						json_row.push_back(C.Cell.Water)
					"j":
						json_row.push_back(C.Cell.Jelly)
					"b":
						json_row.push_back(C.Cell.Bomb)
					"n":
						json_row.push_back(C.Cell.Gun)
					"d":
						json_row.push_back(C.Cell.Tnt)
					"t":
						var color = int(row[chindex+1])
						var dir = int(row[chindex+2])
						match color:
							1:
								json_row.push_back(C.portal_cell_to_int(C.Cell.PortalPurple, dir))
							2:
								json_row.push_back(C.portal_cell_to_int(C.Cell.PortalRed, dir))
							3:
								json_row.push_back(C.portal_cell_to_int(C.Cell.PortalYellow, dir))
							4:
								json_row.push_back(C.portal_cell_to_int(C.Cell.PortalGreen, dir))
							5:
								json_row.push_back(C.portal_cell_to_int(C.Cell.PortalBlue, dir))
						chindex += 2
				chindex += 1
				#if level == 80:
					#print(json_row[-1])
			start += 1
			row_length = max(row_length, len(json_row))
			while len(json_row) < row_length:
				json_row.push_back(C.Cell.Empty)
			grid.push_back(json_row)
			if level == 80:
				print("row length:")
				print(len(json_row))
		json_map["%03d" % level] = {
			"title": title,
			"author": author,
			"grid": grid,
			#"random": "helloworld",
		}
		#print(json_map["%03d" % level])
	return json_map
