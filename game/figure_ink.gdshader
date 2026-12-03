shader_type canvas_item;
render_mode unshaded;

// The same ink covers every direction of a resident's walk cycle. Keep the
// cut lines fixed to the painted figure so its clothes stay still as it walks.
varying vec4 vertex_tint;
void vertex() {
    vertex_tint = COLOR;
}

void fragment() {
    vec4 photo = texture(TEXTURE, UV);
    vec3 rgb = photo.rgb;
    if (TEXTURE_PIXEL_SIZE.x < 0.004 && TEXTURE_PIXEL_SIZE.y < 0.006) {
        float value = dot(rgb, vec3(0.27, 0.62, 0.11));
        float ochre = smoothstep(0.065, 0.29, rgb.r - rgb.b);
        float cinnabar = smoothstep(0.07, 0.21, rgb.r - rgb.g)
                       * (1.0 - smoothstep(0.53, 0.76, value));
        float foliage = smoothstep(-0.025, 0.10, rgb.g - rgb.r);
        vec3 shadow = mix(vec3(0.09, 0.18, 0.26), vec3(0.28, 0.17, 0.18), ochre);
        vec3 mid = mix(vec3(0.25, 0.44, 0.56), vec3(0.42, 0.53, 0.47), foliage);
        mid = mix(mid, vec3(0.66, 0.44, 0.26), ochre);
        mid = mix(mid, vec3(0.72, 0.32, 0.24), cinnabar * 0.72);
        vec3 light = mix(vec3(0.69, 0.77, 0.76), vec3(0.91, 0.74, 0.52), ochre);
        vec3 print_color = mix(vec3(0.055, 0.105, 0.16), shadow, smoothstep(0.07, 0.18, value));
        print_color = mix(print_color, mid, smoothstep(0.26, 0.44, value));
        print_color = mix(print_color, light, smoothstep(0.48, 0.69, value));
        print_color = mix(print_color, vec3(0.99, 0.91, 0.74), smoothstep(0.72, 0.91, value));
        // Retain fine eyes, fingers and printed fabric between adjacent ink values.
        rgb = mix(print_color, rgb, 0.16);
    }
    COLOR = vec4(rgb, photo.a) * vertex_tint;
}
