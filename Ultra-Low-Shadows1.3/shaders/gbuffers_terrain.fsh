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
    // Fetch base block/item colors
    vec4 albedo = texture2D(texture, texcoord) * color;
    vec3 worldNormal = normalize((gbufferModelViewInverse * vec4(viewNormal, 0.0)).xyz);
    
    // 1. Remove harsh vanilla directional snapping
    float vanillaShading = 1.0;
    if (worldNormal.y < -0.5) vanillaShading = 0.5;
    else if (abs(worldNormal.z) > 0.5) vanillaShading = 0.8;
    else if (abs(worldNormal.x) > 0.5) vanillaShading = 0.6;
    albedo.rgb /= vanillaShading; 
    
    // Read Minecraft's lightmaps
    float torchLight = lmcoord.x; 
    float skyLight = lmcoord.y;   
    
    // 2. Day / Night Clock Calculations
    float timeAngle = float(worldTime) * 0.000261799;
    float timeWave = sin(timeAngle);
    float dayFactor = smoothstep(-0.2, 0.2, timeWave); // 1.0 = Day, 0.0 = Night
    
    // Smooth diffuse sunlight/moonlight angles
    float smoothDiffuse = abs(dot(worldNormal, celestialVector));
    float directionalShadow = mix(0.92, 0.78, smoothDiffuse);
    
    // 3. ---> THE SMART FOG-SIGNATURE DETECTOR <---
    // We check how bright the fog is to tell the Nether apart from Overworld Night.
    float maxFogColor = max(gl_Fog.color.r, max(gl_Fog.color.g, gl_Fog.color.b));
    
    // Default baseline for Overworld Day
    float ambientFloor = 0.34; 
    
    if (dayFactor <= 0.5) {
        // It's nighttime according to the game clock.
        if (maxFogColor > 0.08) {
            // THE NETHER: The fog is still bright and colored! Keep it bright like vanilla.
            ambientFloor = 0.44; 
        } else {
            // OVERWORLD NIGHT: The fog is dark. Drop the floor so it feels like night.
            ambientFloor = 0.18; 
        }
    }
    
    // 4. Smooth Out the Shadows
    float adjustedSkyLight = skyLight * mix(0.35, 1.0, dayFactor);
    float lightMapBrightness = max(torchLight, adjustedSkyLight);
    
    float shadow = pow(lightMapBrightness, 1.2) + ambientFloor;
    shadow = clamp(shadow, ambientFloor, 1.0); 
    
    // Apply final lighting maps to the terrain
    albedo.rgb *= directionalShadow;
    albedo.rgb *= shadow;
    
    // 5. Torches, Glowstone, & Lava Glow
    float dynamicTorch = torchLight * (1.0 - skyLight * 0.6);
    dynamicTorch = pow(dynamicTorch, 2.0);
    vec3 warmGlow = vec3(1.0 + dynamicTorch * 0.18, 1.0 + dynamicTorch * 0.06, 1.0 - dynamicTorch * 0.12);
    albedo.rgb *= warmGlow;
    
    // 6. Subtle Fog Blend
    float fogStart = 64.0; 
    float fogEnd = 160.0;  
    float fogFactor = clamp((gl_FogFragCoord - fogStart) / (fogEnd - fogStart), 0.0, 1.0);
    albedo.rgb = mix(albedo.rgb, gl_Fog.color.rgb, fogFactor * 0.30); 

    // 7. ---> THE ANTI-DARKNESS FAILSAFE <---
    // Physically forces the pixels to never drop below 60% of their natural brightness
    vec3 rawTexture = (texture2D(texture, texcoord) * color).rgb;
    albedo.rgb = max(albedo.rgb, rawTexture * 0.6);
    
    // Final Output
    gl_FragData[0] = clamp(albedo, 0.0, 1.0);
}