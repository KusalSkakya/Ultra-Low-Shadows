#version 120

varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;
varying vec3 viewNormal; 
varying vec3 celestialVector; 

void main() {
    // 1. Calculate the 3D position of the block/item
    gl_Position = ftransform();
    
    // 2. Pass the texture coordinates to the .fsh file
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).st;
    
    // 3. Pass the lightmap (torch/sky light) coordinates to the .fsh file
    lmcoord  = (gl_TextureMatrix[1] * gl_MultiTexCoord1).st;
    
    // 4. Pass the base color
    color = gl_Color;
    
    // 5. Calculate which way the surface is facing (for shadows)
    viewNormal = normalize(gl_NormalMatrix * gl_Normal);
}