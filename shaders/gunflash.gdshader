shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

uniform vec2 gun_uv = vec2(0.5, 0.5);          // gun position in SCREEN_UV
uniform vec2 gun_dir_uv = vec2(1.0, 0.0);      // forward direction in screen-space
uniform float flash : hint_range(0.0, 1.0) = 0.0;

// Optional shaping
uniform float edge_softness_deg : hint_range(0.0, 30.0) = 30.0; // soften cone boundary
uniform float max_strength : hint_range(0.0, 1.0) = 1.0;       // overall desat strength

// 300° forward cone => exclude a 60° wedge behind the gun.
// That means: affect pixels whose angle from forward <= 150°.
const float CONE_HALF_ANGLE_DEG = 150.0;
const float flash_brightness = 0.7;

float luminance(vec3 c) {
    // perceptual-ish luma
    return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
    vec2 uv = SCREEN_UV;
    vec4 src = texture(screen_tex, uv);

    // Vector from gun to this pixel in screen UV space
    vec2 v = uv - gun_uv;

    // If pixel is exactly at gun position, avoid NaNs
    float vlen = length(v);
    if (vlen < 1e-6 || flash <= 0.0) {
        COLOR = src;
    } else {
        vec2 vdir = v / vlen;

        // Ensure direction is normalized (in case the uniform isn't)
        vec2 fwd = normalize(gun_dir_uv);

        // Angle test via dot product
        float d = dot(vdir, fwd);

        // Hard threshold for 150°
        float cone_angle = CONE_HALF_ANGLE_DEG - (CONE_HALF_ANGLE_DEG * (1.0 - flash));
        float cos_hard = cos(radians(cone_angle));

        // Soft edge: blend over a few degrees near the boundary
        float cos_soft = cos(radians(cone_angle + edge_softness_deg));

        // d==1: perfectly forward, d==-1: perfectly backward
        // We want:
        // - fully affected when d >= cos_hard
        // - fully unaffected when d <= cos_soft
        // (note cos_soft < cos_hard because angle is larger)
        float cone_mask = smoothstep(cos_soft, cos_hard, d);

        // Desaturate to monochrome
        float lum = luminance(src.rgb);
        vec3 mono = vec3(lum);

        // Final amount
        float amount = clamp(flash * max_strength, 0.0, 1.0) * cone_mask;
        
        if (flash > 0.90) {
            vec3 inverted = vec3(1.0 - src.r, 1.0 - src.g, 1.0 - src.b);
            // COLOR = vec4(mix(src.rgb, inverted, cone_mask), src.a);
            COLOR = vec4(inverted * cone_mask, flash_brightness);
        } else {
            COLOR = vec4(mix(src.rgb, mono, amount), src.a);
        }
    }
}