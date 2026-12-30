#ifndef AERISYN_SHADOW
#define AERISYN_SHADOW

#include "/lib/settings.glsl"

vec3 distortShadow(vec3 clip) {
    float factor = length(clip.xy) * 0.85 + 0.15;
    return vec3(clip.xy / factor, clip.z * 0.2);
}

#endif
