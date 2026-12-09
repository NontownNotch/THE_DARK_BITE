shader_type canvas_item;
render_mode unshaded;

#include "res://resources/ui/crt_scanlines.gdshaderinc"

uniform sampler2D samples : filter_linear, repeat_disable;
uniform vec4 phosphor : source_color = vec4(0.471, 0.851, 0.675, 1.0);
uniform vec4 glass_color : source_color = vec4(0.025, 0.076, 0.091, 1.0);
uniform vec4 grid_color : source_color = vec4(0.196, 0.490, 0.596, 1.0);
uniform bool crt_enabled = true;
uniform float amplitude : hint_range(0.0, 1.7) = 1.0;
uniform float trace_reveal : hint_range(0.0, 1.0) = 1.0;
uniform float scanlines : hint_range(0.0, 0.65, 0.01) = 0.42;
uniform float scanline_spacing_px : hint_range(3.0, 12.0, 1.0) = 6.0;
uniform float noise_strength : hint_range(0.0, 0.16) = 0.035;
uniform float glow_strength : hint_range(0.0, 1.0) = 0.65;
uniform float signal_offset : hint_range(0.0, 0.018, 0.001) = 0.004;
uniform float persistence : hint_range(0.0, 1.0) = 0.46;
uniform float trace_width : hint_range(0.001, 0.016, 0.001) = 0.004;
uniform vec2 grid_divisions = vec2(14.0, 6.0);
uniform float grid_strength : hint_range(0.0, 0.8) = 0.52;

varying vec4 modulation;

void vertex() {
	modulation = COLOR;
}

float trace_y(float x) {
	float value = texture(samples, vec2(x, 0.5)).r;
	return 1.0 - mix(0.20, value, amplitude);
}

float grid_line(vec2 uv, vec2 cells) {
	vec2 cell = uv * max(cells, vec2(1.0));
	vec2 near_edge = abs(fract(cell + 0.5) - 0.5);
	vec2 pixel = max(fwidth(cell), vec2(0.00001));
	vec2 line = 1.0 - smoothstep(vec2(0.04), vec2(1.1), near_edge / pixel);
	return max(line.x, line.y);
}

void fragment() {
	float boundary = mix(-0.014, 1.014, trace_reveal);
	float sweep = 1.0 - smoothstep(boundary - 0.012, boundary + 0.012, UV.x);
	float x = UV.x;
	if (crt_enabled) {
		x += signal_offset * sin(UV.y * 15.0 + TIME * 0.65) * 0.35;
	}
	float dist = abs(UV.y - trace_y(x));
	float pixel = max(fwidth(UV.y - trace_y(x)), 0.0008);
	float core = 1.0 - smoothstep(trace_width * 0.48, trace_width * 0.58 + pixel, dist);
	float grid = grid_line(UV, grid_divisions) * 0.35;
	grid += grid_line(UV, grid_divisions * 2.0) * 0.09;
	vec3 base = mix(glass_color.rgb, grid_color.rgb, grid * grid_strength);
	vec3 trace_light = mix(phosphor.rgb, vec3(0.92, 0.98, 0.87), 0.34) * core;
	if (crt_enabled) {
		float trail_a = abs(UV.y - trace_y(x - signal_offset * 3.0) - 0.028);
		float trail_b = abs(UV.y - trace_y(x - signal_offset * 6.0) + 0.045);
		float halo = exp(-dist * 70.0) * glow_strength * 0.42;
		float trails = (0.22 * exp(-trail_a * 155.0) + 0.13 * exp(-trail_b * 125.0)) * persistence;
		trace_light += phosphor.rgb * (halo + trails);
		float scan = crt_scanline(FRAGCOORD.y, scanline_spacing_px) * scanlines;
		float grain = crt_grain(floor(FRAGCOORD.xy) + floor(TIME * 3.0));
		base += grain * noise_strength * vec3(0.65, 0.95, 0.82);
		base *= 1.0 - scan;
		trace_light *= 1.0 - scan * 0.45;
	}
	COLOR = vec4(clamp(base + trace_light * sweep, 0.0, 1.0), glass_color.a) * modulation;
}
