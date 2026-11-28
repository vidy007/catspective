extends Area3D

signal finished

var _done := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _done or not body.is_in_group("player"):
		return
	_done = true
	finished.emit()
	queue_free()

func reset() -> void:
	_done = false
