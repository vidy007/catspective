extends CharacterBody3D

func _ready() -> void:
	await get_tree().create_timer(2).timeout
	velocity.x = 1.5
	await get_tree().create_timer(2).timeout
	velocity.x = 0
	await get_tree().create_timer(3).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	move_and_slide()
