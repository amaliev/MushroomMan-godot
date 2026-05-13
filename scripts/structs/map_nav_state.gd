class_name MapNavState

var is_player_removed = false
var new_player_coords = null
var new_jelly_coords = null
var destroyed_coords : Array[Vector2i] = []
var item_delta : ItemState = ItemState.new()
var is_won = false
var is_lost = false

func _to_string():
	var format = "is_player_removed: %s\n" \
		+ "new_player_coords: %s\n" \
		+ "new_jelly_coords: %s\n" \
		+ "destroyed_coords: %s\n" \
		+ "item_delta: %s\n" \
		+ "is_won: %s\n" \
		+ "is_lost: %s\n"
	return format % [
			is_player_removed, new_player_coords, new_jelly_coords,
			destroyed_coords, item_delta, is_won, is_lost]
