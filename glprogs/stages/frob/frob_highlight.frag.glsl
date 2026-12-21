/*****************************************************************************
The Dark Mod GPL Source Code

This file is part of the The Dark Mod Source Code, originally based
on the Doom 3 GPL Source Code as published in 2011.

The Dark Mod Source Code is free software: you can redistribute it
and/or modify it under the terms of the GNU General Public License as
published by the Free Software Foundation, either version 3 of the License,
or (at your option) any later version. For details, see LICENSE.TXT.

Project: The Dark Mod (http://www.thedarkmod.com/)

******************************************************************************/
#version 330

in vec2 var_TexCoord;
in vec3 var_WorldNormal;
out vec4 draw_Color;

uniform sampler2D u_diffuse;
uniform vec4 u_color;
uniform vec4 u_colorAdd;

uniform float u_alphaTest;
uniform sampler2D u_ssao;
uniform samplerCube u_ambientWorldDiffuseCubeMap;
uniform vec2 u_renderResolution;
uniform float u_lightingStrength;

void main() {
	vec4 diffuse = texture(u_diffuse, var_TexCoord);
	if (u_alphaTest >= 0) {
		if (diffuse.a <= u_alphaTest)
			discard;
	}
	// Sample the exact ambient-world diffuse response used by ambient interactions.
	vec3 ambientWorld = texture( u_ambientWorldDiffuseCubeMap, normalize( var_WorldNormal ) ).rgb;
	vec2 screenUV = gl_FragCoord.xy / max( u_renderResolution, vec2( 1.0 ) );
	float ao = texture( u_ssao, screenUV ).r;
	float strength = clamp( u_lightingStrength, 1.0, 8.0 );
	// Raising the exponent repeatedly multiplies each sample by itself:
	// 1 = linear, 2 = sample squared, 3 = sample cubed, etc.
	vec3 ambientMod = pow( max( ambientWorld, vec3( 0.0 ) ), vec3( strength ) );
	float aoMod = pow( clamp( ao, 0.0, 1.0 ), strength );
	// Slightly lower the base frob brightness so the lighting modulation reads clearly.
	draw_Color.rgb = ( u_color.rgb * diffuse.rgb + u_colorAdd.rgb ) * 0.85 * ambientMod * aoMod;
	draw_Color.a = diffuse.a;
}
