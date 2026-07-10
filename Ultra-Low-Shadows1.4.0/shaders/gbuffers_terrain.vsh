#version 120

// --- SHADER OPTIONS ---
#define WAVING_FOLIAGE 
#define Water_Waves 
#define WAVE_SPEED 2.0 
#define WAVE_STRENGTH 0.04

varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;
varying vec3 viewNormal;

attribute vec4 mc_Entity; 
attribute vec2 mc_midTexCoord;

uniform int worldTime;
uniform float frameTimeCounter; 
uniform mat4 gbufferModelViewInverse;

void main() {
    vec4 position = gl_Vertex;

    // 1. Define blockId globally so both foliage AND water can read it safely
    int blockId = int(mc_Entity.x + 0.5);

    // 2. Calculate continuous world position to prevent chunk border tearing for EVERYTHING
    vec3 worldPos = (gbufferModelViewInverse * (gl_ModelViewMatrix * position)).xyz;

    #ifdef WAVING_FOLIAGE
        if (blockId == 100 || blockId == 101 || blockId == 102) {

            // True if this vertex is on the upper half of the quad's texture
            bool isTop = (gl_MultiTexCoord0.t < mc_midTexCoord.t);
            bool shouldWave = false;

            if (blockId == 101) {
                // Leaves: whole block waves
                shouldWave = true;
            } else if (blockId == 100 && isTop) {
                // Ground plants: rooted at the base, top sways
                shouldWave = true;
            } else if (blockId == 102 && !isTop) {
                // Vines: anchored at the attachment point, loose end sways
                shouldWave = true;
            }

            if (shouldWave) {
                float phase = frameTimeCounter * 3.5 + worldPos.x * 2.5 + worldPos.z * 2.5;
                float wave = sin(phase) * WAVE_STRENGTH;
                position.x += wave;
                position.z += wave;

                if (blockId == 102) {
                    // A little vertical bounce sells the "dangling" motion for vines
                    position.y += sin(phase * 1.5) * (WAVE_STRENGTH * 1.5);
                }
            }
        }
    #endif

    // WATER LOGIC
    #ifdef Water_Waves
        if (blockId == 4) {
            // Only wave if it's the TOP face of the water. 
            // This stops the bottom from lifting and revealing grid lines!
            if (gl_Normal.y > 0.5) {
                // Swapped to worldPos so water waves seamlessly across chunk borders
                float wave1 = sin(frameTimeCounter * 3.0 + worldPos.x * 0.5 + worldPos.z * 0.5) * 0.06;
                float wave2 = sin(frameTimeCounter * 4.2 - worldPos.x * 0.8 + worldPos.z * 0.3) * 0.03;
                float wave = wave1 + wave2;
                position.y += wave;
            }
        }
    #endif

    gl_Position = gl_ModelViewProjectionMatrix * position;
    
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord  = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    color = gl_Color;
    viewNormal = normalize(gl_NormalMatrix * gl_Normal);
}