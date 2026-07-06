#version 120

uniform sampler2D texture;

varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;

void main() {
    vec4 albedo = texture2D(texture, texcoord) * color;
    
    float torchFactor = lmcoord.x; 
    float skyFactor = lmcoord.y;   
    
    // Keep torches perfectly balanced during broad daylight
    float dynamicTorch = torchFactor * (1.0 - skyFactor * 0.75);
    
    // --- THE ANTI-RAVE FILTER ---
    // Cubing the value (power of 3) filters out faint ambient block light.
    // Faint lichen light (0.4) becomes a tiny 0.06 (normal color).
    // Bright torch light (0.95) stays strong at 0.85 (vibrant teal!).
    dynamicTorch = pow(dynamicTorch, 3.0);
    
    // Apply our balanced teal glow to the isolated bright light sources
    vec3 tealGlow = vec3(1.0 - dynamicTorch * 0.28, 1.0 + dynamicTorch * 0.45, 1.0 + dynamicTorch * 0.95);
    albedo.rgb *= tealGlow;
    
    gl_FragData[0] = clamp(albedo, 0.0, 1.0);
}