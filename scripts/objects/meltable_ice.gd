extends StaticBody2D

func melt() -> void:
	# Destroy the ice when touched by fire
	queue_free()
