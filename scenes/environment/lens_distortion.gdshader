shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D composited_frame : hint_screen_texture, filter_linear, repeat_disable;
uniform float strength;

void fragment() {
	vec2 viewport_size = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 centered = SCREEN_UV - vec2(0.5);
	vec2 offset_pixels = centered * viewport_size;
	float radius_squared = 4.0 * dot(offset_pixels, offset_pixels) / dot(viewport_size, viewport_size);
	// Match the pointer mapping and taper the crop to zero at the four corners.
	vec2 source_uv = SCREEN_UV + centered * (strength * (radius_squared - 1.0));
	COLOR = texture(composited_frame, source_uv);
}
