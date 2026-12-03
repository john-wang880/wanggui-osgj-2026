shader_type canvas_item;
render_mode unshaded;

// This material belongs exclusively to the background sprite.
varying vec4 paint_modulate;

void vertex() {
    paint_modulate = COLOR;
}

float brightness(vec3 pigment) {
    return dot(pigment, vec3(0.24, 0.64, 0.12));
}

void fragment() {
    vec4 plate = texture(TEXTURE, UV);
    vec3 base = plate.rgb;
    if (TEXTURE_PIXEL_SIZE.x < 0.002 && TEXTURE_PIXEL_SIZE.y < 0.003 && plate.a > 0.96) {
        float value = brightness(base);
        float span = max(base.r, max(base.g,base.b)) - min(base.r, min(base.g,base.b));
        float paper = smoothstep(0.45, 0.90, value);
        float recess = 1.0 - smoothstep(0.06, 0.60, value);
        float mineral = smoothstep(-0.07, 0.19, base.g - base.r);
        float timber = smoothstep(0.03, 0.32, base.r - base.b);
        vec3 color = mix(vec3(value), base, 0.79);
        color += paper * vec3(0.039, 0.032, 0.024);
        color += recess * vec3(-0.010, 0.020, 0.027);
        color += mineral * (0.36 + 0.64 * span) * vec3(-0.038, 0.016, 0.044);
        color += timber * (1.0 - recess) * vec3(0.029, 0.002, -0.018);
        // Reinforce the dark side of existing ink contours without outlining silhouettes.
        vec2 step_uv = TEXTURE_PIXEL_SIZE * 1.25;
        float side = max(brightness(texture(TEXTURE, UV + vec2(step_uv.x, 0.0)).rgb),
                         brightness(texture(TEXTURE, UV + vec2(0.0, step_uv.y)).rgb));
        float edge = smoothstep(0.026, 0.24, side - value) * (1.0 - 0.55 * paper);
        vec3 ink = min(color, color * vec3(0.49, 0.58, 0.62) + vec3(0.004, 0.006, 0.007));
        color = mix(color, ink, edge * 0.50);
        // Retain the paper highlights.
        base = mix(color, base, smoothstep(0.91, 0.98, value) * (1.0 - smoothstep(0.00, 0.06, span)));
    }
    COLOR = vec4(base, plate.a) * paint_modulate;
}
