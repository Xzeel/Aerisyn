varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying vec3 viewPos;
varying vec3 viewNormal;
varying vec4 viewTangent;
varying float blockId;

attribute vec4 mc_Entity;
attribute vec4 at_tangent;

void main() {
    gl_Position = ftransform();
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor = gl_Color;
    viewPos = (gl_ModelViewMatrix * gl_Vertex).xyz;
    viewNormal = gl_NormalMatrix * gl_Normal;
    viewTangent = vec4(gl_NormalMatrix * at_tangent.xyz, at_tangent.w);
    blockId = mc_Entity.x;
}
