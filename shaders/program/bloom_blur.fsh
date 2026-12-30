varying vec2 texcoord;

uniform sampler2D colortex4;
uniform float viewHeight;
uniform float aspectRatio;

vec3 tap(vec2 offset) {
    return texture2D(colortex4, texcoord + offset).rgb;
}

vec3 gaussian(vec2 r) {
    vec3 sum = tap(vec2(0.0)) * 0.20;
    sum += (tap(r * vec2(0.6, 0.0)) + tap(r * vec2(-0.6, 0.0)) + tap(r * vec2(0.0, 0.6)) + tap(r * vec2(0.0, -0.6))) * 0.11;
    sum += (tap(r * vec2(1.0, 1.0)) + tap(r * vec2(-1.0, 1.0)) + tap(r * vec2(1.0, -1.0)) + tap(r * vec2(-1.0, -1.0))) * 0.06;
    sum += (tap(r * vec2(2.2, 0.0)) + tap(r * vec2(-2.2, 0.0)) + tap(r * vec2(0.0, 2.2)) + tap(r * vec2(0.0, -2.2))) * 0.03;
    return sum;
}

void main() {
    vec2 radius = vec2(1.0 / aspectRatio, 1.0) * max(0.0065, 3.0 / viewHeight);
    /* DRAWBUFFERS:4 */
    gl_FragData[0] = vec4(gaussian(radius), 1.0);
}
