#version 120

varying vec4 color;
varying vec2 texcoord;
varying vec2 lmcoord;
varying vec3 viewNormal;
varying vec3 celestialVector; 

uniform int worldTime;

void main() {
    // Calculate sun position
    float timeAngle = float(worldTime) * 0.000261799;
    celestialVector = normalize(vec3(cos(timeAngle), sin(timeAngle), 0.0));

    gl_Position = ftransform();
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord  = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    color = gl_Color;
    viewNormal = normalize(gl_NormalMatrix * gl_Normal);
}