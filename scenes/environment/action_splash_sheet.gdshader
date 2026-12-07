shader_type spatial;
render_mode cull_back, depth_draw_never;

uniform bool rising_water = false;
varying float visibility;
varying float surface_variation;
varying float shape_seed;
varying float splash_age;

float water_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 seeds = dot(cell, vec2(71.9, 37.1)) + vec4(0.0, 71.9, 37.1, 109.0);
	vec4 samples = fract(sin(seeds) * 14363.718);
	return mix(mix(samples.x, samples.y, f.x), mix(samples.z, samples.w, f.x), f.y);
}

void vertex() {
	float phase = INSTANCE_CUSTOM.x * TAU;
	float age = INSTANCE_CUSTOM.y;
	shape_seed = INSTANCE_CUSTOM.x;
	splash_age = age;
	visibility = 1.0;
	float around = UV.y * TAU;
	surface_variation = 0.5 + 0.5 * sin(UV.x * 18.0 + around * 4.0 + phase);
	if (rising_water) {
		float along = UV.x;
		float rise = smoothstep(0.0, 0.27, age);
		float collapse = smoothstep(0.25, 0.93, age);
		float lift = (0.74 + 0.13 * sin(phase)) * rise * (1.0 - collapse);
		float curl = 0.08 + 0.62 * collapse;
		float spread = (0.68 + 0.16 * cos(phase)) * (0.72 * rise + 0.28 * smoothstep(0.0, 0.80, age));
		spread *= mix(1.0, 1.72, INSTANCE_CUSTOM.z);
		float bend = 0.19 * sin(phase + age * 2.0) * rise;
		vec3 center = vec3(bend * along * along, lift * along * (1.0 - curl * along * along),
			-spread * along * (0.22 + 0.78 * along));
		vec3 tangent = normalize(vec3(2.0 * bend * along, lift * (1.0 - 3.0 * curl * along * along),
			-0.001 - spread * (0.22 + 1.56 * along)));
		vec3 radial_up = normalize(cross(vec3(1.0, 0.0, 0.0), tangent));
		float radius = (0.275 + 0.085 * sin(phase + along * 5.0)) * rise * (1.0 - 0.83 * collapse);
		float bulge = (0.76 + 0.24 * surface_variation) * radius;
		VERTEX = center + vec3(VERTEX.x * bulge, 0.0, 0.0) + radial_up * VERTEX.z * bulge * 0.84;
		NORMAL = normalize(vec3(NORMAL.x, 0.0, 0.0) + radial_up * NORMAL.z / 0.84 + tangent * NORMAL.y);
		float breakup = smoothstep(0.46, 0.93, age) * smoothstep(0.41, 0.90, along);
		visibility = rise * smoothstep(-0.015, 0.09, VERTEX.y);
		visibility *= 1.0 - 0.55 * breakup * surface_variation;
	} else {
		float buckle = 0.17 * sin(around * 3.0 + phase + UV.x * 6.0 - age * 5.0);
		VERTEX.xz *= 1.0 + buckle;
		VERTEX.x += 0.13 * sin(phase - UV.x * 2.9 + age * 3.0) * UV.x * UV.x;
	}
}

void fragment() {
	vec3 normal = normalize(NORMAL);
	float core = smoothstep(0.015, 0.41, dot(normal, VIEW));
	float skyward = max(dot(normal, vec3(-0.44, 0.65, 0.62)), 0.0);
	float glint = pow(skyward, 14.0);
	float drop_light = 0.11 + 0.26 * skyward + 0.39 * glint;
	ALBEDO = COLOR.rgb * (0.39 + 0.31 * skyward);
	EMISSION = COLOR.rgb * drop_light;
	ROUGHNESS = 0.25;
	SPECULAR = 0.42;
	ALPHA = COLOR.a * core * visibility * (0.60 + 0.21 * skyward);
	if (rising_water) {
		vec2 flow_uv = UV - vec2(splash_age * 0.22, shape_seed);
		float gaps = 0.68 * water_noise(flow_uv * vec2(13.0, 17.0))
			+ 0.32 * water_noise(flow_uv * vec2(38.0, 43.0));
		float threshold = 0.26 + 0.27 * UV.x + 0.19 * smoothstep(0.23, 0.82, splash_age);
		float broken_rim = smoothstep(threshold, threshold + 0.16, gaps);
		float crest = smoothstep(0.17, 0.98, UV.x) * (0.50 + 0.50 * skyward);
		ALBEDO = mix(COLOR.rgb * 0.42, vec3(0.74, 0.84, 0.91), crest * 0.43);
		EMISSION = COLOR.rgb * (0.07 + 0.18 * glint + 0.18 * crest);
		ROUGHNESS = 0.37;
		ALPHA = COLOR.a * visibility * core * broken_rim * (0.19 + 0.39 * crest);
	}
}
