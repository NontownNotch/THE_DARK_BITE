shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;

uniform vec4 transmitted_color : source_color = vec4(0.27, 0.37, 0.12, 1.0);
uniform bool palmate = false;

void fragment() {
	float rib_distance = abs(UV.x - 0.5);
	float ribs = (0.5 + 0.5 * cos((UV.y - 0.52 * rib_distance) * 83.0));
	float stem = 1.0 - smoothstep(0.013, 0.034, rib_distance);
	float vein = pow(ribs, 11.0) * smoothstep(0.0, 0.17, rib_distance);
	float rough = sin(UV.x * 78.0 + UV.y * 141.0) * sin(UV.y * 82.0 - UV.x * 58.0);
	float detail = 1.0 - smoothstep(0.025, 0.14, length(fwidth(UV)));
	vec3 pigment = COLOR.rgb * (0.93 + detail * (0.15 * vein + 0.11 * stem + 0.045 * rough));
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
	BACKLIGHT = transmitted_color.rgb * (0.70 + 0.23 * vein);
	ROUGHNESS = 0.68 - 0.08 * stem;
	SPECULAR = 0.30 + 0.065 * vein;
}
