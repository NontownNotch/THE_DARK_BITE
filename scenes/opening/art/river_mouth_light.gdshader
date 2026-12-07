shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, world_vertex_coords;

varying vec3 bank_point;

void vertex() {
	bank_point = VERTEX;
}

void fragment() {
	ALBEDO = OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2));
	EMISSION = ALBEDO;
	// Stable wet streaks on the joined shelf, so the moving beam travels across the mud.
	float sediment = sin(dot(bank_point, vec3(4.7, 12.8, 6.3))) * sin(bank_point.z * 12.1);
	ROUGHNESS = 0.62 + 0.15 * sediment;
}

void light() {
	float facing = max(dot(NORMAL, LIGHT), 0.0);
	float sheen = pow(max(dot(reflect(-LIGHT, NORMAL), VIEW), 0.0), mix(18.0, 6.0, ROUGHNESS));
	DIFFUSE_LIGHT += LIGHT_COLOR * (ATTENUATION * facing * (0.11 * ALBEDO + 0.09 * sheen));
}
