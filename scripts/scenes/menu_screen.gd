extends ColorRect

var level_selected = 1

func _on_new_game_pressed() -> void:
	start_level(1)

func _on_continue_game_pressed() -> void:
	start_level(SaveManager.max_level_reached)

func _on_level_select_pressed() -> void:
	$LevelSelectPanel.show()
	# TODO: Revert after testing
	#$LevelSelectPanel/GridContainer/SpinBox.max_value = SaveManager.max_level_reached
	$LevelSelectPanel/GridContainer/SpinBox.max_value = 185

# TODO: Add How to Play
# TODO: Add Level Editor
# TODO: Add Credits

func _on_spin_box_value_changed(value: float) -> void:
	level_selected = value

func _on_enter_pressed() -> void:
	start_level(int(level_selected))

func start_level(level):
	GameState.level = level
	call_deferred("go_to_game_screen")

func go_to_game_screen():
	get_tree().change_scene_to_file("res://game_screen.tscn")
