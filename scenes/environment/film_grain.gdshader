shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D final_frame : hint_screen_texture, filter_nearest, repeat_disable;
uniform float grain_strength : hint_range(0.0, 0.2, 0.005) = 0.08;
uniform float grain_size_px : hint_range(1.0, 4.0, 0.1) = 1.5;
uniform float grain_fps : hint_range(1.0, 60.0, 1.0) = 24.0;

float grain_hash(vec2 cell, float frame) {
	vec3 p = fract(vec3(cell, frame) * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

void fragment() {
	vec4 source = texture(final_frame, SCREEN_UV);
	vec2 grain_position = FRAGCOORD.xy / grain_size_px;
	vec2 cell = floor(grain_position);
	vec2 weight = fract(grain_position);
	float frame = floor(TIME * grain_fps);
	float top = mix(grain_hash(cell, frame), grain_hash(cell + vec2(1.0, 0.0), frame), weight.x);
	float bottom = mix(grain_hash(cell + vec2(0.0, 1.0), frame), grain_hash(cell + vec2(1.0), frame), weight.x);
	float grain = mix(top, bottom, weight.y) - 0.5;

	// Keep the grain strongest in midtones and preserve fades to black.
	float luma = clamp(dot(source.rgb, vec3(0.2126, 0.7152, 0.0722)), 0.0, 1.0);
	float tonal_weight = 4.0 * luma * (1.0 - luma);
	COLOR = vec4(source.rgb + vec3(grain * grain_strength * tonal_weight), source.a);
}
