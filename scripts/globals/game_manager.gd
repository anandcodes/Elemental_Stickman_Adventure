extends Node

var current_level: int = 1
var unlocked_elements: Array = []

func load_next_level() -> void:
	current_level += 1
	var next_level_path = "res://scenes/levels/Level%d.tscn" % current_level
	if ResourceLoader.exists(next_level_path):
		get_tree().change_scene_to_file(next_level_path)
	else:
		print("You beat all available levels! Returning to Main Menu.")
		# Fallback to main menu (to be created in Phase 5)
		if ResourceLoader.exists("res://scenes/ui/MainMenu.tscn"):
			get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
