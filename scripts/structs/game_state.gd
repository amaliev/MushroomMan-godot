extends Node

var level : int = 0

var items : ItemState = ItemState.new()
var grid_stack : Array[Array] = []

func clear():
	items.clear()
	grid_stack.clear()
