shader_type canvas_item;
render_mode unshaded;

// Small world-fixed meshes keep the surface treatment away from UI and dry floors.
varying vec2 patch;
void vertex() {
	patch = COLOR.rg;
}
void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float d = length(at);
	float water = patch.x;
	float seed = patch.y;
	float time = fract(TIME * 0.27 + seed);
	float wave = mix(0.06, 0.96, time);
	float feather = max(fwidth(d), 0.016);
	float ring = 1.0 - smoothstep(feather, feather * 2.9, abs(d-wave));
	float echo = 1.0 - smoothstep(feather, feather * 2.3, abs(d-wave+0.15));
	float fade = smoothstep(0.0,0.13,time) * (1.0-smoothstep(0.38,0.93,time));
	float pool = (1.0 - smoothstep(0.34,1.0,d)) * (0.69+0.31*cos(at.y*6.0+at.x*2.5));
	float alpha = mix(pool*0.084, (ring + echo*0.38) * fade * 0.29,water);
	COLOR = vec4(mix(vec3(0.61,0.78,0.76),vec3(0.79,0.88,0.77),water),alpha);
}
