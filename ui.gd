extends Control

@export_file("*.tscn") var main_scene_path: String = "res://main.tscn"
@export var fade_duration := 0.4

var start_button: TextureButton
var quit_button: TextureButton
var fade: ColorRect
var is_starting := false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	fade = $Fade
	fade.color = Color(0.0,0.0,0.0,0.0)
	start_button = $HBoxContainer/Start
	quit_button = $HBoxContainer/Quit
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	if OS.has_feature("web"):
		quit_button.visible = false

func _fade() -> void:
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, fade_duration)
	await tween.finished

func _on_start_pressed() -> void:
	await _fade()
	get_tree().call_deferred("change_scene_to_file", main_scene_path)

func _on_quit_pressed() -> void:
	await _fade()
	get_tree().quit()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
