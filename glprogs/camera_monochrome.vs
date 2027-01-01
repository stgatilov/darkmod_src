#version 140

#pragma tdm_include "tdm_utils.glsl"

in vec4 attr_Position;
in vec4 attr_TexCoord;

out vec2 v_texcoord;

uniform mat4 u_modelViewMatrix;
uniform mat4 u_projectionMatrix;

void main() {
    // We spiegelen nu zowel de X-as (1.0 - x) als de Y-as (1.0 - y)
    // Hierdoor klopt de oriëntatie en de spiegeling in de moderne renderer weer perfect
    v_texcoord = vec2(1.0 - attr_TexCoord.x, 1.0 - attr_TexCoord.y);
    
    // Gebruik de officiële TDM-functie om de positie te berekenen
    gl_Position = objectPosToClip(attr_Position, u_modelViewMatrix, u_projectionMatrix);
}

