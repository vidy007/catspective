shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec2 center = vec2(0.5,0.5);

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 diff = UV - center;
	diff.x *= aspect;
	float dist = length(diff);
	
	float max_x = max(center.x, 1.0 - center.x) * aspect;
	float max_y = max(center.y, 1.0 - center.y);
	float max_r = length(vec2(max_x, max_y)) + 0.01;
	
	float radius = (1.0 - progress) * max_r;
	COLOR.a = step(radius, dist);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
