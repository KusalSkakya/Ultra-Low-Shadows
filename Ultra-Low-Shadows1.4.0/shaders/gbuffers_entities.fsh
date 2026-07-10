#version 120

#define DMG_RED 1.0 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define DMG_GREEN 0.1 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]
#define DMG_BLUE 0.1 // [0.0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1.0]

uniform sampler2D texture;
uniform int worldTime; 
uniform mat4 gbufferModelViewInverse;
uniform vec4 entityColor;

varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;
varying vec3 viewNormal; 
varying vec3 celestialVector; 

void main() {
    // Fetch base block/item colors
    vec4 albedo = texture2D(texture, texcoord) * color;
    vec3 worldNormal = normalize((gbufferModelViewInverse * vec4(viewNormal, 0.0)).xyz);
    
    float vanillaShading = 1.0;
    if (worldNormal.y < -0.5) vanillaShading = 0.5;
    else if (abs(worldNormal.z) > 0.5) vanillaShading = 0.8;
    else if (abs(worldNormal.x) > 0.5) vanillaShading = 0.6;
    albedo.rgb /= vanillaShading; 
    
    // Read Minecraft's lightmaps
    float torchLight = lmcoord.x; 
    float skyLight = lmcoord.y;   
    
    float timeAngle = float(worldTime) * 0.000261799;
    float timeWave = sin(timeAngle);
    float dayFactor = smoothstep(-0.2, 0.2, timeWave); 
    
    // Smooth diffuse sunlight/moonlight angles
    float smoothDiffuse = abs(dot(worldNormal, celestialVector));
    float directionalShadow = mix(0.92, 0.78, smoothDiffuse);
    
    // THE SMART FOG-SIGNATURE DETECTOR
    float maxFogColor = max(gl_Fog.color.r, max(gl_Fog.color.g, gl_Fog.color.b));
    float ambientFloor = 0.34; 
    
    if (dayFactor <= 0.5) {
        if (maxFogColor > 0.08) {
            ambientFloor = 0.44; 
        } else {
            ambientFloor = 0.18; 
        }
    }
    
    // Smooth Out the Shadows
    float adjustedSkyLight = skyLight * mix(0.30, 1.0, dayFactor);
    float lightMapBrightness = max(torchLight, adjustedSkyLight);
    
    float shadow = pow(lightMapBrightness, 1.2) + ambientFloor;
    shadow = clamp(shadow, ambientFloor, 1.0); 

    albedo.rgb *= directionalShadow;
    albedo.rgb *= shadow;
    
    // Torches, Glowstone, & Lava Glow
    float dynamicTorch = torchLight * (1.0 - skyLight * 0.6);
    dynamicTorch = pow(dynamicTorch, 2.0);
    vec3 warmGlow = vec3(1.0 + dynamicTorch * 0.18, 1.0 + dynamicTorch * 0.06, 1.0 - dynamicTorch * 0.12);
    albedo.rgb *= warmGlow;

    float fogStart = 64.0; 
    float fogEnd = 160.0;  
    float fogFactor = clamp((gl_FogFragCoord - fogStart) / (fogEnd - fogStart), 0.0, 1.0);
    albedo.rgb = mix(albedo.rgb, gl_Fog.color.rgb, fogFactor * 0.30); 

    // THE ANTI-DARKNESS FAILSAFE
    vec3 rawTexture = (texture2D(texture, texcoord) * color).rgb;
    albedo.rgb = max(albedo.rgb, rawTexture * 0.6);

    // CUSTOM DAMAGE FLASH
    if (entityColor.a > 0.0) {
        // The shader menu will automatically replace these variables 
        // with whatever numbers the player selected!
        vec3 customFlashColor = vec3(DMG_RED, DMG_GREEN, DMG_BLUE); 
        
        albedo.rgb = mix(albedo.rgb, customFlashColor, entityColor.a);
    }
    
    // Final Output Clamped
    gl_FragData[0] = clamp(albedo, 0.0, 1.0);
}