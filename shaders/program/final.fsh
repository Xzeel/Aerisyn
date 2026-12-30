#include "/lib/settings.glsl"

varying vec2 texcoord;

uniform sampler2D colortex0;
uniform sampler2D depthtex0;
uniform float viewWidth;
uniform float viewHeight;
#ifdef BLOOM
uniform sampler2D colortex4;
uniform sampler2D colortex5;
#endif

float luma(vec3 c) {
    return dot(c, vec3(0.299, 0.587, 0.114));
}

vec3 tap(vec2 uv) {
    return texture2D(colortex0, uv).rgb;
}

vec3 antialias(vec3 center, vec2 pixel) {
    float nw = luma(tap(texcoord + vec2(-1.0, -1.0) * pixel));
    float ne = luma(tap(texcoord + vec2(1.0, -1.0) * pixel));
    float sw = luma(tap(texcoord + vec2(-1.0, 1.0) * pixel));
    float se = luma(tap(texcoord + vec2(1.0, 1.0) * pixel));
    float m = luma(center);
    float low = min(m, min(min(nw, ne), min(sw, se)));
    float high = max(m, max(max(nw, ne), max(sw, se)));
    if (high - low < max(0.0312, high * 0.125)) return center;

    vec2 dir = vec2(-((nw + ne) - (sw + se)), (nw + sw) - (ne + se));
    float reduce = max((nw + ne + sw + se) * 0.03125, 0.0078125);
    dir = clamp(dir / (min(abs(dir.x), abs(dir.y)) + reduce), -8.0, 8.0) * pixel;
    vec3 narrow = 0.5 * (tap(texcoord - dir / 6.0) + tap(texcoord + dir / 6.0));
    vec3 wide = narrow * 0.5 + 0.25 * (tap(texcoord - dir * 0.5) + tap(texcoord + dir * 0.5));
    float l = luma(wide);
    return l < low || l > high ? narrow : wide;
}

vec3 tonemap(vec3 c) {
#if TONEMAP == 2
    c = clamp(c, 0.0, 1.0);
    return mix(c, c * c * (3.0 - 2.0 * c), 0.25);
#else
    return c;
#endif
}

void main() {
    vec2 pixel = 1.0 / vec2(viewWidth, viewHeight);
    vec3 color = tap(texcoord);
#ifdef FXAA
    if (texture2D(depthtex0, texcoord).r < 1.0) color = antialias(color, pixel);
#endif
    if (SHARPEN > 0.0) {
        vec3 around = tap(texcoord + vec2(pixel.x, 0.0)) + tap(texcoord - vec2(pixel.x, 0.0))
                    + tap(texcoord + vec2(0.0, pixel.y)) + tap(texcoord - vec2(0.0, pixel.y));
        color += clamp(tap(texcoord) - around * 0.25, -0.15, 0.15) * SHARPEN;
    }
    color = max(color, 0.0) * EXPOSURE;
#ifdef BLOOM
    vec3 glow = texture2D(colortex4, texcoord).rgb * 3.0 + texture2D(colortex5, texcoord).rgb * 3.6;
    glow = clamp(glow * BLOOM_STRENGTH, 0.0, 0.92);
    color = 1.0 - (1.0 - clamp(color, 0.0, 1.0)) * (1.0 - glow);
#endif
    color = tonemap(color);
#if STYLE == 1
    float saturation = SATURATION * 1.15;
    float contrast = CONTRAST * 1.05;
#elif STYLE == 2
    float saturation = SATURATION * 0.90;
    float contrast = CONTRAST * 0.94;
#else
    float saturation = SATURATION;
    float contrast = CONTRAST;
#endif
    color = mix(vec3(luma(color)), color, saturation);
    color = (color - 0.5) * contrast + 0.5;
    vec2 centered = texcoord - 0.5;
    color *= 1.0 - dot(centered, centered) * VIGNETTE_STRENGTH * 1.6;
    gl_FragColor = vec4(clamp(color, 0.0, 1.0), 1.0);
}
