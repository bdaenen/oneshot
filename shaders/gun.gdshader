shader_type canvas_item;

uniform float width : hint_range(0.01, 1.0) = 0.12;
uniform float intensity : hint_range(0.0, 3.0) = 1.5;

uniform float swipe_duration : hint_range(0.1, 5.0) = 0.8;
uniform float pause_duration : hint_range(0.0, 5.0) = 2.5;

uniform vec4 metal_tint : source_color = vec4(0.85, 0.9, 1.0, 1.0);

void fragment() {
    vec4 tex = texture(TEXTURE, UV);

    float total_cycle = swipe_duration + pause_duration;
    float cycle_time = mod(TIME, total_cycle);

    float band = 0.0;

    if (cycle_time < swipe_duration) {

        // 0 → 1 during swipe
        float progress = cycle_time / swipe_duration;

        // Travel distance extended by width on both sides
        float travel = 1.0 + width * 2.0;

        // Position of highlight center
        float center = progress * travel - width;

        // Distance from highlight center
        float dist = abs(UV.x - center);

        band = smoothstep(width, 0.0, dist);

        // Sharper metallic core
        band = pow(band, 3.0);
    }

    vec3 boosted = tex.rgb * (1.0 + band * intensity);
    vec3 tinted = mix(boosted, metal_tint.rgb * boosted, 0.4);

    COLOR = vec4(tinted, tex.a);
}