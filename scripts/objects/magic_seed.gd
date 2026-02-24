extends Area2D

const VINE_PLATFORM = preload("res://scenes/objects/VinePlatform.tscn")
var has_grown: bool = false

func grow_vine() -> void:
	if not has_grown:
		has_grown = true
		var vine = VINE_PLATFORM.instantiate()
		vine.position = position + Vector2(0, -64)
		get_parent().add_child(vine)
		hide()
