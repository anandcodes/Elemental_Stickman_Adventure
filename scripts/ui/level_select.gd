extends Control

func _ready() -> void:
	$BackButton.pressed.connect(_on_back_pressed)
	
	# Dynamically populate levels 1 to 10
	var grid = $GridContainer
	for i in range(1, 11):
		var btn = Button.new()
		btn.text = "Level " + str(i)
		btn.custom_minimum_size = Vector2(220, 100)
		btn.add_theme_font_size_override("font_size", 32)
		btn.pressed.connect(func(): _load_level(i))
		grid.add_child(btn)

func _load_level(level_num: int) -> void:
	GameManager.current_level = level_num - 1 # Since load_next increments by 1
	GameManager.load_next_level()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
