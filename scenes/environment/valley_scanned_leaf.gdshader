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
	float detail = 1.0 - smoothstep(0.009, 0.045, length(fwidth(UV)));
	ALPHA = texture(leaf_opacity, UV).r;
	ALPHA_SCISSOR_THRESHOLD = 0.40;
	if (ALPHA < 0.40) {
		discard;
	}
	vec3 color = texture(leaf_color, UV).rgb;
	vec3 arm = texture(leaf_arm, UV).rgb;
	float aging = clamp(COLOR.g * 3.4, 0.0, 1.0);
	vec3 pigment = color * mix(vec3(0.53, 0.65, 0.62), vec3(0.84, 0.92, 0.86), aging);
	if (!FRONT_FACING) {
		pigment *= vec3(0.85, 0.96, 1.03);
	}

	ALBEDO = pigment;
	NORMAL_MAP = texture(leaf_normal, UV).rgb;
	NORMAL_MAP_DEPTH = detail * (FRONT_FACING ? 0.44 : 0.24);
	AO = mix(0.76, 1.0, arm.r);
	ROUGHNESS = clamp(arm.g * 0.60 + mix(0.48, 0.36, detail), 0.52, 0.91);
	SPECULAR = mix(0.13, 0.25, detail);
	BACKLIGHT = color * vec3(0.11, 0.20, 0.10);
	EMISSION = pigment * vec3(0.034, 0.064, 0.079);
}
