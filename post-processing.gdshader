
shader_type canvas_item;

uniform sampler2D screen_texture :
    hint_screen_texture, filter_nearest;

uniform float pixel_size : hint_range(1.0, 4.0, 0.1) = 2.0;
uniform float chromatic_aberration_strength : hint_range(0.0, 0.1, 0.001) = 0.005;
uniform float chromatic_aberration_edge_falloff : hint_range(0.5, 5.0, 0.1) = 1.0;

void fragment() {
    // Pixelation
    vec2 pixel_uv = SCREEN_UV;
    vec2 pixelated_size = SCREEN_PIXEL_SIZE * pixel_size;

    pixel_uv = floor(pixel_uv / pixelated_size)
        * pixelated_size + pixelated_size * 0.5;

    // Chromatic aberration
    vec2 dir = pixel_uv * 2.0 - 1.0;
    float dist_from_center = length(dir);

    vec2 offset = dir
        * pow(dist_from_center, chromatic_aberration_edge_falloff)
        * chromatic_aberration_strength;

    float r = texture(screen_texture, pixel_uv + offset).r;
    float g = texture(screen_texture, pixel_uv).g;
    float b = texture(screen_texture, pixel_uv - offset).b;

    vec4 color = vec4(r, g, b, 1.0);

    // Vignette
    float vignette = smoothstep(0.7, 1.8, dist_from_center);
    color.rgb *= 1.0 - vignette;

    COLOR = color;
}
