#include "/lib/varyings.glsl"

void main() {
    vec4 color = texture2D(texture, texcoord) * glcolor;
    if (color.a < 0.004) discard;
    /* DRAWBUFFERS:0 */
    gl_FragData[0] = color;
}
