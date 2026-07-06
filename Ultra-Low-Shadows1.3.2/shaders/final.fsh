#version 120

varying vec2 texcoord;
uniform sampler2D colortex0;

uniform vec3 cameraPosition; 

void main() {
    vec3 color = texture2D(colortex0, texcoord).rgb;

    // Disabled buggy cave blindness that can cause black screens in the Nether
    float caveFactor = 0.0; 

    float distFromCenter = distance(texcoord, vec2(0.5, 0.5));
    float vignette = smoothstep(0.8, 0.3, distFromCenter); 
    
    vec3 vignettedColor = color * vignette;
    color = mix(color, vignettedColor, caveFactor);

    gl_FragColor = vec4(color, 1.0);
}