shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;

uniform sampler2D mud_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mud_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 clay : source_color = vec4(0.225, 0.128, 0.065, 1.0);
uniform vec4 mineral : source_color = vec4(0.40, 0.282, 0.157, 1.0);
uniform vec4 silt : source_color = vec4(0.26, 0.195, 0.128, 1.0);
uniform float bed_mix : hint_range(0.0, 1.0) = 0.0;
uniform float waterline_y = 0.0;
uniform float tile_m = 1.45;
uniform bool hide_proxy = false;

varying vec3 ground_position;
varying vec3 ground_normal;

void vertex() {
	ground_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ground_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

float noise_at(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 s = fract(sin(vec4(dot(cell, vec2(127.1, 311.7))) +
		vec4(0.0, 127.1, 311.7, 438.8)) * 43758.5453);
	return mix(mix(s.x, s.y, f.x), mix(s.z, s.w, f.x), f.y);
}

vec3 signed_normal(sampler2D normal_map, vec2 uv) {
	vec3 n = texture(normal_map, uv).xyz * 2.0 - 1.0;
	return n * vec3(1.0, 1.0, 0.0);
}

void fragment() {
	if (hide_proxy) {
		discard;
	}
	vec3 face = normalize(ground_normal) * (FRONT_FACING ? 1.0 : -1.0);
	vec3 weights = pow(abs(face), vec3(4.0));
	weights /= dot(weights, vec3(1.0));
	vec3 position_m = ground_position;
	vec2 reach = position_m.xz;
	float height = position_m.y - waterline_y;
	float broad = noise_at(reach * 0.26) * 0.73 + noise_at(reach * 0.59 + 14.0) * 0.27;
	float broken = noise_at(reach * 1.7 + position_m.y * vec2(1.0, -0.7));
	float high_mark = 0.37 + 0.048 * sin(reach.x * 0.73 + reach.y * 0.58);
	float film = 1.0 - smoothstep(-0.025, high_mark + 0.18, height + (broken - 0.5) * 0.13);
	float stain = (1.0 - smoothstep(0.035, 0.11, abs(height - high_mark))) * (0.48 + broken * 0.52);
	float steep = 1.0 - smoothstep(0.25, 0.88, abs(face.y));
	float seams = sin((height + 0.30 * broad + 0.09 * broken) * 24.0) * 0.5 + 0.5;
	float strata = smoothstep(0.68, 0.95, seams) * steep * smoothstep(0.27, 0.65, broken);
	strata *= 1.0 - smoothstep(0.31, 0.94, abs(height));
	float sediment = max(bed_mix, 1.0 - smoothstep(-0.58, -0.015, height));

	// World metre projection follows both the vertical cut and its wet apron.
	vec3 p = position_m / tile_m;
	p.xz += vec2(broad - 0.5, broken - 0.5) * 0.19;
	vec3 arm = texture(mud_arm, p.zy).rgb * weights.x
		+ texture(mud_arm, p.xz).rgb * weights.y
		+ texture(mud_arm, p.xy).rgb * weights.z;
	vec2 grit_uv = reach + face.xz * position_m.y;
	float footprint = length(fwidth(position_m));
	float grit = mix(noise_at(grit_uv * 16.0 + broad * 1.2), 0.5, smoothstep(0.035, 0.13, footprint));
	float grain = mix(noise_at(grit_uv * 56.0 + broken), 0.5, smoothstep(0.007, 0.034, footprint));
	vec3 earth = mix(clay.rgb, mineral.rgb, smoothstep(0.12, 0.90, broad));
	earth = mix(earth, silt.rgb * (0.77 + 0.34 * broad), sediment);
	// Broken, cool growth on the bank backs follows the same world scale at the mouth.
	float slope_growth = smoothstep(0.22, 0.62, height) * (1.0 - smoothstep(4.5, 8.5, height));
	slope_growth *= smoothstep(0.28, 0.78, broad * 0.65 + broken * 0.35) * (0.60 + 0.40 * steep);
	earth = mix(earth, earth * vec3(0.47, 0.72, 0.67), slope_growth * 0.78);
	earth *= (0.72 + 0.22 * broken + 0.21 * grit + 0.14 * grain) * (1.0 - 0.20 * strata);
	earth *= mix(0.70, 1.10, arm.r) * mix(1.0, 0.58, film) * (1.0 - stain * 0.18);

	vec3 wx = signed_normal(mud_normal, p.zy);
	vec3 wy = signed_normal(mud_normal, p.xz);
	vec3 wz = signed_normal(mud_normal, p.xy);
	vec3 relief = wx.zyx * weights.x + wy.xzy * weights.y + wz * weights.z;
	relief -= face * dot(face, relief);
	NORMAL = normalize(mat3(VIEW_MATRIX) * normalize(face + relief * mix(0.34, 0.22, film)));
	ALBEDO = earth;
	AO = mix(1.0, arm.r, 0.30);
	float sheen = film * smoothstep(-0.45, -0.035, height);
	ROUGHNESS = clamp(mix(0.85, 0.38, sheen) + (arm.g - 0.63) * 0.28, 0.29, 0.96);
	SPECULAR = mix(0.18, 0.33, sheen);
	EMISSION = earth * mix(0.12, 0.20, sediment);
}
