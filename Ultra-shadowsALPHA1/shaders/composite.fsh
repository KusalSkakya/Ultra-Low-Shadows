#version 120

// Core Adjustments (Linked to Iris Menus)
#define SHADOW_SAMPLES 1        // [0 1]
#define SHADOW_DARKNESS 0.60    // [0.30 0.45 0.60 0.75 0.90]
#define VIBRANCY 1.30           // [1.00 1.15 1.30 1.45]
#define VIGNETTE_INTENSITY 0.45  // [0.00 0.25 0.45 0.65]

uniform sampler2D gcolor;
uniform sampler2D depthtex0;
uniform sampler2D shadowtex0;

uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;

varying vec2 texcoord;

// Advanced Ultra-Light Shadow Map Projection
float CalculateShadow(vec3 viewPos) {
    vec4 worldPos = gbufferModelViewInverse * vec4(viewPos, 1.0);
    vec4 shadowPos = shadowModelView * worldPos;
    shadowPos = shadowProjection * shadowPos;
    vec3 shadowCoords = shadowPos.xyz / shadowPos.w;
    shadowCoords = shadowCoords * 0.5 + 0.5;
    
    if (shadowCoords.x < 0.0 || shadowCoords.x > 1.0 || 
        shadowCoords.y < 0.0 || shadowCoords.y > 1.0 || 
        shadowCoords.z < 0.0 || shadowCoords.z > 1.0) {
        return 1.0;
    }
    
    float currentDepth = shadowCoords.z - 0.0015;
    float shadow = 0.0;
    
    #if SHADOW_SAMPLES == 1
        // Unrolled 2x2 PCF filtering configuration
        vec2 texelSize = vec2(1.0 / 1024.0);
        shadow += (currentDepth > texture2D(shadowtex0, shadowCoords.xy + vec2(-1.0, -1.0) * texelSize).r) ? 0.0 : 1.0;
        shadow += (currentDepth > texture2D(shadowtex0, shadowCoords.xy + vec2( 0.0, -1.0) * texelSize).r) ? 0.0 : 1.0;
        shadow += (currentDepth > texture2D(shadowtex0, shadowCoords.xy + vec2(-1.0,  0.0) * texelSize).r) ? 0.0 : 1.0;
        shadow += (currentDepth > texture2D(shadowtex0, shadowCoords.xy + vec2( 0.0,  0.0) * texelSize).r) ? 0.0 : 1.0;
        shadow *= 0.25;
    #else
        // Hard shadows for absolute maximum execution speed
        float closestDepth = texture2D(shadowtex0, shadowCoords.xy).r;
        shadow = (currentDepth > closestDepth) ? 0.0 : 1.0;
    #endif
    
    return mix(1.0 - SHADOW_DARKNESS, 1.0, shadow);
}

void main() {
    vec3 color = texture2D(gcolor, texcoord).rgb;
    float depth = texture2D(depthtex0, texcoord).r;
    
    // Only calculate matrices if we aren't rendering empty sky box space
    if (depth < 1.0) {
        vec4 screenPos = vec4(texcoord.x * 2.0 - 1.0, texcoord.y * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
        vec4 viewPos = gbufferProjectionInverse * screenPos;
        viewPos /= viewPos.w;
        
        float shadowFactor = CalculateShadow(viewPos.xyz);
        color *= shadowFactor;
    }
    
    // --- POTATO SHADER GRAPHICS ENHANCEMENTS (Low-Cost Math Functions) ---
    
    // 1. High-Performance Color Grading & Saturated Boost
    // Uses standard luminance dots to calculate brightness and linearly blend rich color back over top
    float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
    color = mix(vec3(luma), color, VIBRANCY); 
    
    // Smooth contrast enhancement curve
    color = (color - 0.5) * 1.05 + 0.5;   
    
    // Atmospheric color grading: Boost red slightly for sunlight warmth, soften deep dark blues
    color.r *= 1.03;                          
    color.b *= 0.97;                           

    // 2. Cinematic Vignette 
    // Uses coordinate math relative to screen center to apply smooth lighting dropoffs along borders
    vec2 uv = texcoord - 0.5;
    float vignette = 1.0 - dot(uv, uv) * VIGNETTE_INTENSITY;
    color *= clamp(vignette, 0.0, 1.0);
    
    gl_FragData[0] = vec4(color, 1.0);
}