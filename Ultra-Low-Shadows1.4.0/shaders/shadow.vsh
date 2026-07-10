#version 120

// Keep these identical to gbuffers_terrain.vsh — if they ever drift apart,
// the shadow will desync from the visible water/foliage again.
#define WAVE_STRENGTH 0.04

varying vec2 texcoord;

attribute vec4 mc_Entity;
attribute vec2 mc_midTexCoord;

uniform float frameTimeCounter;
uniform mat4 shadowModelViewInverse;

void main() {
    vec4 position = gl_Vertex;
    int blockId = int(mc_Entity.x + 0.5);

    // Recover feet-player-space position using the SUN's view matrix.
    // In the shadow pass, gl_ModelViewMatrix is already shadowModelView,
    // so we invert with shadowModelViewInverse to match.
    vec3 worldPos = (shadowModelViewInverse * (gl_ModelViewMatrix * position)).xyz;

    // --- FOLIAGE WAVE (mirrors gbuffers_terrain.vsh) ---
    if (blockId == 100 || blockId == 101 || blockId == 102) {
        bool isTop = (gl_MultiTexCoord0.t < mc_midTexCoord.t);
        bool shouldWave = false;

        if (blockId == 101) {
            shouldWave = true;
        } else if (blockId == 100 && isTop) {
            shouldWave = true;
        } else if (blockId == 102 && !isTop) {
            shouldWave = true;
        }

        if (shouldWave) {
            float phase = frameTimeCounter * 3.5 + worldPos.x * 2.5 + worldPos.z * 2.5;
            float wave = sin(phase) * WAVE_STRENGTH;
            position.x += wave;
            position.z += wave;

            if (blockId == 102) {
                position.y += sin(phase * 1.5) * (WAVE_STRENGTH * 1.5);
            }
        }
    }

    // --- WATER WAVE (mirrors gbuffers_terrain.vsh) ---
    if (blockId == 4) {
        if (gl_Normal.y > 0.5) {
            float wave1 = sin(frameTimeCounter * 3.0 + worldPos.x * 0.5 + worldPos.z * 0.5) * 0.06;
            float wave2 = sin(frameTimeCounter * 4.2 - worldPos.x * 0.8 + worldPos.z * 0.3) * 0.03;
            float wave = wave1 + wave2;
            position.y += wave;
        }
    }

    // Manual replacement for ftransform() — now using the DISPLACED position
    gl_Position = gl_ProjectionMatrix * gl_ModelViewMatrix * position;

    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
}