extends Node3D
class_name CumeraRig
@export var follow: Node3D
@export var transition_time = 0.3
var yawn
var pitch
var tween: Tween
var window = 1
var target_y
var target_z
var follow_ground = 7
var follow_air = 5
var speed
var is_next_level = false
@export var camera: Camera3D

func _ready() -> void:
	yawn = $CameraYawn
	pitch = $CameraYawn/CamepaPitch
	process_physics_priority = 50
signal done

#func transit_next_level(delta: float) -> void:
	#position.y = move_toward(position.y, position.y + 3, 0.5)
	#position = Vector3(follow.position.x, position.y, position.z)
	#await get_tree().create_timer(2.2).timeout
	#is_next_level = false
	#done.emit()
	
func _physics_process(delta: float) -> void:
	if is_next_level: pass
	var dy = follow.global_position.y - position.y
	var dz = follow.global_position.z - position.z
	
	if abs(dy) > window:
		target_y = follow.position.y - sign(dy) * window
	else:
		target_y = position.y
	if abs(dz) > window:
		target_z = follow.position.z - sign(dz) * window
	else:
		target_z = position.z
	if follow.is_on_floor():
		speed = follow_ground
	else:
		speed = follow_air
	position.y = lerp(position.y, target_y, 1 - exp(-speed * delta))
	position.z = lerp(position.z, target_z, 1 - exp(-speed * delta))
	
	position = Vector3(follow.position.x, position.y, position.z)

func enter_3d():
	if tween: tween.kill
	tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)
	tween.tween_property($CameraYawn, "rotation:y", deg_to_rad(-26.565), transition_time)
	tween.tween_property($CameraYawn/CamepaPitch, "rotation:x", deg_to_rad(-30), transition_time)
	camera.position.z = 10.5
	await tween.finished
	
func enter_2d():
	if tween: tween.kill
	tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)
	tween.tween_property($CameraYawn, "rotation:y", 0, transition_time)
	tween.tween_property($CameraYawn/CamepaPitch, "rotation:x", 0, transition_time-0.1)
	camera.position.z = 4
	await tween.finished


func _on_main_next_level() -> void:
	is_next_level = true
