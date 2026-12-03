shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;

uniform sampler2D mud_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mud_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mud_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 outside_color : source_color = vec4(0.408, 0.361, 0.286, 1.0);
uniform vec4 dry_tint : source_color = vec4(0.81, 0.83, 0.72, 1.0);
uniform vec4 wet_tint : source_color = vec4(0.39, 0.54, 0.51, 1.0);
uniform float bed_mix : hint_range(0.0, 1.0) = 0.0;
uniform vec2 texture_fade_z = vec2(32.0, 43.0);
uniform float waterline_y = 0.0;
uniform float tile_m = 1.45;
uniform bool hide_proxy = false;

varying vec3 ground_position;
varying vec3 ground_normal;

void vertex() {
	ground_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ground_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

vec3 project_texture(sampler2D image, vec3 p, vec3 weights) {
	return texture(image, p.zy).rgb * weights.x
		+ texture(image, p.xz).rgb * weights.y
		+ texture(image, p.xy).rgb * weights.z;
}

void fragment() {
	if (hide_proxy) {
		discard;
	}
	vec3 p = ground_position / tile_m;
	// The authored bank shells expose both sides along some of the cut faces.
	vec3 face_normal = normalize(ground_normal) * (FRONT_FACING ? 1.0 : -1.0);
	vec3 weights = pow(abs(face_normal), vec3(5.0));
	weights /= dot(weights, vec3(1.0));
	float puddles = sin(p.x * 1.2 + p.z * 0.69) * sin(p.z * 0.84 - p.x * 0.97);
	float height = ground_position.y - waterline_y;
	float damp = 1.0 - smoothstep(-0.11, 0.62, height + 0.18 * puddles);
	float zone = 1.0 - smoothstep(texture_fade_z.x, texture_fade_z.y, ground_position.z);
	vec3 litter = project_texture(mud_color, p + 0.07 * puddles, weights);
	vec3 arm = project_texture(mud_arm, p, weights);
	vec3 color = litter * mix(dry_tint.rgb, wet_tint.rgb, damp);
	color *= 0.88 + 0.13 * puddles;
	float submerged = 1.0 - smoothstep(-0.49, 0.09, height);
	float silt = max(bed_mix, submerged);
	float sediment = 0.51 + 0.38 * dot(litter, vec3(0.45)) + 0.15 * puddles;
	color = mix(color, vec3(0.16, 0.19, 0.13) * sediment, silt);
	ALBEDO = color * zone;
	EMISSION = mix(outside_color.rgb, color * (0.32 + 0.20 * silt), zone);
	AO = mix(1.0, arm.r, zone * 0.65);
	ROUGHNESS = mix(0.98, 0.39, damp * zone) * mix(0.72, 1.0, arm.g);
	SPECULAR = zone * mix(0.16, 0.42, damp);

	vec3 detail = texture(mud_normal, p.xz).xyz * 2.0 - 1.0;
	vec3 disturbed = normalize(face_normal + vec3(detail.x, 0.0, detail.y) * weights.y * 0.18 * zone);
	NORMAL = normalize(mat3(VIEW_MATRIX) * disturbed);
}
