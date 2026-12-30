#include "/lib/varyings.glsl"
#include "/lib/settings.glsl"

void main() {
    vec4 color = texture2D(texture, texcoord) * glcolor;
    if (color.a < 0.004) discard;
    /* DRAWBUFFERS:03 */
    gl_FragData[0] = vec4(min(color.rgb * 1.35, 1.0), color.a);
    gl_FragData[1] = vec4(color.rgb * GLOW_STRENGTH * 0.75, color.a);
}
