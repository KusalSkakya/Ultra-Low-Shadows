#version 120

uniform sampler2D texture;

varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;

void main() {
    vec4 albedo = texture2D(texture, texcoord) * color;
    
    float torchLight = lmcoord.x; 
    float skyLight = lmcoord.y;   

    float totalLight = max(torchLight, skyLight);
    float shadowDepth = pow(totalLight, 2.2) + 0.05; 
    albedo.rgb *= shadowDepth;

    float dynamicTorch = torchLight * (1.0 - skyLight * 0.75);
    dynamicTorch = pow(dynamicTorch, 2.0); // Smoother falloff for a realistic glow
    
    vec3 warmGlow = vec3(1.0 + dynamicTorch * 0.22, 1.0 + dynamicTorch * 0.08, 1.0 - dynamicTorch * 0.15);
    albedo.rgb *= warmGlow;
    
    gl_FragData[0] = clamp(albedo, 0.0, 1.0);
}