extends Node

@export var player: CharacterBody3D
@export var camera_rig: CumeraRig
var flat_platform_collision
var camera_yawn
var is_3d
var is_transitioning #basically the prequel to input_locked (why? idk)

func _ready() -> void:
	is_3d = false
	is_transitioning = false
	camera_yawn = camera_rig.yawn

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("dimension_shift"):
		if is_3d:
			camera_rig.enter_2d()
			is_3d = false
			player.activate_2d()
			for collision in flat_platform_collision:
				collision.set_deferred("disabled", false)
		else: 
			camera_rig.enter_3d()
			is_3d = true
			player.activate_3d()
			for collision in flat_platform_collision:
				collision.set_deferred("disabled", true)


func twod_reset() -> void:
	camera_rig.enter_2d()
	is_3d = false
	player.activate_2d()
	for collision in flat_platform_collision:
		if not is_transitioning: collision.set_deferred("disabled", false)
