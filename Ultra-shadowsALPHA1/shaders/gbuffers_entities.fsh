#version 120

uniform sampler2D texture;
uniform vec4 entityColor;

varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;

void main() {
    vec4 albedo = texture2D(texture, texcoord) * color;
    albedo.rgb = mix(albedo.rgb, entityColor.rgb, entityColor.a);
    
    float torchFactor = lmcoord.x;
    albedo.r += torchFactor * 0.16;
    albedo.g += torchFactor * 0.06;
    albedo.b -= torchFactor * 0.10;
    
    gl_FragData[0] = clamp(albedo, 0.0, 1.0);
}