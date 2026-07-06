#version 120

varying vec2 texcoord;
uniform sampler2D colortex0;

uniform vec3 cameraPosition; 

void main() {
    vec3 color = texture2D(colortex0, texcoord).rgb;

    float playerY = cameraPosition.y; 

    float caveFactor = clamp((0.0 - playerY) / 30.0, 0.0, 1.0);

    float distFromCenter = distance(texcoord, vec2(0.5, 0.5));
    float vignette = smoothstep(0.8, 0.3, distFromCenter); 
    
    vec3 vignettedColor = color * vignette;
    color = mix(color, vignettedColor, caveFactor);

    gl_FragColor = vec4(color, 1.0);
}