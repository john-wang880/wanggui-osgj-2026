shader_type canvas_item;
render_mode unshaded;
uniform float atlas_rows = 4.0;
varying vec4 tint;
void vertex() {
	tint = COLOR;
}
void fragment() {
	float height = 1.0-fract(UV.y*atlas_rows);
	float ripple = sin(UV.y/TEXTURE_PIXEL_SIZE.y*0.085 + TIME*1.8);
	vec2 uv = UV + vec2(TEXTURE_PIXEL_SIZE.x*ripple*(0.3+height*1.8),0.0);
	vec4 figure = texture(TEXTURE,uv);
	float luma = dot(figure.rgb,vec3(0.26,0.60,0.14));
	vec3 mirror = mix(figure.rgb,vec3(luma*0.70,luma*0.90,luma*0.88),0.55);
	float veil = (1.0-smoothstep(0.10,0.90,height))*(0.85+ripple*0.15);
	COLOR = vec4(mirror,figure.a*veil)*tint;
}
