#ifndef AERISYN_FOG
#define AERISYN_FOG

#include "/lib/sky.glsl"

uniform float far;
uniform float blindness;
uniform float darknessFactor;
uniform int isEyeInWater;
uniform ivec2 eyeBrightnessSmooth;

vec3 applyFog(vec3 color, vec3 viewPos) {
    float dist = length(viewPos);
    if (isEyeInWater == 1) {
        color = mix(color, fogColor, 1.0 - exp(-dist * 0.045));
    } else if (isEyeInWater == 2) {
        color = mix(color, fogColor, clamp(dist * 0.6, 0.0, 1.0));
    } else if (isEyeInWater == 3) {
        color = mix(color, fogColor, clamp(dist * 0.5, 0.0, 1.0));
    } else {
        vec3 worldPos = mat3(gbufferModelViewInverse) * viewPos;
        float flatDist = max(length(worldPos.xz), abs(worldPos.y));
#if defined WORLD_NETHER
        float amount = smoothstep(far * 0.12, min(far, 192.0) * 0.85, dist);
        color = mix(color, fogColor, amount);
#elif defined WORLD_END
        float amount = smoothstep(far * 0.65, far, flatDist);
        color = mix(color, skyGradient(worldPos / max(dist, 0.001), sunDirection()), amount);
#else
        float border = smoothstep(far * 0.82, far, flatDist);
        float haze = smoothstep(24.0, max(far, 96.0), dist) * 0.12 * HAZE_DENSITY * (1.0 + rainStrength);
        float amount = clamp(max(border, haze), 0.0, 1.0);
        if (amount > 0.001) {
            float open = clamp(float(eyeBrightnessSmooth.y) / 180.0, 0.0, 1.0);
            vec3 air = skyGradient(worldPos / max(dist, 0.001), sunDirection());
            color = mix(color, mix(fogColor, air, open), mix(border, amount, open));
        }
#endif
    }
    color *= 1.0 - blindness * smoothstep(1.0, 6.0, dist);
    color *= 1.0 - darknessFactor * smoothstep(3.0, 16.0, dist);
    return color;
}

#endif
