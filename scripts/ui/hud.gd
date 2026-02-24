extends CanvasLayer

@onready var icons = {
	0: $Control/ElementsContainer/IconNone,
	1: $Control/ElementsContainer/IconFire,
	2: $Control/ElementsContainer/IconWater,
	3: $Control/ElementsContainer/IconWind,
	4: $Control/ElementsContainer/IconEarth
}

func _ready() -> void:
	EventBus.element_changed.connect(_on_element_changed)
	_on_element_changed(0) # Initialize with NONE state

func _on_element_changed(new_element: int) -> void:
	# Reset all opacity to 0.2 (dim)
	for i in icons.keys():
		icons[i].color.a = 0.2
		
	# Highlight active element
	if icons.has(new_element):
		icons[new_element].color.a = 1.0
