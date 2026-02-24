extends AudioStreamPlayer

func _ready() -> void:
	# Keep music playing globally across scenes
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# If we have an audio stream, start playing
	if stream != null:
		play()
