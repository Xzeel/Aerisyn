varying vec2 texcoord;

uniform sampler2D colortex3;
uniform float viewWidth;
uniform float viewHeight;

const vec4 colortex3ClearColor = vec4(0.0, 0.0, 0.0, 0.0);

void main() {
    vec2 pixel = 1.0 / vec2(viewWidth, viewHeight);
    vec3 sum = texture2D(colortex3, texcoord + pixel * vec2(-1.0, -1.0)).rgb
             + texture2D(colortex3, texcoord + pixel * vec2(1.0, -1.0)).rgb
             + texture2D(colortex3, texcoord + pixel * vec2(-1.0, 1.0)).rgb
             + texture2D(colortex3, texcoord + pixel * vec2(1.0, 1.0)).rgb;
    /* DRAWBUFFERS:4 */
    gl_FragData[0] = vec4(sum * 0.25, 1.0);
}
