shader_type spatial;
render_mode diffuse_lambert_wrap;

uniform sampler2D bark_color : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D bark_normal : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D bark_arm : filter_linear_mipmap_anisotropic;
uniform vec4 dry_bark : source_color = vec4(0.78, 0.79, 0.70, 1.0);
uniform vec4 wet_bark : source_color = vec4(0.25, 0.30, 0.27, 1.0);

varying float bark_height;

void vertex() {
	bark_height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	vec3 scan = texture(bark_color, UV).rgb;
	vec3 arm = texture(bark_arm, UV).rgb;
	float dry = smoothstep(0.01, 0.34, bark_height + (arm.r - 0.65) * 0.17);
	vec3 bleached = mix(scan, dry_bark.rgb * (0.52 + dot(scan, vec3(0.29))), 0.65);
	ALBEDO = mix(scan * 0.43 + wet_bark.rgb * 0.47, bleached, dry);
	EMISSION = ALBEDO * mix(0.17, 0.30, dry);
	AO = arm.r;
	ROUGHNESS = mix(0.32, 0.69, dry) * mix(0.74, 1.0, arm.g);
	SPECULAR = mix(0.60, 0.32, dry);
	NORMAL_MAP = texture(bark_normal, UV).xyz;
	NORMAL_MAP_DEPTH = 0.70;
}
