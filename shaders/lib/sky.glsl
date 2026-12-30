#ifndef AERISYN_SKY
#define AERISYN_SKY

#include "/lib/settings.glsl"

uniform mat4 gbufferModelViewInverse;
uniform vec3 sunPosition;
uniform vec3 skyColor;
uniform vec3 fogColor;
uniform float rainStrength;

vec3 sunDirection() {
    return normalize(mat3(gbufferModelViewInverse) * sunPosition);
}

float luminance(vec3 c) {
    return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

float nightAmount(float sunHeight) {
    return 1.0 - smoothstep(-0.16, 0.08, sunHeight);
}

float dayWeight(float h) {
    return smoothstep(0.08, 0.36, h);
}

float goldenWeight(float h) {
    return smoothstep(-0.04, 0.09, h) * (1.0 - dayWeight(h));
}

float twilightWeight(float h) {
    return smoothstep(-0.24, -0.06, h) * (1.0 - smoothstep(-0.04, 0.09, h));
}

vec3 sunTransmittance(float h) {
    float airMass = 1.0 / (max(h, 0.0) + 0.09);
    return exp(-vec3(0.030, 0.085, 0.190) * airMass);
}

vec3 skyGradient(vec3 dir, vec3 sunDir) {
#if defined WORLD_END
    float t = clamp(dir.y * 0.5 + 0.5, 0.0, 1.0);
    return mix(vec3(0.085, 0.055, 0.130), vec3(0.025, 0.018, 0.055), t);
#elif defined WORLD_NETHER
    return fogColor;
#else
    float h = sunDir.y;
    float day = dayWeight(h);
    float golden = goldenWeight(h);
    float twilight = twilightWeight(h);
    float night = max(1.0 - day - golden - twilight, 0.0);

    vec3 zenith = vec3(0.270, 0.500, 0.900) * day
                + vec3(0.330, 0.420, 0.760) * golden
                + vec3(0.150, 0.140, 0.400) * twilight
                + vec3(0.012, 0.035, 0.085) * night;
    vec3 middle = vec3(0.470, 0.700, 0.970) * day
                + vec3(0.720, 0.560, 0.720) * golden
                + vec3(0.420, 0.250, 0.560) * twilight
                + vec3(0.025, 0.085, 0.180) * night;
    vec3 horizon = vec3(0.640, 0.790, 0.950) * day
                 + vec3(1.000, 0.730, 0.450) * golden
                 + vec3(0.860, 0.450, 0.500) * twilight
                 + vec3(0.055, 0.165, 0.320) * night;

    float up = clamp(dir.y, 0.0, 1.0);
    vec3 color = mix(horizon, middle, smoothstep(0.0, 0.28, up));
    color = mix(color, zenith, smoothstep(0.18, 0.85, up));

    float facing = max(dot(normalize(dir.xz + 1e-5), normalize(sunDir.xz + 1e-5)), 0.0);
    float band = 1.0 - smoothstep(0.0, 0.42, abs(dir.y - 0.02));
    float warm = (golden + twilight) * TWILIGHT_INTENSITY;
    color = mix(color, vec3(1.000, 0.520, 0.250), clamp(pow(facing, 3.0) * band * warm * 0.75, 0.0, 1.0));

    vec3 tint = mix(vec3(1.0), vec3(1.07, 1.0, 0.91), (golden + twilight + day * 0.25) * COLOR_WARMTH);
    color *= tint;

    color *= 1.0 - 0.18 * day * smoothstep(0.0, 0.30, -dir.y);

    float cosSun = dot(dir, sunDir);
    float daylight = smoothstep(-0.12, 0.12, h);
    float airMass = 1.0 / (max(dir.y, 0.0) + 0.12);
    vec3 rayleigh = vec3(0.06, 0.13, 0.30) * (0.75 + 0.75 * cosSun * cosSun);
    color += rayleigh * (1.0 - exp(-airMass * 0.22)) * 0.20 * day;
    float mie = 0.0975 / pow(1.5625 - 1.5 * cosSun, 1.5);
    color += sunTransmittance(h) * mie * 0.030 * daylight * (0.4 + 0.6 * exp(-max(dir.y, 0.0) * 3.0));

    vec3 vanilla = mix(fogColor, skyColor, smoothstep(0.0, 0.45, up));
    color = mix(vanilla, color, clamp(ATMOSPHERE_STRENGTH, 0.0, 1.0));
    color = mix(vec3(luminance(color)), color, 1.0 + max(ATMOSPHERE_STRENGTH - 1.0, 0.0));

    vec3 overcast = vec3(luminance(color)) * vec3(0.82, 0.86, 0.94);
    return mix(color, overcast, rainStrength * 0.85);
#endif
}

#endif
