#ifndef AERISYN_SHADOWSAMPLE
#define AERISYN_SHADOWSAMPLE

#include "/lib/shadow.glsl"
#include "/lib/noise.glsl"

uniform sampler2D shadowtex0;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;

vec3 shadowClip(vec3 worldPos) {
    vec4 view = shadowModelView * vec4(worldPos, 1.0);
    return (shadowProjection * view).xyz;
}

float shadowTest(vec3 coord) {
    return step(coord.z, texture2D(shadowtex0, coord.xy).r);
}

float softShadow(vec3 worldPos, vec3 worldNormal) {
#ifdef SHADOWS
    float dist = length(worldPos);
    float fade = smoothstep(shadowDistance * 0.75, shadowDistance * 0.95, dist);
    if (fade >= 1.0) return 1.0;
    vec3 coord = distortShadow(shadowClip(worldPos + worldNormal * (0.06 + dist * 0.004))) * 0.5 + 0.5;
    coord.z -= 0.00012;
    float angle = screenDither(gl_FragCoord.xy) * 6.2831853;
    float radius = 2.2 * SHADOW_SOFTNESS / float(shadowMapResolution);
    float sum = 0.0;
    for (int i = 0; i < SHADOW_SAMPLES; i++) {
        float r = sqrt((float(i) + 0.5) / float(SHADOW_SAMPLES)) * radius;
        float a = angle + float(i) * 2.3999632;
        sum += shadowTest(vec3(coord.xy + vec2(cos(a), sin(a)) * r, coord.z));
    }
    return mix(sum / float(SHADOW_SAMPLES), 1.0, fade);
#else
    return 1.0;
#endif
}

#endif
