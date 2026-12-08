shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_back, depth_draw_never, world_vertex_coords;

#include "res://scenes/environment/valley_wind.gdshaderinc"

uniform sampler2D river_field : filter_linear, repeat_disable;
uniform mat4 field_from_world;
uniform vec4 field_bounds;
uniform vec2 guard_flow;
uniform vec2 opening_flow = vec2(0.0, 1.0);
uniform vec2 join_z;
uniform vec2 side_gap;
uniform vec2 nest_sun_gap;
uniform vec2 side_direction;
uniform vec2 opening_sun_gap;
uniform bool joined = false;

// xy world center, z signed age (live bow when negative), w strength.
// xy heading, z body half-width, w lateral sweep for a live bow or packet lifetime.
// Turn packets use xy orbital radius, signed width for yaw direction, and negative lifetime.
const int WAKE_LIMIT = 40;
uniform int wake_count = 0;
uniform vec4 wake_origins[WAKE_LIMIT];
uniform vec4 wake_axes[WAKE_LIMIT];

// xy world center, z age in seconds, w size multiplier.
// xy heading, z action (shake, bite, landing), w lifetime.
const int BREAK_LIMIT = 24;
uniform int break_count = 0;
uniform vec4 break_origins[BREAK_LIMIT];
uniform vec4 break_axes[BREAK_LIMIT];
uniform vec4 relief_bounds;

uniform vec4 mud_tint : source_color = vec4(0.289, 0.232, 0.163, 1.0);
uniform vec4 deep_tint : source_color = vec4(0.033, 0.096, 0.128, 1.0);
uniform vec4 crown_tint : source_color = vec4(0.042, 0.087, 0.083, 1.0);
uniform vec4 sky_tint : source_color = vec4(0.51, 0.65, 0.79, 1.0);
uniform vec4 side_tint : source_color = vec4(0.84, 0.58, 0.35, 1.0);
uniform float sky_band = 0.74;
uniform float sun_band = 0.0;
uniform float nest_warmth = 0.0;
uniform float band_width = 0.48;
uniform float sun_height = 0.19438;
uniform float shallow_absorption_per_m = 0.33;
uniform float depth_absorption_per_m2 = 0.44;
uniform float shallow_limit_m = 0.75;
uniform float deep_absorption_per_m = 0.19;
uniform float absorption_transition_m = 0.20;

varying vec3 surface_position;
varying float surface_lift_m;
varying vec2 surface_slope;
varying float threat_shard;

float warm_bank_light(vec2 offset) {
	vec2 across_light = vec2(-side_direction.y, side_direction.x);
	vec2 band = vec2(dot(offset, side_direction) / 18.0,
		dot(offset, across_light) / (5.5 * band_width));
	return exp(-dot(band, band));
}

float ridge(float distance, float width) {
	float phase = distance / width;
	return exp(-phase * phase);
}

float wake_edge(vec2 offset, float reach) {
	return 1.0 - smoothstep(reach * 0.80, reach, max(abs(offset.x), abs(offset.y)));
}

vec2 turn_arc(vec2 offset, vec4 axis, float age) {
	float width = abs(axis.z);
	float radius = length(axis.xy);
	vec2 outward = axis.xy / radius;
	vec2 tangent = vec2(-outward.y, outward.x) * sign(axis.z);
	float along = dot(offset, tangent);
	float from_pivot = dot(offset, outward) + radius;
	float radial = length(vec2(from_pivot, along)) - radius;
	// The swept arc grows radially away from the original pivot and thins at both ends.
	float arc_position = along + width * 0.27;
	float span = width * 1.20 + age * 0.52;
	float ends = 1.0 - smoothstep(span * 0.30, span, abs(arc_position));
	ends *= smoothstep(0.0, radius * 0.42, from_pivot);
	float envelope = smoothstep(0.0, 0.10, age) * (1.0 - smoothstep(0.16, -axis.w, age));
	float lip = radial - (width * 0.08 + age * 0.64);
	float spread = max(0.13, width * 0.27) + age * 0.13;
	float crest = ridge(lip, spread);
	float trough = ridge(lip + width * 0.48, spread * 1.30);
	return vec2(crest - 0.60 * trough, crest * 0.30) * ends * envelope;
}

