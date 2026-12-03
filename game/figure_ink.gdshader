shader_type canvas_item;
render_mode unshaded;

varying vec4 figure_tint;
void vertex() {
	figure_tint = COLOR;
}
void fragment() {
	vec4 paint = texture(TEXTURE, UV);
	float value = dot(paint.rgb,vec3(0.24,0.63,0.13));
	// Diffuse light fills the linen shadows. Warm highlights retain the skin paint.
	float shade = 1.0 - smoothstep(0.06,0.65,value);
	vec3 lit = paint.rgb*(1.0-0.040*shade) + vec3(0.007,0.022,0.020)*shade;
	lit += vec3(0.022,0.013,0.004)*smoothstep(0.44,0.91,value);
	COLOR = vec4(lit,paint.a)*figure_tint;
}
