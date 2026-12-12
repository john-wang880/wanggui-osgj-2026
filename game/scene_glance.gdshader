shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 focus = vec2(0.5);
uniform float lens_shift = 0.16;
void fragment() {
	vec2 offset = UV - focus;
	float radius = length(offset * vec2(960.0, 540.0));
	float glass = 1.0 - smoothstep(53.0, 99.0, radius);
	vec2 ratio = vec2(dFdx(SCREEN_UV.x)/dFdx(UV.x), dFdy(SCREEN_UV.y)/dFdy(UV.y));
	vec3 paint = textureLod(scene, SCREEN_UV, 0.0).rgb;
	vec3 detail = textureLod(scene, SCREEN_UV - lens_shift * offset * ratio, 0.0).rgb;
	float grey = dot(paint, vec3(0.26, 0.55, 0.19));
	vec3 shade = mix(paint, vec3(grey), 0.27) * vec3(0.63, 0.68, 0.68);
	vec3 surroundings = mix(paint,shade,smoothstep(80.0,154.0,radius));
	COLOR = vec4(mix(surroundings, detail, glass), 1.0);
}
