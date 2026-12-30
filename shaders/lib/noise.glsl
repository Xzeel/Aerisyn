#ifndef AERISYN_NOISE
#define AERISYN_NOISE

uniform sampler2D noisetex;
const int noiseTextureResolution = 256;

float hash13(vec3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.zyx + 31.32);
    return fract((p.x + p.y) * p.z);
}

float valueNoise(vec2 p) {
    vec2 cell = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return texture2D(noisetex, (cell + f + 0.5) / 256.0).r;
}

float valueNoise3(vec3 p) {
    float layer = floor(p.z);
    float f = p.z - layer;
    f = f * f * (3.0 - 2.0 * f);
    float a = valueNoise(p.xy + vec2(37.0, 17.0) * layer);
    float b = valueNoise(p.xy + vec2(37.0, 17.0) * (layer + 1.0));
    return mix(a, b, f);
}

float screenDither(vec2 coord) {
    return fract(52.9829189 * fract(dot(coord, vec2(0.06711056, 0.00583715))));
}

#endif
