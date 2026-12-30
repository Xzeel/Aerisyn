#ifndef AERISYN_LIGHTING
#define AERISYN_LIGHTING

#include "/lib/sky.glsl"
#include "/lib/shadowsample.glsl"
#include "/lib/tone.glsl"

uniform vec3 shadowLightPosition;
uniform float nightVision;
uniform float screenBrightness;
uniform float wetness;

vec3 lightDirection() {
    return normalize(mat3(gbufferModelViewInverse) * shadowLightPosition);
}

vec3 directLightColor(float h) {
    vec3 sun = mix(sunTransmittance(h), vec3(1.0), 0.35 * dayWeight(h)) * vec3(1.02, 1.0, 0.94) * SUN_BRIGHTNESS;
    vec3 moon = vec3(0.16, 0.26, 0.44) * NIGHT_BRIGHTNESS;
    float isDay = smoothstep(-0.03, 0.05, h);
    float horizon = smoothstep(0.0, 0.09, abs(h));
    return mix(moon, sun, isDay) * horizon * (1.0 - rainStrength * 0.85);
}

vec3 ambientColor(float h) {
    float day = dayWeight(h);
    float golden = goldenWeight(h);
    float twilight = twilightWeight(h);
    float night = max(1.0 - day - golden - twilight, 0.0);
    return vec3(0.49, 0.55, 0.67) * day
         + vec3(0.58, 0.49, 0.57) * golden
         + vec3(0.38, 0.33, 0.55) * twilight
         + vec3(0.19, 0.25, 0.40) * NIGHT_BRIGHTNESS * night;
}

float faceShade(vec3 n) {
    float side = 0.82 * n.z * n.z + 0.70 * n.x * n.x;
    return side + n.y * n.y * (n.y > 0.0 ? 1.0 : 0.56);
}

struct Surface {
    vec3 albedo;
    vec3 normal;
    vec3 flatNormal;
    vec3 worldPos;
    vec2 light;
    float ao;
    float roughness;
    float reflectance;
    float emission;
    float foliage;
};

vec3 shadeSurface(Surface s) {
    float blockLight = clamp((s.light.x - 0.03125) / 0.9375, 0.0, 1.0);
    float skyLight = clamp((s.light.y - 0.03125) / 0.9375, 0.0, 1.0);
    vec3 torch = vec3(1.00, 0.68, 0.42) * (pow(blockLight, 2.0) * 0.95 + blockLight * 0.16) * BLOCK_LIGHT;
    float shade = mix(faceShade(s.normal), 0.94, s.foliage);

#ifdef WORLD_OVERWORLD
    float h = sunDirection().y;
    vec3 lightDir = lightDirection();
    float facing = mix(max(dot(s.normal, lightDir), 0.0), 0.60, s.foliage);
    float visible = skyLight > 0.02 && facing > 0.0 ? softShadow(s.worldPos, s.flatNormal) : 0.0;
#ifdef SHADOWS
    float exposure = smoothstep(0.0, 0.35, skyLight);
#else
    float exposure = smoothstep(0.75, 0.97, skyLight);
#endif
    float occluded = (1.0 - visible) * exposure;
    float occlusionAdjusted = clamp(1.0 - (1.0 - visible) * SHADOW_DENSITY, 0.0, 1.0);
    vec3 sunlight = directLightColor(h);
    vec3 direct = sunlight * facing * occlusionAdjusted * exposure;

    float skyCurve = mix(skyLight * skyLight, skyLight, 0.35);
    vec3 ambient = ambientColor(h) * skyCurve * shade * AMBIENT_FILL * (1.0 - rainStrength * 0.30);
    ambient *= 1.0 - occluded * max(SHADOW_DENSITY - 1.0, 0.0) * 0.5;
    vec3 bounce = sunlight * max(lightDir.y, 0.0) * (0.5 - 0.5 * s.normal.y) * skyLight * 0.16 * STRUCTURE_LIGHT;
    vec3 light = ambient + bounce + direct * 0.62;
    torch *= 1.0 - 0.65 * skyLight * dayWeight(h);
#else
    vec3 direct = vec3(0.0);
    vec3 lightDir = vec3(0.0, 1.0, 0.0);
#ifdef WORLD_NETHER
    vec3 light = (vec3(0.34, 0.25, 0.22) + fogColor * 0.22) * mix(1.0, shade, 0.7) * AMBIENT_FILL;
#else
    vec3 light = vec3(0.34, 0.31, 0.44) * mix(1.0, shade, 0.7) * AMBIENT_FILL;
#endif
#endif

    light = light * s.ao + torch * mix(1.0, s.ao, 0.7);
    float brightness = clamp(screenBrightness, 0.0, 1.0);
    vec3 fill = (vec3(0.050, 0.055, 0.070) * AMBIENT_FILL + brightness * 0.050) * mix(1.0, s.ao, 0.5)
              * mix(1.0, shade, 0.6 * STRUCTURE_LIGHT * 0.5);
    light += fill * clamp(1.0 - luminance(light) * 1.6, 0.0, 1.0);
    light = mix(light, max(light, vec3(0.72) * mix(1.0, s.ao, 0.5)), clamp(nightVision, 0.0, 1.0));

    vec3 color = s.albedo * light;

#ifdef PBR
    float metal = step(0.899, s.reflectance);
    vec3 view = normalize(-s.worldPos);
    vec3 halfway = normalize(view + lightDir);
    float nh = max(dot(s.normal, halfway), 0.0);
    float vh = max(dot(view, halfway), 0.0);
    float alpha = max(s.roughness * s.roughness, 0.02);
    float denom = nh * nh * (alpha * alpha - 1.0) + 1.0;
    float distribution = alpha * alpha / (3.14159 * denom * denom);
    vec3 f0 = mix(vec3(max(s.reflectance, 0.02)), s.albedo, metal);
    vec3 fresnel = f0 + (1.0 - f0) * pow(1.0 - vh, 5.0);
    float smoothness = 1.0 - s.roughness;
    color *= 1.0 - metal * 0.55;
    color += min(fresnel * distribution * 0.25, vec3(2.0)) * direct * smoothness;
    color += skyGradient(reflect(-view, s.normal), sunDirection()) * f0 * smoothness * smoothness * skyLight;
#endif

    return highlightRolloff(mix(color, s.albedo * 1.2, clamp(s.emission, 0.0, 1.0)));
}

#endif
