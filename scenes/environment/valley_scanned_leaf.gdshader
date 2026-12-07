shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;

#include "res://scenes/environment/valley_wind.gdshaderinc"

uniform sampler2D leaf_color : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D leaf_opacity : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D leaf_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D leaf_arm : filter_linear_mipmap_anisotropic, repeat_disable;

void vertex() {
	float crown = smoothstep(1.0, 12.0, VERTEX.y);
	VERTEX += wind_displacement(VERTEX, MODEL_MATRIX, crown, crown, 0.035, 0.24, 0.0);
}

void fragment() {
	vec3 color = texture(leaf_color, UV).rgb;
	vec3 arm = texture(leaf_arm, UV).rgb;
	float aging = clamp(COLOR.g * 3.4, 0.0, 1.0);
	vec3 pigment = color * mix(vec3(0.57, 0.67, 0.59), vec3(1.0, 1.07, 0.97), aging);
	if (!FRONT_FACING) {
		pigment *= vec3(0.85, 0.96, 1.03);
	}

	ALPHA = texture(leaf_opacity, UV).r;
	ALPHA_SCISSOR_THRESHOLD = 0.40;
	ALBEDO = pigment;
	NORMAL_MAP = texture(leaf_normal, UV).rgb;
	NORMAL_MAP_DEPTH = FRONT_FACING ? 0.50 : 0.29;
	AO = mix(0.76, 1.0, arm.r);
	ROUGHNESS = clamp(arm.g * 0.73 + (FRONT_FACING ? 0.25 : 0.37), 0.39, 0.86);
	SPECULAR = FRONT_FACING ? 0.32 : 0.23;
	BACKLIGHT = color * vec3(0.13, 0.29, 0.10);
	EMISSION = pigment * vec3(0.045, 0.072, 0.078);
}
