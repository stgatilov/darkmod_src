#version 140

in vec2 v_texcoord;
flat in vec3  v_wave;
flat in float v_yOffset;
flat in float v_blackout;
flat in vec2  v_flicker;
out vec4 fragColor;

uniform sampler2D u_fragmentMap0;

uniform vec4 u_localParam0;
uniform vec4 u_localParam1;
uniform vec4 u_localParam2;
uniform vec4 u_localParam3;

float hash(float n) {
    return fract(sin(n) * 43758.5453123);
}

float analogNoise(vec2 co, float t) {
    return fract(sin(dot(co.xy + vec2(t * 0.13, t * 0.74), vec2(12.9898, 78.233))) * 43758.5453);
}

void main() {
    float time            = u_localParam0.x;
    float mtrSaturation   = u_localParam0.y;
    float mtrDarkness     = u_localParam0.z;
    float mtrWhiteness    = u_localParam0.w;
    float mtrSyncChaos    = u_localParam1.y;
    float mtrNoiseInt     = u_localParam2.x;
    float mtrBarInt       = u_localParam2.y;
    float mtrBarSize      = u_localParam2.z;
    float mtrSignalChaos  = u_localParam2.w;
    float mtrLensBulge    = u_localParam3.x;
    float mtrVignetteInt  = u_localParam3.y;
    float mtrVignetteSoft = u_localParam3.z;
    float mtrVignetteSize = u_localParam3.w;

    vec2 uv = v_texcoord;

    // Lens bulge
    if (mtrLensBulge > 0.0) {
        vec2 c = uv - 0.5;
        uv = c * (1.0 + dot(c, c) * (mtrLensBulge * 0.45)) + 0.5;
    }

    // Wave distortion
    if (mtrSyncChaos > 0.0) {
        float wave1 = sin(uv.y * v_wave.x + time * 15.0);
        float wave2 = cos(uv.y * v_wave.y - time * 28.0) * 0.4;
        float wave3 = sin(uv.y * 2.0 + time * 2.0) * 0.6;
        uv.x += (wave1 + wave2 + wave3) * v_wave.z;
    }

    // Line tearing
    if (mtrSignalChaos > 0.1) {
        float sliceFrame = floor(time * 20.0);
        float lineNoise = analogNoise(vec2(floor(uv.y * mix(60.0, 10.0, mtrBarSize)), 1.0), sliceFrame);
        if (lineNoise < mtrSignalChaos * 0.6) {
            uv.x += (hash(floor(uv.y * 15.0) + sliceFrame) - 0.5) * (mtrSignalChaos * 0.35);
        }
    }

    // Vertical scroll, snap and jump
    uv.y = fract(uv.y + v_yOffset);

    // Camera feed
    vec3 color = vec3(0.0);
    if (mtrDarkness > 0.0 && v_blackout < 0.5) {
        vec3 feed = texture(u_fragmentMap0, uv).rgb;
        float gray = dot(feed, vec3(0.299, 0.587, 0.114));
        color = mix(vec3(gray), feed, mtrSaturation) * mtrDarkness;
    }

    // Whiteness and flicker
    color = mix(color, vec3(1.0), mtrWhiteness);
    color = mix(color * v_flicker.x, vec3(1.0), v_flicker.y);

    // Static noise
    if (mtrNoiseInt > 0.0) {
        float noise = analogNoise(v_texcoord * 512.0, time * 60.0);
        color = clamp(color + (noise - 0.5) * mtrNoiseInt, 0.0, 1.0);
    }

    // Hum bars
    if (mtrBarInt > 0.0) {
        float res = mix(250.0, 8.0, mtrBarSize);
        float signal = sin(v_texcoord.y * (res * 0.5) - time * 2.0) * 0.25 + 0.5;
        if (mtrSignalChaos > 0.0) {
            float staticBars = analogNoise(vec2(1.0, floor(v_texcoord.y * res) / res), time * 20.0);
            signal = mix(signal, staticBars, mtrSignalChaos);
        }
        color *= mix(1.0, smoothstep(0.1, 0.9, signal), mtrBarInt);
    }

    // Vignette
    if (mtrVignetteInt > 0.0) {
        vec2 v = v_texcoord * (1.0 - v_texcoord.yx);
        float factor = v.x * v.y * mix(25.0, 2.5, mtrVignetteSize);
        float mask = smoothstep(0.0, mix(0.05, 0.95, mtrVignetteSoft), factor);
        color *= mix(1.0, mask, mtrVignetteInt);
    }

    fragColor = vec4(color, 1.0);
}