float swim_relief(vec2 point) {
	float lift = 0.0;
	for (int i = 0; i < WAKE_LIMIT; i++) {
		if (i >= wake_count) {
			break;
		}
		vec4 source = wake_origins[i];
		vec4 axis = wake_axes[i];
		vec2 offset = point - source.xy;
		float width = abs(axis.z);
		float reach = width * 6.0 + max(source.z, 0.0) * 0.95;
		float support = wake_edge(offset, reach);
		if (support <= 0.0) {
			continue;
		}
		if (source.z >= 0.0 && axis.w < 0.0) {
			lift += source.w * support * turn_arc(offset, axis, source.z).x;
			continue;
		}
		float along = dot(offset, axis.xy);
		float side = dot(offset, vec2(axis.y, -axis.x));
		if (source.z < 0.0) {
			float lip = ridge(length(vec2(side, along + width * 0.34)) - width * 0.66, max(0.18, width * 0.34));
			lip *= smoothstep(-width * 0.62, width * 0.10, along);
			float run = max(-along, 0.0) / mix(1.0, 0.58, axis.w);
			float shoulders = ridge(abs(side) - (width * 0.66 + run * 0.32), max(0.16, width * 0.32));
			shoulders *= smoothstep(0.0, width, run) * (1.0 - smoothstep(width * 1.6, width * 5.5, run));
			float cleft = ridge(side, max(0.18, width * 0.65)) * ridge(along + width * 0.50, width * 1.4);
			lift += source.w * support * (0.88 * lip + 0.71 * shoulders - 0.44 * cleft);
		} else {
			float age = source.z;
			float radius = length(vec2(side, along * 1.33));
			float ring = radius - width * 0.32 - age * 0.82;
			float spread = max(0.16, width * 0.32 + age * 0.045);
			float envelope = smoothstep(0.0, 0.22, age) * pow(max(1.0 - age / axis.w, 0.0), 1.6);
			lift += source.w * support * envelope * 0.48 * (ridge(ring, spread) - 0.58 * ridge(ring + spread, spread));
		}
	}
	return lift;
}

float impact_relief(vec2 point) {
	float lift = 0.0;
	for (int i = 0; i < BREAK_LIMIT; i++) {
		if (i >= break_count) {
			break;
		}
		vec4 source = break_origins[i];
		vec4 axis = break_axes[i];
		vec2 offset = point - source.xy;
		float age = source.z;
		float size = source.w;
		if (max(abs(offset.x), abs(offset.y)) >= size * 1.75 + age * 1.9) {
			continue;
		}
		float along = dot(offset, axis.xy);
		float side = dot(offset, vec2(axis.y, -axis.x));
		bool shake = axis.z < 0.5;
		bool landing = axis.z > 1.5;
		float stretch = landing ? 1.0 : (shake ? 1.20 : 1.46);
		float drift = landing ? 0.0 : age * (shake ? 0.38 : 0.95);
		float radial = length(vec2(side * stretch, along - drift));
		float fan = landing ? 1.0 : mix(shake ? 0.42 : 0.27, 1.0, smoothstep(-size * 0.52, size * 0.18, along));
		float radius = size * (landing ? 0.44 : 0.22) + age * (landing ? 1.68 : 1.22);
		float width = size * (landing ? 0.27 : 0.19) + age * 0.11;
		float envelope = smoothstep(0.0, 0.085, age) * (1.0 - smoothstep(0.14, axis.w, age));
		float rim = ridge(radial - radius, width);
		float trough = ridge(radial, radius * 0.72 + width * 0.45);
		float height = landing ? 0.29 : (shake ? 0.17 : 0.26);
		lift += envelope * fan * height * (rim - (landing ? 0.82 : 0.57) * trough);
	}
	return lift;
}

