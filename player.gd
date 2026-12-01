extends CharacterBody3D

const lane_width := 1
const max_fall_speed := 8
@export var jump_velocity := 5
var controller2d
var controller3d
var active_controller
var spawn_point := Vector3.ZERO
@export var sprite: AnimatedSprite3D
@export var facing_point: Marker3D
@export var bgm: AudioStreamPlayer
var charge_active
var momentum_speed
var decay := 4
var last_vspeed
var blocked := false
var jump_sfx: AudioStreamPlayer

func _ready() -> void:
	controller2d = get_node("Controller2D")
	controller3d = get_node("Controller3D")
	active_controller = controller2d
	jump_sfx = $JumpSFX
	spawn_point = global_position
	sprite.play("idle")
	charge_active = true
	momentum_speed = active_controller.speed
	
func jump():
	if charge_active == false:
		jump_sfx.pitch_scale = randf_range(1.12,1.18)
	else:
		jump_sfx.pitch_scale = randf_range(0.95,1.05)
	jump_sfx.playing = true

func _physics_process(delta: float) -> void:
	if blocked: pass
	else:
		active_controller.steer(delta)
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = jump_velocity
			jump()
		if not is_on_floor():
			if Input.is_action_just_pressed("jump") and charge_active:
				velocity.y = jump_velocity
				charge_active = false
				jump()
			velocity += get_gravity() * delta * 1.5
			velocity.y = maxf(velocity.y, -max_fall_speed)
		if is_on_floor() and last_vspeed >= max_fall_speed*0.75:
			if Vector2(velocity.x, velocity.z).length() == active_controller.speed:
				momentum_speed += 5
				bgm.pitch_scale += 0.2
			elif Vector2(velocity.x, velocity.z).length() >= active_controller.speed*1.3:
				momentum_speed += 3
				bgm.pitch_scale += 0.1
			#print("bonus!")
			#print(momentum_speed)
		if is_on_floor() and Vector2(velocity.x, velocity.z).length() != 0:
			if momentum_speed > active_controller.speed:
				momentum_speed = move_toward(momentum_speed, active_controller.speed, decay * delta)
			if bgm.pitch_scale > 1.0: bgm.pitch_scale -= 0.01
			if velocity.x == 0 and velocity.z != 0 and facing_point.position.x == -1.0:
				sprite.play("run_topright")
			elif velocity.x == 0 and velocity.z != 0 and facing_point.position.x == 1.0:
				sprite.flip_h = true
				sprite.play("run_bottomleft")
			else: sprite.play("run")
			charge_active = true
		elif is_on_floor() and Vector2(velocity.x, velocity.z).length() == 0:
			momentum_speed = active_controller.speed
			sprite.play("idle")
			charge_active = true
		if is_on_wall(): momentum_speed = active_controller.speed
		last_vspeed = Vector2(velocity.y, 0).length()
		move_and_slide()
		if not is_on_floor():
			#if velocity.y > 0.0:
			if facing_point.position.x == 1.0: 
				sprite.flip_h = true
			else: sprite.flip_h = false
			sprite.play("jump")
			#else:
				#sprite.play("fall")
func update_facing(input_x: float, input_z: float) -> void:
	if input_x < 0.0 or input_z < 0.0:
		facing_point.position.x = -1.0
	if input_x > 0.0 or input_z > 0.0:
		facing_point.position.x = 1.0
	if input_x > 0 and input_z < 0:
		facing_point.position.x = 1.0
	if input_x < 0 and input_z > 0:
		facing_point.position.x = -1.0
	sprite.flip_h = facing_point.position.x < 0.0
	
func activate_3d():
	active_controller = controller3d
func activate_2d():
	active_controller = controller2d
	
func _on_block_player() -> void:
	blocked = true
func _on_unblock_player() -> void:
	blocked = false
	
func respawn() -> void:
	global_position = spawn_point
	velocity = Vector3.ZERO 


func _on_main_block_player() -> void:
	blocked = true


func _on_main_unblock_player() -> void:
	blocked = false
