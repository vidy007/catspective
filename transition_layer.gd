extends CanvasLayer
var rect: ColorRect
var mat: ShaderMaterial
var _tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rect = $ColorRect
	mat = rect.material as ShaderMaterial
	mat.set_shader_parameter("progress", 0.0)
	rect.visible = false
	
func close(center_uv: Vector2 = Vector2(0.5,0.5),duration := 0.4):
	_kill_tween()
	rect.visible = true
	mat.set_shader_parameter("center", center_uv)
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(mat, "shader_parameter/progress", 1.0, duration)
	await _tween.finished
	
func open(center_uv: Vector2 = Vector2(0.5,0.5), duration := 0.4):
	_kill_tween()
	rect.visible = true
	mat.set_shader_parameter("center", center_uv)
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.tween_property(mat, "shader_parameter/progress", 0.0, duration)
	await _tween.finished
	rect.visible = false
	
func _kill_tween():
	if _tween and _tween.is_running():
		_tween.kill()

func _process(delta: float) -> void:
	pass
