class_name MSState

var grid = []
var pos = {}
var items : ItemState
var door_found = false

var action_stack = []
var next_actions = []

func _init(g, p, i, s, d=false):
	grid = g
	pos = p
	items = i
	action_stack = s
	door_found = d

# TODO: Hash to grid, but map to items to choose "more items" states
func hash_code():
	return str(grid) + str(items)

func _to_string():
	var format = "grid: %s\n" \
		+ "pos (%d): %s\n" \
		+ "items: %s\n" \
		+ "action_stack: %s\n" \
		+ "door_found: %s\n" \
		+ "next_actions: %s\n"
	return format % [grid, len(pos), pos, items, action_stack, door_found, next_actions]
