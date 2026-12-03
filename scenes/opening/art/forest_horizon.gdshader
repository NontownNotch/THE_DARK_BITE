shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform vec4 haze : source_color = vec4(0.23, 0.32, 0.34, 1.0);
uniform vec4 dusk : source_color = vec4(0.12, 0.20, 0.25, 1.0);
uniform vec4 rim : source_color = vec4(0.46, 0.40, 0.34, 1.0);

void fragment() {
	float height = 1.0 - UV.y;
	float off_center = (UV.x - 0.505) / 0.075;
	float off_horizon = (height - 0.32) / 0.12;
	float gap = exp(-off_center * off_center);
	float band = exp(-off_horizon * off_horizon);
	vec3 air = mix(haze.rgb, dusk.rgb, smoothstep(0.25, 0.86, height));
	ALBEDO = mix(air, rim.rgb, 0.68 * gap * band);
	vec2 border = min(UV, vec2(1.0) - UV);
	ALPHA = smoothstep(0.0, 0.20, border.x) * smoothstep(0.0, 0.27, border.y);
}
