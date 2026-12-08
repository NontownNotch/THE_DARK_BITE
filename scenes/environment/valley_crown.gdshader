shader_type spatial;
render_mode diffuse_lambert_wrap;

varying vec3 lobe_position;

float crown_noise(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float seed = dot(cell, vec3(127.1, 311.7, 74.7));
	vec4 lower = fract(sin(seed + vec4(0.0, 127.1, 311.7, 438.8)) * 43758.5453);
	vec4 upper = fract(sin(seed + vec4(74.7, 201.8, 386.4, 513.5)) * 43758.5453);
	vec4 z_blend = mix(lower, upper, f.z);
	return mix(mix(z_blend.x, z_blend.y, f.x), mix(z_blend.z, z_blend.w, f.x), f.y);
}

void vertex() {
	lobe_position = VERTEX;
}

void fragment() {
	vec3 p = lobe_position;
	float texture_fade = 1.0 - smoothstep(0.035, 0.20, length(fwidth(p)));
	float patches = (crown_noise(p * 4.2) - 0.5) * 1.4 * texture_fade;
	vec3 pigment = COLOR.rgb * (0.72 + 0.19 * patches);
	ALBEDO = pigment;
	AO = 0.73 + 0.19 * patches;
	EMISSION = pigment * vec3(0.09, 0.17, 0.17);
	ROUGHNESS = 0.91;
	SPECULAR = 0.18;
}
