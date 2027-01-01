#version 140

in vec2 v_texcoord;
flat in float v_gain;
flat in vec2  v_tint;
flat in float v_barRes;
flat in float v_vigScale;
flat in float v_vigEdge;
out vec4 fragColor;

uniform sampler2D u_fragmentMap0;

uniform vec4 u_localParam0;
uniform vec4 u_localParam2;
uniform vec4 u_localParam3;

float analogNoise(vec2 co, float t) {
    return fract(sin(dot(co + vec2(t * 0.13, t * 0.74), vec2(12.9898, 78.233))) * 43758.5453);
}

void main() {
    float time       = u_localParam0.x;
    float saturation = u_localParam0.z;
    float noiseInt   = u_localParam2.x;
    float chaos      = u_localParam2.y;
    float barInt     = u_localParam2.z; // 0 when not set in the material
    float vigInt     = u_localParam3.x;

    // Image
    vec3 color = vec3(0.0);
    if (v_gain > 0.0) {
        vec3 feed = texture(u_fragmentMap0, v_texcoord).rgb;
        float gray = dot(feed, vec3(0.299, 0.587, 0.114));
        color = mix(vec3(gray), feed, saturation) * v_gain;
    }

    // Whiteness and flicker
    color = color * v_tint.x + v_tint.y;

    // Static noise
    if (noiseInt > 0.0) {
        float noise = analogNoise(v_texcoord * 512.0, time * 60.0);
        color = clamp(color + (noise - 0.5) * noiseInt, 0.0, 1.0);
    }

    // Hum bars
    if (barInt > 0.0) {
        float signal = 0.0;
        if (chaos != 1.0) {
            signal = (sin(v_texcoord.y * (v_barRes * 0.5) - time * 2.0) * 0.25 + 0.5) * (1.0 - chaos);
        }
        if (chaos != 0.0) {
            float row = floor(v_texcoord.y * v_barRes) / v_barRes;
            signal += analogNoise(vec2(1.0, row), time * 20.0) * chaos;
        }
        color *= mix(1.0, smoothstep(0.1, 0.9, signal), barInt);
    }

    // Vignette
    if (vigInt > 0.0) {
        vec2 v = v_texcoord * (1.0 - v_texcoord.yx);
        float mask = smoothstep(0.0, v_vigEdge, v.x * v.y * v_vigScale);
        color *= mix(1.0, mask, vigInt);
    }

    fragColor = vec4(color, 1.0);
}
