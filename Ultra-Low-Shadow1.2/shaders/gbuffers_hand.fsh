#version 120

uniform sampler2D texture;
uniform int worldTime; 
uniform mat4 gbufferModelViewInverse;

varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;
varying vec3 viewNormal; 
varying vec3 celestialVector; 

void main() {
    vec4 albedo = texture2D(texture, texcoord) * color;
    vec3 worldNormal = normalize((gbufferModelViewInverse * vec4(viewNormal, 0.0)).xyz);
    
    float vanillaShading = 1.0;
    if (worldNormal.y < -0.5) vanillaShading = 0.5;
    else if (abs(worldNormal.z) > 0.5) vanillaShading = 0.8;
    else if (abs(worldNormal.x) > 0.5) vanillaShading = 0.6;
    albedo.rgb /= vanillaShading; 
    
    float torchLight = lmcoord.x; 
    float skyLight = lmcoord.y;   
    
    float timeAngle = float(worldTime) * 0.000261799;
    float timeWave = sin(timeAngle);
    float dayFactor = smoothstep(-0.2, 0.2, timeWave);
    
    float smoothDiffuse = abs(dot(worldNormal, celestialVector));
    float directionalShadow = mix(0.88, 0.74, smoothDiffuse);
    
    float maxFogColor = max(gl_Fog.color.r, max(gl_Fog.color.g, gl_Fog.color.b));
    float ambientFloor = 0.32; 
    
    if (dayFactor <= 0.5) {
        if (maxFogColor > 0.08) {
            ambientFloor = 0.60; 
        } else {
            ambientFloor = 0.14; 
        }
    }
    
    float adjustedSkyLight = skyLight * mix(0.25, 1.0, dayFactor);
    float lightMapBrightness = max(torchLight, adjustedSkyLight);
    
    float shadow = pow(lightMapBrightness, 1.2) + ambientFloor;
    shadow = clamp(shadow, ambientFloor, 1.0); 
    
    albedo.rgb *= directionalShadow;
    albedo.rgb *= shadow;
    
    float dynamicTorch = torchLight * (1.0 - skyLight * 0.6);
    dynamicTorch = pow(dynamicTorch, 2.0);
    vec3 warmGlow = vec3(1.0 + dynamicTorch * 0.18, 1.0 + dynamicTorch * 0.06, 1.0 - dynamicTorch * 0.12);
    albedo.rgb *= warmGlow;
    
    float fogStart = 64.0; 
    float fogEnd = 160.0;  
    float fogFactor = clamp((gl_FogFragCoord - fogStart) / (fogEnd - fogStart), 0.0, 1.0);
    albedo.rgb = mix(albedo.rgb, gl_Fog.color.rgb, fogFactor * 0.30); 
    
    gl_FragData[0] = clamp(albedo, 0.0, 1.0);
}x