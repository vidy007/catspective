extends Control

@export_file("*.tscn") var next_scene_path: String = "res://presentation.tscn"

func _ready() -> void:
	$AnimatedSprite2D.animation_finished.connect(func() -> void: get_tree().change_scene_to_file(next_scene_path))
