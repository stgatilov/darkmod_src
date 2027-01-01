#version 140

#pragma tdm_include "tdm_utils.glsl"

in vec4 attr_Position;
in vec4 attr_TexCoord;

out vec2 v_texcoord;

// Values that are the same for every pixel in a frame
flat out vec3  v_wave;       // .x = freq1, .y = freq2, .z = strength
flat out float v_yOffset;    // scroll + jitter snap + hard sync jump
flat out float v_blackout;   // 1.0 = sync drop this frame
flat out vec2  v_flicker;    // .x = dip multiplier, .y = flash amount

uniform mat4 u_modelViewMatrix;
uniform mat4 u_projectionMatrix;

uniform vec4 u_localParam0;
uniform vec4 u_localParam1;
uniform vec4 u_localParam2;

float hash(float n) {
    return fract(sin(n) * 43758.5453123);
}

void main() {
    float time = u_localParam0.x;

    float mtrScroll      = u_localParam1.x;
    float mtrSyncChaos   = u_localParam1.y;
    float mtrFlickerInt  = u_localParam1.z;
    float mtrFlickerRand = u_localParam1.w;
    float mtrSignalChaos = u_localParam2.w;

    // Wave distortion
    float timeStep = floor(time * 8.0);
    float randWavelength = hash(timeStep + 7.4);
    float randAmplitude = hash(timeStep);
    float freq1 = (10.0 + mtrSyncChaos * 30.0) * (0.5 + randWavelength * 0.5);
    float freq2 = 35.0 + randWavelength * 20.0;
    float amplitude = (0.3 + 0.7 * sin(time * 7.0) * cos(time * 3.5)) * (0.5 + randAmplitude * 0.5);
    v_wave = vec3(freq1, freq2, mtrSyncChaos * 0.12 * amplitude);

    // Vertical scroll, snap and jump
    float currentFrame = floor(time * 12.0);
    v_yOffset = time * mtrScroll * 3.5;
    if (hash(currentFrame) < mtrSyncChaos) {
        v_yOffset += (hash(currentFrame + 5.23) - 0.5) * (mtrSyncChaos * 0.4);
    }
    float fastFrame = floor(time * 18.0);
    if (mtrSignalChaos > 0.0 && hash(fastFrame) < mtrSignalChaos * 0.4) {
        v_yOffset += hash(fastFrame + 9.1);
    }

    // Sync blackout
    float syncDropFrame = floor(time * 15.0);
    bool blackout = (mtrSignalChaos > 0.5) && (hash(syncDropFrame) < (mtrSignalChaos - 0.5) * 0.5);
    v_blackout = blackout ? 1.0 : 0.0;

    // Power supply flicker
    v_flicker = vec2(1.0, 0.0);
    if (mtrFlickerInt > 0.0) {
        float squareWave = sign(sin(time * 50.0 * 3.14159));
        float randomJump = hash(floor(time * 30.0)) * 2.0 - 1.0;
        float signal = mix(squareWave, randomJump, mtrFlickerRand);
        if (signal < 0.0) {
            v_flicker.x = clamp(1.0 + signal * mtrFlickerInt, 0.0, 1.0);
        } else {
            v_flicker.y = clamp(signal * mtrFlickerInt, 0.0, 1.0);
        }
    }

    v_texcoord = vec2(1.0 - attr_TexCoord.x, 1.0 - attr_TexCoord.y);
    gl_Position = objectPosToClip(attr_Position, u_modelViewMatrix, u_projectionMatrix);
}
