shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never;

uniform vec4 river_tint : source_color = vec4(0.2353, 0.5725, 0.6275, 0.34);
uniform vec4 shallows_tint : source_color = vec4(0.19, 0.30, 0.27, 1.0);
uniform vec4 deep_tint : source_color = vec4(0.028, 0.11, 0.136, 1.0);
uniform vec4 sky_glint : source_color = vec4(0.48, 0.62, 0.68, 1.0);
uniform vec4 amber : source_color = vec4(0.58, 0.38, 0.20, 1.0);
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec2 ripple_fade_z = vec2(31.0, 43.0);
uniform vec2 drift = vec2(0.07, -0.15);
uniform vec2 dusk_position = vec2(0.0, -24.0);
uniform vec2 dusk_axis = vec2(0.0, -1.0);

varying vec3 surface_position;

void vertex() {
	surface_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = surface_position.xz + TIME * drift;
	float curl = sin(p.x * 1.1 + p.y * 1.43) * 1.45 + sin(p.x * 0.87 - p.y * 0.64);
	curl += 2.1 * sin(p.x * 0.44 - p.y * 0.38 + sin(p.y * 1.06));
	float wave = sin(dot(p, vec2(3.6, 9.8)) + curl);
	float cross_wave = sin(dot(p, vec2(-5.2, 12.3)) - curl * 1.5);
	float fine_wave = sin(dot(p, vec2(7.6, 24.4)) + 1.6 * wave);
	vec3 slope = normalize(vec3(0.025 * wave - 0.014 * cross_wave, 1.0,
		0.036 * wave + 0.023 * cross_wave + 0.012 * fine_wave));
	vec3 eye = normalize(CAMERA_POSITION_WORLD - surface_position);
	float fresnel = pow(1.0 - clamp(dot(eye, slope), 0.0, 1.0), 3.6);
	vec3 half_angle = normalize(eye + normalize(vec3(-0.18, 0.38, -0.91)));
	float streak = pow(max(dot(slope, half_angle), 0.0), 164.0);
	float broken = smoothstep(-0.28, 0.85, sin(p.x * 1.35 - p.y * 0.79) + cross_wave * 0.64);
	float glint = streak * broken * 0.76;
	float zone = 1.0 - smoothstep(ripple_fade_z.x, ripple_fade_z.y, surface_position.z);
	float raw_depth = texture(scene_depth, SCREEN_UV).x;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(SCREEN_UV, raw_depth) * 2.0 - 1.0;
	#else
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, raw_depth);
	#endif
	vec4 below = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	float column = raw_depth > 0.0001 ? max(0.0, surface_position.y - below.y / below.w) : 3.0;
	float deep = smoothstep(0.12, 1.24, column);
	vec3 blue = mix(shallows_tint.rgb, deep_tint.rgb, deep) * (0.97 + 0.029 * wave);

	vec2 offset = surface_position.xz - dusk_position;
	float across = dot(offset, vec2(-dusk_axis.y, dusk_axis.x));
	float along = dot(offset, dusk_axis);
	float slot = exp(-0.105 * across * across - 0.0022 * along * along);
	float facing = max(dot(-eye.xz, dusk_axis), 0.0);
	float reflected = slot * facing * (0.16 + 0.84 * glint);
	blue = mix(blue, sky_glint.rgb, 0.49 * fresnel + 0.18 * glint);
	blue = mix(blue, amber.rgb, reflected * 0.57);
	ALBEDO = mix(river_tint.rgb, blue, zone);
	ALPHA = mix(river_tint.a, mix(0.12, 0.70, deep) + (1.0 - deep) * 0.25 * fresnel + 0.12 * glint, zone);
}
