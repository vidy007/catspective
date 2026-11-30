extends CharacterBody3D

func _ready() -> void:
	await get_tree().create_timer(2).timeout
	$AnimatedSprite3D.play("run")
	velocity.x = 1.5
	await get_tree().create_timer(5).timeout
	velocity.x = 0
	$AnimatedSprite3D.play("idle")
	await get_tree().create_timer(0.5).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	move_and_slide()
