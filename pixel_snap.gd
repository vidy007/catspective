extends Node3D

@export var enabled: bool = true
var sprite: AnimatedSprite3D
var beauty: Node3D
var rest_position: Vector3
var warned_frac_scale := false

func _ready() -> void:
	sprite = $AnimatedSprite3D
	beauty = get_parent() as Node3D
	rest_position = position
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	RenderingServer.frame_pre_draw.connect(_snap_before_draw)
	process_priority = 200

func _exit_tree() -> void:
	if RenderingServer.frame_pre_draw.is_connected(_snap_before_draw): 
		RenderingServer.frame_pre_draw.disconnect(_snap_before_draw)
		
func _snap_before_draw() -> void:
	if not enabled:
		if position != rest_position: 
			position = rest_position
			sprite.force_update_transform()
		return

	var viewport: Viewport = get_viewport()
	var camera: Camera3D = viewport.get_camera_3d()
	var frames: SpriteFrames = sprite.sprite_frames
	
	var texture: Texture2D = frames.get_frame_texture(sprite.animation, sprite.frame)
	if texture == null: return
	
	var viewport_size: Vector2 = viewport.get_visible_rect().size
	var axis_pixels: float = viewport_size.y
	if axis_pixels <= 0 or camera.size <= 0: return
	
	if sprite.frame >= frames.get_frame_count(sprite.animation):
		return
	var world_per_pixel: float = camera.size / axis_pixels
	var pixels_per_texel := sprite.pixel_size / world_per_pixel
	var int_scale: float = roundf(pixels_per_texel)
	if not warned_frac_scale and (int_scale < 1 or absf(pixels_per_texel - int_scale) > 0.001):
		push_warning("snap: %.4f px per texel, size for 1x: %.6f, size for 2x: %.6f" % [pixels_per_texel, world_per_pixel, 2.0 * world_per_pixel])
		warned_frac_scale = true
	var base_center: Vector3 = beauty.to_global(rest_position + sprite.position)
	var screen_center: Vector2 = camera.unproject_position(base_center)
	
	var half_frame_px: Vector2 = texture.get_size() * pixels_per_texel * 0.5
	var corner_px: Vector2 = screen_center - half_frame_px
	var delta_px: Vector2 = corner_px.round() - corner_px
	
	var camera_basis: Basis = camera.get_camera_transform().basis
	var delta_world: Vector3 = (camera_basis.x * delta_px.x - camera_basis.y * delta_px.y) * world_per_pixel
	
	global_position = beauty.to_global(rest_position) + delta_world
	sprite.force_update_transform()

func _process(delta: float) -> void:
	pass
