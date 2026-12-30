#ifndef AERISYN_SKYRENDER
#define AERISYN_SKYRENDER

#include "/lib/sky.glsl"
#include "/lib/clouds.glsl"
#include "/lib/celestial.glsl"

vec3 renderSky(vec3 dir, float dither, int cloudSteps, out vec3 emission) {
    vec3 sunDir = sunDirection();
    vec3 color = skyGradient(dir, sunDir);
    float above = smoothstep(-0.02, 0.10, dir.y);
    emission = vec3(0.0);

#if defined WORLD_NETHER
    color = fogColor;
#elif defined WORLD_END
    float nebula = valueNoise(dir.xz * 4.0 + dir.y * 3.0) * valueNoise(dir.zy * 7.0 + 13.0);
    color += vec3(0.13, 0.05, 0.20) * nebula;
    vec3 glow = aurora(dir, dither) * 0.45;
    color += glow;
#ifdef STARS
    color += stars(dir) * 0.7 * STAR_BRIGHTNESS;
#endif
    emission = glow * 0.5;
#else
    float clear = 1.0 - rainStrength;
    float night = nightAmount(sunDir.y);
    float lateDusk = 1.0 - smoothstep(-0.14, 0.01, sunDir.y);
    vec4 cloud = cloudLayer(dir, sunDir, dither, cloudSteps);
    float through = 1.0 - cloud.a * 0.92;

    color += sunAndMoon(dir, sunDir) * clear * (1.0 - cloud.a * 0.75);
#ifdef STARS
    if (night > 0.01) color += stars(dir) * STAR_BRIGHTNESS * night * clear * through * above;
#endif
    if (lateDusk > 0.01) {
        vec3 lights = aurora(dir, dither) * 0.85;
        vec3 comet = iconicComet(dir);
        vec3 streaks = meteors(dir);
        vec3 glow = (lights * through + (comet + streaks) * (1.0 - cloud.a * 0.65)) * lateDusk * clear * above;
        color = 1.0 - (1.0 - min(color, 1.0)) * (1.0 - min(glow, 1.0));
        emission = (glow + comet * (ICONIC_GLOW - 1.0) * lateDusk * clear * above) * 0.38;
        cloud.rgb += (lights * 0.20 + comet * 0.10) * lateDusk * clear;
    }
    color = mix(color, cloud.rgb, cloud.a);
#endif
    return color;
}

#endif
