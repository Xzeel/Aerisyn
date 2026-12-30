#ifndef AERISYN_CLOUDS
#define AERISYN_CLOUDS

#include "/lib/sky.glsl"
#include "/lib/noise.glsl"

uniform vec3 cameraPosition;
#include "/lib/time.glsl"

float cloudDensity(vec3 p, float height, float threshold, float detail) {
    float clumps = valueNoise(p.xz * 1.45) * 0.62 + valueNoise(p.xz * 3.1 + 17.0) * 0.38;
    float billow = mix(0.5, valueNoise3(p * 6.5), 0.45 + 0.55 * detail);
    float fine = mix(0.5, valueNoise3(p * 17.0 + 31.0), detail);
    float shape = clumps * 0.66 + billow * 0.23 + fine * 0.11;
    shape -= height * height * 0.20 + (1.0 - smoothstep(0.0, 0.16, height)) * 0.10;
    return smoothstep(threshold, threshold + 0.095 + 0.05 * (1.0 - detail), shape);
}

void cloudPalette(float h, out vec3 bright, out vec3 shade) {
    float day = dayWeight(h);
    float golden = goldenWeight(h);
    float twilight = twilightWeight(h);
    float night = max(1.0 - day - golden - twilight, 0.0);
    bright = vec3(1.00, 0.99, 0.98) * day
           + vec3(1.00, 0.82, 0.55) * golden
           + vec3(1.00, 0.58, 0.55) * twilight
           + vec3(0.34, 0.60, 0.74) * night;
    shade = vec3(0.60, 0.72, 0.92) * day
          + vec3(0.58, 0.40, 0.60) * golden
          + vec3(0.27, 0.20, 0.47) * twilight
          + vec3(0.045, 0.130, 0.270) * night;
}

vec4 cloudLayer(vec3 dir, vec3 sunDir, float dither, int steps) {
#ifdef CLOUDS
    if (dir.y < 0.012) return vec4(0.0);
    float time = frameTimeCounter * CLOUD_SPEED;
    vec3 drift = vec3(cameraPosition.x * 0.0004 + time * 0.0040, 0.0, cameraPosition.z * 0.0004 + time * 0.0012);
    float threshold = 0.685 - 0.115 * CLOUD_DENSITY - 0.20 * rainStrength;
    threshold -= (1.0 - smoothstep(0.03, 0.30, dir.y)) * 0.055;

    vec3 bright;
    vec3 shade;
    cloudPalette(sunDir.y, bright, shade);
    bright = mix(bright, vec3(luminance(bright)) * 0.75, rainStrength);
    shade = mix(shade, vec3(luminance(shade)) * 0.75, rainStrength);
    vec2 toSun = normalize(sunDir.xz + 1e-5) * 0.07;
    float horizonFade = smoothstep(0.012, 0.11, dir.y);
    float inverseY = 1.0 / (dir.y + 0.07);

    vec3 color = vec3(0.0);
    float alpha = 0.0;
    int count = steps > 0 ? steps : 1;
    float detail = smoothstep(0.05, 0.40, dir.y) * clamp(float(count) / 14.0 + 0.35, 0.0, 1.0);
    float thickness = 0.34 * mix(0.40, 1.0, smoothstep(0.04, 0.35, dir.y));

    for (int i = 0; i < 24; i++) {
        if (i >= count || alpha > 0.97) break;
        float height = steps > 0 ? (float(i) + 0.375 + dither * 0.25) / float(count) : 0.3;
        vec3 p = dir * ((1.0 + height * thickness) * inverseY) + drift;
        float density = cloudDensity(p, height, threshold, detail);
        if (density <= 0.001) continue;

        float above = cloudDensity(p + vec3(toSun.x, 0.06, toSun.y), min(height + 0.22, 1.0), threshold, detail);
        float light = clamp(0.20 + height * 0.85 + (density - above) * 0.75, 0.0, 1.0);
        vec3 tone = mix(shade, bright, smoothstep(0.18, 0.88, light));
        tone += bright * pow(max(dot(dir, sunDir), 0.0), 8.0) * (1.0 - above) * 0.30;

        float opacity = steps > 0 ? 1.0 - exp(-density * 9.0 / float(count)) : density * 0.92;
        color += tone * opacity * (1.0 - alpha);
        alpha += opacity * (1.0 - alpha);
    }

    if (alpha <= 0.001) return vec4(0.0);
    return vec4(color / alpha, alpha * CLOUD_OPACITY * horizonFade);
#else
    return vec4(0.0);
#endif
}

#endif
