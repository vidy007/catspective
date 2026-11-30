extends Camera3D

@export var snap_enabled := true
@export var display_node: Control
var _prev_basis: Basis = Basis.IDENTITY
var _base_display_pos: Vector2 = Vector2.ZERO

func _ready() -> void:
	process_priority = 100
	_prev_basis = global_basis.orthonormalized()
	if display_node != null:
		_base_display_pos = display_node.position

func _process(delta: float) -> void:
	if not snap_enabled or projection != PROJECTION_ORTHOGONAL:
		_reset_offsets()
		return
	_snap_to_texel_grid()
		
func _reset_offsets() -> void:
	h_offset = 0.0
	v_offset = 0.0
	if display_node != null:
		display_node.position = _base_display_pos

func _snap_to_texel_grid() -> void:
	var vp := get_viewport()
	if vp == null:
		return
		
	var vp_size := vp.get_visible_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
		
	var current_basis := global_basis.orthonormalized()
	
	if not current_basis.is_equal_approx(_prev_basis):
		_prev_basis = current_basis
		_reset_offsets()
		return
		
	var texel_size: float
	texel_size = size / vp_size.y
		
	if texel_size <= 0.0:
		return
		
	var local_pos := current_basis.inverse() * global_position
	var snapped_x := snappedf(local_pos.x, texel_size)
	var snapped_y := snappedf(local_pos.y, texel_size)
	
	h_offset = snapped_x - local_pos.x
	v_offset = snapped_y - local_pos.y

	if display_node != null:
		var texel_error := Vector2(h_offset, -v_offset) / texel_size
		var display_scale := display_node.size / vp_size
		display_node.position = _base_display_pos + texel_error * display_scale
