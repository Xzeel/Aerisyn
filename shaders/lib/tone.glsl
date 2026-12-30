#ifndef AERISYN_TONE
#define AERISYN_TONE

#include "/lib/settings.glsl"

vec3 highlightRolloff(vec3 color) {
#if TONEMAP > 0
#if TONEMAP == 1
    const float knee = 0.78;
#else
    const float knee = 0.68;
#endif
    float peak = max(color.r, max(color.g, color.b));
    if (peak <= knee) return color;
    float mapped = knee + (1.0 - knee) * (1.0 - exp((knee - peak) / (1.0 - knee)));
    return color * (mapped / peak);
#else
    return color;
#endif
}

#endif
