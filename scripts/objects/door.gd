extends StaticBody2D

@onready var collision = $CollisionShape2D
@onready var color_rect = $ColorRect
@export var is_open_by_default: bool = false

func _ready() -> void:
	if is_open_by_default:
		open_door()
	else:
		close_door()

func open_door() -> void:
	# Hide visually and disable collision so player can pass
	collision.set_deferred("disabled", true)
	color_rect.hide()

func close_door() -> void:
	collision.set_deferred("disabled", false)
	color_rect.show()
