shader_type canvas_item;
render_mode unshaded;

#include "res://resources/ui/crt_scanlines.gdshaderinc"

uniform float scanlines : hint_range(0.0, 0.55, 0.01) = 0.30;
uniform float scanline_spacing_px : hint_range(3.0, 12.0, 1.0) = 4.0;
uniform float noise_strength : hint_range(0.0, 0.16, 0.01) = 0.06;

void fragment() {
	float scan = crt_scanline(FRAGCOORD.y, scanline_spacing_px) * scanlines;
	float grain = crt_grain(floor(FRAGCOORD.xy)) * noise_strength;
	COLOR.rgb = clamp(COLOR.rgb * (1.0 - scan + grain), vec3(0.0), vec3(1.0));
}
