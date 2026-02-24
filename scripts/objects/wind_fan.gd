extends Area2D

func _physics_process(_delta: float) -> void:
	# Keep a constant upward force on matching bodies
	for body in get_overlapping_bodies():
		if body.has_method("_handle_element_input"): # Simple way to check if it's the player
			if body.get("current_element") == body.Element.WIND:
				body.velocity.y = -600
