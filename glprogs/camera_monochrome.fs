#version 140

in vec2 v_texcoord;
out vec4 fragColor;

// u_fragmentMap0 linkt direct naar fragmentMap 0 in je .mtr bestand (_dynamic)
uniform sampler2D u_fragmentMap0;

void main() {
    // 1. Sample de live camerastream via de binnengekomen coördinaten
    vec4 cameraSample = texture(u_fragmentMap0, v_texcoord);

    // 2. Bereken de grijswaarde met de officiële luminantie-vector
    float gray = dot(cameraSample.rgb, vec3(0.299, 0.587, 0.114));

    // 3. Output de grijswaarde naar het scherm
    fragColor = vec4(vec3(gray), 1.0);
}


