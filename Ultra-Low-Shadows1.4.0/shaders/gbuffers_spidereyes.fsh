#version 120

#define RGB_EYES // [true false]

uniform sampler2D texture;
uniform float frameTimeCounter; 

varying vec2 texcoord;
varying vec4 color;

void main() {
    vec4 albedo = texture2D(texture, texcoord) * color;

    // Discard the transparent background of the eye texture 
    if (albedo.a < 0.1) {
        discard;
    }

    // Check if the player turned the option ON
    #ifdef RGB_EYES
        float r = (sin(frameTimeCounter * 3.0) + 1.0) * 0.5;
        float g = (sin(frameTimeCounter * 3.0 + 2.0) + 1.0) * 0.5;
        float b = (sin(frameTimeCounter * 3.0 + 4.0) + 1.0) * 0.5;
        albedo.rgb = vec3(r, g, b);
    #else
        albedo.rgb *= 1.5; 
    #endif

    gl_FragData[0] = albedo;
}