#version 140

#pragma tdm_include "tdm_utils.glsl"

in vec4 attr_Position;
in vec4 attr_TexCoord;

out vec2 v_texcoord;

// Values that are the same for every pixel of the screen
flat out float v_gain;     // feed brightness, 0 = skip the texture read
flat out vec2  v_tint;     // x = multiply, y = add (whiteness + flicker)
flat out float v_barRes;
flat out float v_vigScale;
flat out float v_vigEdge;

uniform mat4 u_modelViewMatrix;
uniform mat4 u_projectionMatrix;

uniform vec4 u_localParam0;
uniform vec4 u_localParam1;
uniform vec4 u_localParam2;
uniform vec4 u_localParam3;

float hash(float n) {
    return fract(sin(n) * 43758.5453123);
}

void main() {
    float time          = u_localParam0.x;
    float fiftyHertzSin = u_localParam0.y;
    float flickerInt    = u_localParam1.x;
    float flickerRand   = u_localParam1.y;
    float darkness      = u_localParam1.z;
    float whiteness     = u_localParam1.w;
    float signalChaos   = u_localParam2.y;

    bool blackout = (signalChaos > 0.5) && (hash(floor(time * 15.0)) < (signalChaos - 0.5) * 0.5);
    v_gain = (darkness > 0.0 && !blackout) ? darkness : 0.0;

    vec2 tint = vec2(1.0 - whiteness, whiteness);
    if (flickerInt > 0.0) {
        float randomJump = hash(floor(time * 30.0)) * 2.0 - 1.0;
        float signal = mix(sign(fiftyHertzSin), randomJump, flickerRand);
        if (signal < 0.0) {
            tint *= clamp(1.0 + signal * flickerInt, 0.0, 1.0);
        } else {
            float a = clamp(signal * flickerInt, 0.0, 1.0);
            tint = tint * (1.0 - a) + vec2(0.0, a);
        }
    }
    v_tint = tint;

    v_barRes   = mix(250.0, 8.0, u_localParam2.w);
    v_vigScale = mix(25.0, 2.5, u_localParam3.z);
    v_vigEdge  = mix(0.05, 0.95, u_localParam3.y);

    // Mirror the texture coordinates to match modern TDM screen orientation
    v_texcoord = 1.0 - attr_TexCoord.xy;

    gl_Position = objectPosToClip(attr_Position, u_modelViewMatrix, u_projectionMatrix);
}