float water_height(vec3 point) {
	float lift = swim_relief(point.xz) + impact_relief(point.xz);
	if (abs(lift) < 0.0001) {
		return 0.0;
	}
	vec2 local_xz = (field_from_world * vec4(point, 1.0)).xz;
	float depth_m = textureLod(river_field, (local_xz - field_bounds.xy) / field_bounds.zw, 0.0).r * 2.2;
	return clamp(lift, -0.29, 0.43) * smoothstep(0.025, 0.34, depth_m);
}

void vertex() {
	surface_lift_m = 0.0;
	surface_slope = vec2(0.0);
	vec2 point = VERTEX.xz;
	if (all(greaterThan(point, relief_bounds.xy)) && all(lessThan(point, relief_bounds.zw))) {
		const float STEP_M = 0.11;
		surface_lift_m = water_height(VERTEX);
		vec2 next_height = vec2(water_height(VERTEX + vec3(STEP_M, 0.0, 0.0)),
			water_height(VERTEX + vec3(0.0, 0.0, STEP_M)));
		// Interpolate the slopes of the height field across the grid.
		surface_slope = (vec2(surface_lift_m) - next_height) / STEP_M;
		VERTEX.y += surface_lift_m;
	}
	surface_position = VERTEX;
}

vec4 field_at(vec2 world_xz) {
	vec2 local_xz = (field_from_world * vec4(world_xz.x, surface_position.y, world_xz.y, 1.0)).xz;
	return texture(river_field, (local_xz - field_bounds.xy) / field_bounds.zw);
}

float edge_wave(float distance, float width) {
	float phase = distance / width;
	return -phase * exp(-phase * phase);
}

vec3 animal_waves(vec2 point) {
	vec3 wake = vec3(0.0);
	for (int i = 0; i < WAKE_LIMIT; i++) {
		if (i >= wake_count) {
			break;
		}
		vec4 source = wake_origins[i];
		vec4 pose = wake_axes[i];
		vec2 offset = point - source.xy;
		float width = abs(pose.z);
		float age = max(source.z, 0.0);
		float support = wake_edge(offset, width * 6.0 + age * 0.95);
		if (support <= 0.0) {
			continue;
		}
		if (source.z >= 0.0 && pose.w < 0.0) {
			wake.z += source.w * support * turn_arc(offset, pose, age).y;
			continue;
		}
		vec2 across = vec2(pose.y, -pose.x);
		float lateral = dot(offset, across);
		float along = dot(offset, pose.xy);
		vec2 outward = offset / max(length(offset), width * 0.20);
		if (source.z < 0.0) {
			// Rounded bow crest at the leading end, splitting into two shoulder creases.
			vec2 bow = vec2(lateral, along + width * 0.34);
			float lip = edge_wave(length(bow) - width * 0.57, width * 0.14);
			lip *= smoothstep(-width * 0.62, width * 0.05, along);
			float run = max(-along, 0.0) / mix(1.0, 0.58, pose.w);
			float flank = edge_wave(abs(lateral) - (width * 0.52 + run * 0.32), width * 0.20);
			flank *= smoothstep(-0.10 * width, width * 0.55, -along) *
				(1.0 - smoothstep(width * 1.1, width * 5.5, run));
			wake.xy += source.w * support * (outward * lip +
				across * sign(lateral) * flank);
			wake.z += source.w * support * max(-lip - flank, 0.0);
		} else {
			// A deposited tail packet expands and decays around its original world point.
			float radial = length(vec2(lateral, along * 1.33));
			float crest = radial - width * 0.32 - age * 0.82;
			float packet = edge_wave(crest, width * 0.22 + age * 0.043);
			packet += 0.32 * edge_wave(crest + width * 0.58, width * 0.27 + age * 0.045);
			float rise = smoothstep(0.0, min(0.24, pose.w * 0.25), age);
			float envelope = rise * pow(max(1.0 - age / pose.w, 0.0), 1.6);
			wake.xy += outward * packet * envelope * source.w * support;
			wake.z += source.w * abs(packet) * envelope * 0.35 * support;
		}
	}
	return wake;
}

