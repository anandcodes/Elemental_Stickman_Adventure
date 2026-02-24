extends CanvasLayer

func _ready() -> void:
	# Keep touchscreen controls hidden on standard desktop builds unless running on a mobile OS/HTML
	if not OS.has_feature("mobile") and not OS.has_feature("web"):
		hide()
