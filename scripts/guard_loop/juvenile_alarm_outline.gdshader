shader_type canvas_item;
render_mode unshaded;

uniform vec4 outline_color : source_color = vec4(1.0, 0.42, 0.08, 1.0);
uniform float width_px = 2.0;

void fragment() {
	vec2 step_uv = TEXTURE_PIXEL_SIZE * width_px;
	float center = texture(TEXTURE, UV).a;
	float neighbor = max(
		max(texture(TEXTURE, UV + vec2(step_uv.x, 0.0)).a,
			texture(TEXTURE, UV - vec2(step_uv.x, 0.0)).a),
		max(texture(TEXTURE, UV + vec2(0.0, step_uv.y)).a,
			texture(TEXTURE, UV - vec2(0.0, step_uv.y)).a));
	COLOR = vec4(outline_color.rgb, outline_color.a * max(0.0, neighbor - center));
}