void fragment() {
	vec2 point = surface_position.xz;
	vec4 mask = field_at(point);
	float guard_mix = joined ? smoothstep(join_z.x, join_z.y, surface_position.z) : 1.0;
	vec2 flow = mix(opening_flow, guard_flow, guard_mix);
	vec2 cross_flow = vec2(-flow.y, flow.x);
	float calm = clamp(mask.a / 0.75, 0.0, 1.0);
	vec2 nest_reach = (point - nest_sun_gap) / vec2(10.5, 7.0);
	float nest_lee = (1.0 - smoothstep(0.24, 1.0, dot(nest_reach, nest_reach))) * guard_mix;
	calm = mix(calm, 1.0, nest_lee * 0.86);
	float eddy = max(mask.a - 0.75, 0.0) * 4.0;
	float wind = mask.b * (1.0 - 0.72 * calm);
	float gust = 0.30 + 0.70 * river_gust(point, weather_wind, TIME, 0.74);
	vec2 wind_cross = vec2(-weather_wind.y, weather_wind.x);
	vec2 wind_axes = vec2(dot(point, wind_cross), dot(point, weather_wind));
	// Phase is evaluated in world space across the entire joined mesh.
	float meander = sin(dot(wind_axes, vec2(-0.39, 0.23)) - TIME * 0.37);
	float long_wave = sin(dot(wind_axes, vec2(0.41, 1.89)) - TIME * 1.11 + 0.67 * meander);
	float broken_wave = sin(dot(wind_axes, vec2(-2.73, 6.41)) - TIME * 2.23 + 1.9 * long_wave);
	float fine_phase = dot(wind_axes, vec2(8.33, 17.15));
	float detail = 1.0 - smoothstep(0.55, 2.25, fwidth(fine_phase));
	float fine_wave = sin(fine_phase - TIME * 3.41 + 1.3 * broken_wave) * detail;
	vec2 drift_frequency = vec2(3.18, 2.02);
	float drift_phase = dot(point, drift_frequency);
	float upstream_drift = sin(drift_phase - TIME * 0.41 * dot(opening_flow, drift_frequency));
	float guard_drift = sin(drift_phase - TIME * 0.41 * dot(guard_flow, drift_frequency));
	float drift = mix(upstream_drift, guard_drift, guard_mix);
	vec2 wind_slopes = (vec2(0.14, 0.99) * long_wave * 0.065 +
		vec2(-0.40, 0.92) * broken_wave * 0.032 + vec2(0.44, 0.90) * fine_wave * 0.012) * wind * gust;
	vec2 slopes = wind_cross * wind_slopes.x + weather_wind * wind_slopes.y;
	slopes += (flow * drift * 0.007 + cross_flow * meander * 0.003) * (1.0 - 0.86 * calm);
	float backwash = eddy * sin(eddy * 27.0 - TIME * 3.8 + drift * 0.35);
	slopes += cross_flow * backwash * 0.028;
	vec3 wake = vec3(0.0);
	if (all(greaterThan(point, relief_bounds.xy)) && all(lessThan(point, relief_bounds.zw))) {
		wake = animal_waves(point);
	}
	slopes += wake.xy;
	slopes += surface_slope * 0.82;

	vec3 eye = normalize(CAMERA_POSITION_WORLD - surface_position);
	vec3 normal = normalize(vec3(slopes.x, 1.0, slopes.y));
	vec3 mirror = reflect(-eye, normal);
	float incidence = clamp(dot(eye, normal), 0.0, 1.0);
	float fresnel = 0.055 + 0.945 * pow(1.0 - incidence, 3.1);
	float roughness = mix(0.075, 0.46, clamp(wind * gust + length(wake.xy) * 2.4, 0.0, 1.0));
	vec2 projection = mirror.xz / max(mirror.y, 0.15);
	vec2 canopy_near = point + projection * 2.7;
	vec2 canopy_high = point + projection * 7.5;
	vec2 blur = vec2(-mirror.z, mirror.x) * (0.27 + roughness * 3.4);
	float silhouette = max(field_at(canopy_near).g * 0.88,
		(field_at(canopy_high + blur).g + field_at(canopy_high - blur).g) * 0.50);
	silhouette = max(silhouette, mask.g * (0.48 + 0.30 * calm));
	float sky_open = pow(1.0 - clamp(silhouette, 0.0, 1.0), 2.4);
	float skylight = smoothstep(0.06, 0.26, mirror.y) *
		(1.0 - 0.77 * smoothstep(0.24 + 0.20 * band_width, 0.47 + 0.36 * band_width, mirror.y));
	float shard = smoothstep(0.25, 0.93, broken_wave * 0.57 + fine_wave * 0.34 + long_wave * 0.18);
	float silver = sky_open * sky_band * (0.21 + skylight * (0.62 + 0.18 * shard * wind * gust));
	vec3 reflected = mix(crown_tint.rgb, sky_tint.rgb, silver);
	if (sun_band > 0.0) {
		float guard_light = mix(warm_bank_light(point - side_gap),
			warm_bank_light(point - nest_sun_gap), nest_warmth);
		float bank_light = mix(warm_bank_light(point - opening_sun_gap), guard_light, guard_mix);
		float along_sun = max(dot(normalize(vec3(side_direction.x, sun_height, side_direction.y)), mirror), 0.0);
		float side_reflection = pow(along_sun, mix(46.0, 16.0, roughness) / band_width);
		reflected = mix(reflected, side_tint.rgb, sun_band * bank_light * side_reflection * sky_open);
	}

	float depth = 2.2 * mask.r;
	float shallow_depth = min(depth, shallow_limit_m);
	float deep_depth = depth - shallow_depth;
	float shallow_attenuation = shallow_depth * (shallow_absorption_per_m + depth_absorption_per_m2 * shallow_depth);
	// Match the shallow curve's slope at the transition, then attenuate deep water more slowly.
	float transition_depth = deep_depth / (1.0 + deep_depth / absorption_transition_m);
	float shallow_slope = shallow_absorption_per_m + 2.0 * depth_absorption_per_m2 * shallow_limit_m;
	float deep_attenuation = deep_depth * deep_absorption_per_m + transition_depth * (shallow_slope - deep_absorption_per_m);
	float angle = mix(0.68, 1.0, clamp(eye.y, 0.0, 1.0));
	float transmission = exp(-(shallow_attenuation + deep_attenuation) / angle);
	vec3 water = mix(mud_tint.rgb, deep_tint.rgb, smoothstep(0.18, 1.20, depth));
	water *= 1.0 - mask.g * 0.31;
	float wake_shine = wake.z * mix(0.26, 0.82, sky_open) + abs(backwash) * 0.015;
	float lifted_crest = smoothstep(0.040, 0.27, surface_lift_m);
	wake_shine += lifted_crest * (0.06 + 0.16 * smoothstep(-0.36, 0.8, fine_wave * 0.6 + broken_wave * 0.4));
	float sky_sheen = sky_open * sky_band * fresnel * skylight * (0.055 + 0.09 * shard * wind * gust);
	// Blend the visible bed, water color and reflection with a single opacity.
	float scatter = (1.0 - fresnel) * (1.0 - transmission);
	float opacity = fresnel + scatter;
	EMISSION = (water * scatter + reflected * fresnel + (wake_shine + sky_sheen) * sky_tint.rgb) / opacity;
	NORMAL = normalize(mat3(VIEW_MATRIX) * normal);
	threat_shard = mix(0.25, 1.0, shard) * (1.0 - 0.52 * clamp(mask.g, 0.0, 1.0));
	ROUGHNESS = roughness;
	ALPHA = opacity;
}

// Receiver layer 15 takes only the shadowed V06 lights. The V05 water remains in emission.
void light() {
	vec3 mirror = reflect(-VIEW, NORMAL);
	float glint = pow(max(dot(mirror, LIGHT), 0.0), mix(40.0, 16.0, ROUGHNESS));
	float grazing = mix(1.0, 0.34, max(dot(VIEW, NORMAL), 0.0));
	float reflected_wash = mix(0.078, 0.122, threat_shard);
	DIFFUSE_LIGHT += LIGHT_COLOR * (ATTENUATION * grazing * (reflected_wash + 0.25 * glint * threat_shard));
}
