
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

uniform float chromatic_aberration_strength : hint_range(0.0, 0.1, 0.001) = 0.005;
uniform float chromatic_aberration_edge_falloff : hint_range(0.5, 5.0, 0.1) = 1.0;
uniform float blur_intensity: hint_range(0.0, 1.0) = 0.5;
uniform float viginette_start: hint_range(0.0, 2.0) = 0.7;
uniform float viginette_end: hint_range(0.0, 2.0) = 1.8;

void fragment() {
    // Chromatic aberration
    vec2 dir = UV * 2.0 - 1.0;
    float dist_from_center = length(dir);

    vec2 offset = dir
        * pow(dist_from_center, chromatic_aberration_edge_falloff)
        * chromatic_aberration_strength;

    float r = texture(screen_texture, UV + offset, blur_intensity).r;
    float g = texture(screen_texture, UV, blur_intensity).g;
    float b = texture(screen_texture, UV - offset, blur_intensity).b;

    vec4 color = vec4(r, g, b, 1.0);

    // Vignette
    float vignette = smoothstep(viginette_start, viginette_end, dist_from_center);
    color.rgb *= 1.0 - vignette;

    COLOR = color;
}