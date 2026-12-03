shader_type canvas_item;
render_mode unshaded;

// Sparse atlas quads only. Window panes stay registered to their wooden bars;
// the short cuts on the water drift slightly across their painted reflections.
void vertex() {
	float water = COLOR.r;
	float depth = COLOR.g;
	float phase = COLOR.b * 6.28318;
	float tide = sin(TIME * 0.94 + phase + VERTEX.y * 0.014);
	float swell = sin(TIME * 1.51 + phase * 1.9 + VERTEX.x * 0.008);
	VERTEX.x += water * (0.65 + depth * 1.6) * (tide + swell * 0.27);
	VERTEX.y += water * (0.12 + depth * 0.42) * swell;
	float lamp = 0.88 + 0.066 * sin(TIME * 1.4 + phase) + 0.028 * sin(TIME * 3.1 + phase);
	float wave = 0.84 + 0.12 * tide + 0.036 * swell;
	COLOR = vec4(1.0, 1.0, 1.0, mix(lamp, wave, water));
}
