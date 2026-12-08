shader_type spatial;
render_mode diffuse_lambert_wrap;

#include "res://scenes/environment/valley_wind.gdshaderinc"

uniform sampler2D bark_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bark_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bark_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 dry_bark : source_color = vec4(0.78, 0.79, 0.70, 1.0);
uniform vec4 wet_bark : source_color = vec4(0.25, 0.30, 0.27, 1.0);
uniform float waterline_y = 0.0;
uniform bool whitewood = true;
uniform float crevice_strength = 1.0;
uniform bool hanging_vines = false;

varying vec3 bark_position;

void vertex() {
	bark_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (wind_exposure > 0.0) {
		float branch = smoothstep(1.0, 12.0, VERTEX.y);
		float vine_tip = hanging_vines ? UV2.x : 0.0;
		VERTEX += wind_displacement(VERTEX, MODEL_MATRIX, branch, vine_tip, 0.28, 1.12, 0.0);
	}
}

void fragment() {
	// Live wood tubes unwrap across their diameter and along each branch axis.
	// Break up the scan with finer longitudinal grain while retaining the original log UVs.
	vec2 grain_uv = UV * vec2(3.7, 1.31) + vec2(0.37, 0.14);
	vec3 scan = texture(bark_color, UV).rgb;
	vec3 arm = texture(bark_arm, UV).rgb;
	vec3 bark_n = texture(bark_normal, UV).xyz;
	if (!whitewood) {
		vec3 grain = texture(bark_color, grain_uv).rgb;
		scan *= 0.76 + 0.60 * dot(grain, vec3(0.34, 0.38, 0.28));
		bark_n = mix(bark_n, texture(bark_normal, grain_uv).xyz, 0.44);
	}
	float height = bark_position.y - waterline_y;
	float high_mark = 0.37 + 0.048 * sin(bark_position.x * 0.73 + bark_position.z * 0.58);
	float dry = smoothstep(-0.025, high_mark + 0.18, height + (arm.r - 0.65) * 0.14);
	float stain = 1.0 - smoothstep(0.044, 0.112, abs(height - high_mark));
	vec3 upper = whitewood
		? mix(scan, dry_bark.rgb * (0.52 + dot(scan, vec3(0.29))), 0.65)
		: scan * COLOR.rgb;
	ALBEDO = mix(upper * 0.51 + wet_bark.rgb * 0.14, upper, dry) * (1.0 - stain * 0.20);
	float exposure = pow(max(arm.r, 0.015), crevice_strength);
	EMISSION = ALBEDO * exposure * (whitewood ? 0.15 : 0.10);
	AO = exposure;
	ROUGHNESS = mix(0.45, 0.74, dry) * mix(0.87, 1.0, arm.g);
	SPECULAR = mix(0.34, 0.24, dry);
	NORMAL_MAP = bark_n;
	NORMAL_MAP_DEPTH = 0.70;
}
