class_name ItemState

var keys : int = 0
var dollars : int = 0
var cements : int = 0
var airs : int = 0


func clear():
	keys = 0
	dollars = 0
	cements = 0
	airs = 0

func duplicate():
	var new_state = ItemState.new()
	new_state.keys = keys
	new_state.dollars = dollars
	new_state.cements = cements
	new_state.airs = airs
	return new_state

func add(second):
	keys += second.keys
	dollars += second.dollars
	cements += second.cements
	airs += second.airs

func _to_string():
	var format = "keys: %d, dollars: %d, cements: %d, airs: %d"
	return format % [keys, dollars, cements, airs]
