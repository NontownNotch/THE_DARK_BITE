float crt_scanline(float row, float spacing_px) {
	float phase = fract((row - 0.5) / spacing_px + 0.5);
	return 1.0 - smoothstep(0.10, 0.34, abs(phase - 0.5));
}

float crt_grain(vec2 seed) {
	return fract(sin(dot(seed, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
}
