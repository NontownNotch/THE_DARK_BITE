shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;

#include "res://scenes/environment/valley_wind.gdshaderinc"

uniform vec4 transmitted_color : source_color = vec4(0.27, 0.37, 0.12, 1.0);
uniform bool palmate = false;
uniform bool waxy = false;
uniform bool low_leaf = false;
uniform bool reed = false;
uniform bool reed_stem = false;

void vertex() {
	if (wind_exposure > 0.0) {
		float blade = pow(clamp(1.0 - UV.y, 0.0, 1.0), 1.8);
		float rooted = smoothstep(0.0, reed ? 0.42 : 0.75, VERTEX.y);
		float tip = reed_stem ? rooted : blade * (low_leaf ? rooted : 1.0);
		float branch = low_leaf ? 0.17 * rooted : smoothstep(1.0, 12.0, VERTEX.y);
		float travel = reed ? 0.20 : (low_leaf ? 0.13 : 0.075);
		float sag = (waxy && !reed) ? (low_leaf ? 0.085 : 0.038) : 0.0;
		VERTEX += wind_displacement(VERTEX, MODEL_MATRIX, branch, tip, travel, reed ? 0.92 : 0.52, sag);
	}
}

void fragment() {
	float rib_distance = abs(UV.x - 0.5);
	float ribs = 0.5 + 0.5 * cos((UV.y - 0.62 * pow(rib_distance, 0.83)) * 96.0);
	float stem = 1.0 - smoothstep(0.013, 0.034, rib_distance);
	float vein = pow(ribs, 11.0) * smoothstep(0.0, 0.17, rib_distance);
	float rough = sin(UV.x * 78.0 + UV.y * 141.0) * sin(UV.y * 82.0 - UV.x * 58.0);
	float detail = 1.0 - smoothstep(0.025, 0.14, length(fwidth(UV)));
	vec3 pigment = COLOR.rgb * (0.93 + detail * (0.15 * vein + 0.11 * stem + 0.045 * rough));
	if (waxy && !FRONT_FACING) {
		pigment = mix(pigment, pigment * vec3(1.24, 1.16, 1.55), 0.66);
	}
	if (palmate) {
		float radiating_ribs = pow(0.5 + 0.5 * cos(UV.y * 43.9823), 14.0);
		pigment = COLOR.rgb * (0.94 + 0.15 * radiating_ribs * detail);
		if (!FRONT_FACING) {
			pigment = mix(pigment, vec3(0.46, 0.51, 0.44), 0.49);
		}
	}
	ALBEDO = pigment;
	AO = mix(0.77, 1.0, smoothstep(0.03, 0.40, UV.y));
	EMISSION = pigment * vec3(0.13, 0.20, 0.19);
	BACKLIGHT = transmitted_color.rgb * (0.74 + 0.25 * vein - 0.24 * stem);
	ROUGHNESS = (waxy ? (FRONT_FACING ? 0.37 : 0.63) : 0.65) + detail * rough * 0.066 - 0.06 * stem;
	SPECULAR = (waxy && FRONT_FACING ? 0.46 : 0.29) + 0.06 * vein;
	if (reed_stem) {
		ALBEDO = COLOR.rgb;
		EMISSION = vec3(0.0);
		BACKLIGHT = vec3(0.0);
		AO = 1.0;
		ROUGHNESS = 0.76;
	}
}
