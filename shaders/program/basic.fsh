#include "/lib/varyings.glsl"
#include "/lib/fog.glsl"

void main() {
    vec4 color = glcolor;
    color.rgb *= texture2D(lightmap, lmcoord).rgb;
    color.rgb = applyFog(color.rgb, viewPos);
    /* DRAWBUFFERS:0 */
    gl_FragData[0] = color;
}
