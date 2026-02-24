extends Area2D

signal activated
signal deactivated

var objects_on_plate: int = 0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(_body: Node2D) -> void:
	objects_on_plate += 1
	if objects_on_plate == 1:
		# Visual feedback for pressing down
		$ColorRect.color = Color(0.4, 0.9, 0.4, 1.0)
		$ColorRect.position.y += 4
		activated.emit()

func _on_body_exited(_body: Node2D) -> void:
	objects_on_plate -= 1
	if objects_on_plate <= 0:
		objects_on_plate = 0
		# Visual feedback for releasing
		$ColorRect.color = Color(0.7, 0.7, 0.7, 1.0)
		$ColorRect.position.y -= 4
		deactivated.emit()
