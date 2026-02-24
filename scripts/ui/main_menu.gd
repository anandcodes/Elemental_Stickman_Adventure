extends Control

func _ready() -> void:
	$VBoxContainer/StartButton.pressed.connect(_on_start_pressed)
	$VBoxContainer/LevelSelectButton.pressed.connect(_on_level_select_pressed)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit_pressed)

func _on_start_pressed() -> void:
	GameManager.current_level = 0 # Reset level
	GameManager.load_next_level() # Will load Level 1

func _on_level_select_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/LevelSelect.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
