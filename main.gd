extends Node

@export var levels: Array[PackedScene] = []
var finish
var index

signal next_level
signal block_player
signal unblock_player

func _ready() -> void:
	var level_container: Node3D = $Level
	var player: CharacterBody3D = $Player
	if levels.is_empty():
		push_warning("no levels?")
		return
	index = 0
	load_level(index)
	$HUD/Finish/Gray/CenterContainer/VBoxContainer/Button.pressed.connect(_on_restart)

var current_level: Node3D = null
var current_level_index := -1

func load_level(index: int) -> void:
	if index < 0 or index >= levels.size():
		push_warning("invalid level index %d" % index)
		return

	if current_level != null:
		current_level.queue_free()
		$Level.remove_child(current_level)
		current_level = null

	current_level_index = index
	current_level = levels[index].instantiate()
	$Level.add_child(current_level)
	finish = current_level.get_node("Finish")
	finish.finished.connect(_on_finished)
	$ModeManager.flat_platform_collision = get_tree().get_nodes_in_group("flat_platform")
	_place_player_at_spawn()

func _place_player_at_spawn() -> void:
	var spawn := current_level.get_node_or_null("Markers/SpawnPoint") as Marker3D
	if spawn == null:
		push_warning("me no found spavn point in %d bradar" % current_level_index)
		return

	$Player.global_position = spawn.global_position
	$Player.velocity = Vector3.ZERO

func _process(_delta: float) -> void:
	if Input.is_action_pressed("restart"):
		_on_restart()

func _on_finished() -> void:
	#$HUD/Finish.show()
	transit()
	$Player.global_position = finish.global_position
	block_player.emit()
	
func _on_restart() -> void:
	$HUD/Finish.hide()
	$Player.respawn()       
	#$Finish.reset()
	$ModeManager.twod_reset()


func _on_button_pressed() -> void:
	$HUD/Finish.hide()
	$Player.respawn()       
	#$Finish.reset()
	$ModeManager.twod_reset()

func transit() -> void:
	next_level.emit()
	if index < 4:
		index += 1
		await get_tree().create_timer(2.2).timeout
		$ModeManager.is_transitioning = true
		$ModeManager.twod_reset()
		load_level(index)
		unblock_player.emit()

#func _on_сumera_rig_done() -> void:
	
