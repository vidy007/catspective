extends Node

var body
@export var speed := 3
@export var player: CharacterBody3D
@export var parent_sprites: AnimatedSprite3D
var momentum_speed
var steer_base := 40
var steer_min := 8
var brake := 60
var target
var step
var ref_speed := 17

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	body = get_parent()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func steer(delta: float) -> void:
	momentum_speed = player.momentum_speed
	var input_x := Input.get_axis("move_left","move_right")
	var input := Vector2(input_x, 0.0).limit_length(1.0)
	var horizontal := Vector2(body.velocity.x, 0)
	if input == Vector2.ZERO: 
		target = Vector2.ZERO
		step = brake
	else:
		target = input * momentum_speed
		var t = clamp((momentum_speed - speed) / (ref_speed - speed), 0, 1)
		step = lerp(steer_base, steer_min, t)
	horizontal = horizontal.move_toward(target, step * delta)
	#var dir = yaw_pivot.global_transform.basis.x * input_x \
		#+ yaw_pivot.global_transform.basis.z * input_z
	#dir = dir.normalized()
	#body.velocity.x = dir.x * momentum_speed
	#body.velocity.z = dir.z * momentum_speed
	body.velocity.x = horizontal.x
	#body.velocity.x = Input.get_axis("move_left","move_right") * momentum_speed
	body.update_facing(body.velocity.x / momentum_speed, 0)
	body.velocity.z = 0
	body.global_position.z = player.lane_width * roundf(body.global_position.z / player.lane_width)
