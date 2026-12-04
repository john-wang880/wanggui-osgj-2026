shader_type canvas_item;
uniform bool foreground = false;
varying vec4 tint;
void vertex() { tint = COLOR; }
float light_at(vec3 c) { return dot(c, vec3(0.26, 0.57, 0.17)); }

void fragment() {
	vec4 px = texture(TEXTURE, UV) * tint;
	vec2 step_uv = TEXTURE_PIXEL_SIZE * 1.6;
	float tone = light_at(px.rgb);
	float edge = abs(tone - light_at(texture(TEXTURE, UV + vec2(step_uv.x, 0.0)).rgb * tint.rgb))
		+ abs(tone - light_at(texture(TEXTURE, UV + vec2(0.0, step_uv.y)).rgb * tint.rgb));
	float grain = fract(sin(dot(floor(FRAGCOORD.xy), vec2(17.13, 79.48))) * 4312.69);
	float shadow = pow(1.0 - clamp(tone, 0.0, 1.0), 1.6);
	float hatch = smoothstep(0.63, 0.88, fract((FRAGCOORD.x + FRAGCOORD.y * 0.63) * 0.22 + grain * 0.15));
	float graphite = clamp(min(edge, 0.6) * (foreground ? 1.4 : 0.60)
		+ shadow * (foreground ? 0.77 : 0.28) + hatch * shadow * 0.18 + grain * 0.025, 0.0, 0.98);
	vec3 paper = vec3(0.945, 0.906, 0.793);
	vec3 stain = mix(vec3(tone), px.rgb, 0.46);
	vec3 wash = mix(paper, stain, foreground ? 0.16 : 0.20);
	COLOR = vec4(mix(wash, vec3(0.19, 0.23, 0.20), graphite), px.a);
}
