#include "/lib/varyings.glsl"
#include "/lib/lighting.glsl"
#include "/lib/fog.glsl"
#include "/lib/material.glsl"

uniform vec3 cameraPosition;
uniform float frameTimeCounter;

float waveHeight(vec2 p) {
    float t = frameTimeCounter;
    return valueNoise(p * 0.55 + vec2(t * 0.35, t * 0.12)) * 0.60
         + valueNoise(p * 1.40 - vec2(t * 0.22, t * 0.45)) * 0.28
         + valueNoise(p * 3.20 + vec2(-t * 0.55, t * 0.30)) * 0.12;
}

void main() {
    bool isWater = abs(blockId - 10001.0) < 0.5;
    vec4 albedo = texture2D(texture, texcoord) * vec4(glcolor.rgb, 1.0);
    if (albedo.a < 0.004) discard;

    Surface s;
    s.albedo = albedo.rgb;
    s.flatNormal = normalize(mat3(gbufferModelViewInverse) * viewNormal);
    s.normal = s.flatNormal;
    s.worldPos = mat3(gbufferModelViewInverse) * viewPos + gbufferModelViewInverse[3].xyz;
    s.light = lmcoord;
    s.ao = glcolor.a;
    s.foliage = 0.0;
    s.emission = 0.0;
    s.roughness = 1.0;
    s.reflectance = 0.0;

    float waterFlag = 0.0;
    if (isWater) {
        vec2 p = s.worldPos.xz + cameraPosition.xz;
        if (s.flatNormal.y > 0.9) {
            float base = waveHeight(p);
            vec2 slope = vec2(waveHeight(p + vec2(0.15, 0.0)) - base, waveHeight(p + vec2(0.0, 0.15)) - base);
            float strength = 0.55 / (1.0 + length(s.worldPos) * 0.025);
            s.normal = normalize(vec3(-slope.x * strength, 0.15, -slope.y * strength));
        }
        s.albedo = mix(vec3(luminance(albedo.rgb)), glcolor.rgb, 0.85) * vec3(0.62, 0.85, 1.0) * 0.65;
        albedo.a = 0.58;
        waterFlag = 1.0;
    } else {
        readMaterial(s);
    }

    vec3 color = shadeSurface(s);
#ifdef RIM_LIGHT
    bool needsFresnel = !isWater;
#ifndef WATER_REFLECTIONS
    needsFresnel = true;
#endif
    if (needsFresnel) {
        vec3 view = normalize(-s.worldPos);
        float fresnel = 0.04 + 0.96 * pow(1.0 - clamp(dot(s.normal, view), 0.0, 1.0), 5.0);
        float exposure = smoothstep(0.1, 0.9, lmcoord.y);
        color = mix(color, skyGradient(reflect(-view, s.normal), sunDirection()), fresnel * exposure);
        albedo.a = mix(albedo.a, 1.0, fresnel * 0.6);
    }
#endif
    color = applyFog(color, viewPos);

    /* DRAWBUFFERS:023 */
    gl_FragData[0] = vec4(color, albedo.a);
    gl_FragData[1] = vec4(s.normal * 0.5 + 0.5, waterFlag);
    gl_FragData[2] = vec4(0.0, 0.0, 0.0, albedo.a);
}
