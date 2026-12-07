shader_type sky;

uniform vec4 zenith_color : source_color = vec4(0.118, 0.204, 0.338, 1.0);
uniform vec4 horizon_color : source_color = vec4(0.392, 0.494, 0.620, 1.0);
uniform vec4 nadir_color : source_color = vec4(0.035, 0.051, 0.075, 1.0);
uniform vec4 sun_color : source_color = vec4(0.67, 0.78, 0.90, 1.0);
uniform vec3 sun_direction = vec3(0.88, 0.19, 0.44);
uniform float halo_degrees = 0.7;
uniform float sun_glow = 0.0;

float cloud_hash(vec2 cell) {
	vec3 key = fract(vec3(cell.x, cell.y, cell.x) * vec3(0.1031, 0.1099, 0.0973));
	key += dot(key, key.yzx + 33.33);
	return fract((key.x + key.y) * key.z);
}

float cloud_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 fraction = fract(point);
	vec2 blend = fraction * fraction * (3.0 - 2.0 * fraction);
	vec4 samples = vec4(cloud_hash(cell), cloud_hash(cell + vec2(1.0, 0.0)),
		cloud_hash(cell + vec2(0.0, 1.0)), cloud_hash(cell + vec2(1.0)));
	return mix(mix(samples.x, samples.y, blend.x), mix(samples.z, samples.w, blend.x), blend.y);
}

void sky() {
	vec3 direction = normalize(EYEDIR);
	float elevation = direction.y;
	float height = max(elevation, 0.0);
	float toward_sun = dot(direction, normalize(sun_direction));
	float warm_side = smoothstep(-0.30, 0.97, toward_sun);

	vec3 blue_horizon = mix(horizon_color.rgb, zenith_color.rgb, sun_glow * 0.52);
	vec3 horizon = mix(blue_horizon, horizon_color.rgb, warm_side);
	vec3 atmosphere = mix(horizon, zenith_color.rgb, 1.0 - exp(-3.2 * height * height - 1.65 * height));
	atmosphere = mix(atmosphere, nadir_color.rgb, 1.0 - exp(-2.75 * max(-elevation, 0.0)));

	// Sample an overhead cloud layer in world direction. There is no azimuth seam.
	vec2 plane = direction.xz / (height + 0.28);
	vec2 stretched = vec2(dot(plane, vec2(0.90, 0.44)), dot(plane, vec2(-0.44, 0.90)));
	stretched *= vec2(1.72, 2.69);
	float broad_shape = cloud_noise(stretched * 0.57 + vec2(3.4, 1.9));
	vec2 folded = stretched + vec2(0.82, -0.57) * broad_shape;
	float band = cloud_noise(folded);
	float filament = cloud_noise(folded * 2.67 + vec2(7.8, 2.6));
	float fray = cloud_noise(folded * 6.83 + vec2(1.4, 8.1));
	float body = 0.51 * band + 0.33 * broad_shape + 0.12 * filament + 0.04 * fray;
	float cloud = smoothstep(0.43, 0.72, body) * smoothstep(0.02, 0.16, height);
	float rim = smoothstep(0.42, 0.59, body) * (1.0 - smoothstep(0.56, 0.72, body));
	vec3 cloud_shadow = mix(zenith_color.rgb * 0.53, horizon * 0.61, 0.25 + 0.34 * (1.0 - height));
	vec3 lit_edge = mix(horizon * 0.46, sun_color.rgb * 0.69, sun_glow * warm_side);
	atmosphere = mix(atmosphere, cloud_shadow + lit_edge * rim, cloud * 0.59);

	float halo_width = max(1.0 - cos(radians(halo_degrees)), 0.0001);
	float corona = exp(-(1.0 - toward_sun) / halo_width);
	float disc = smoothstep(0.99990, 0.99998, toward_sun);
	vec3 sunlight = sun_color.rgb * (0.45 * corona + 2.5 * disc) * sun_glow;
	COLOR = atmosphere + sunlight * (1.0 - 0.78 * cloud);
}
