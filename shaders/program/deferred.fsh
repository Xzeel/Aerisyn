#include "/lib/skyrender.glsl"

varying vec2 texcoord;

uniform sampler2D colortex0;
uniform sampler2D colortex3;
uniform sampler2D depthtex0;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;
uniform float blindness;
uniform float darknessFactor;
uniform float aspectRatio;
uniform int isEyeInWater;

vec3 viewFromDepth(vec2 uv, float depth) {
    vec4 p = gbufferProjectionInverse * vec4(vec3(uv, depth) * 2.0 - 1.0, 1.0);
    return p.xyz / p.w;
}

float ambientOcclusion(float depth, float dither) {
#ifdef SSAO
    if (depth < 0.56) return 1.0;
    vec3 origin = viewFromDepth(texcoord, depth);
    float dist = length(origin);
    if (dist > 64.0) return 1.0;
    float radius = min(0.45 * gbufferProjection[1][1] / max(-origin.z, 0.5), 0.12);
    float occlusion = 0.0;
    for (int i = 0; i < AO_SAMPLES; i++) {
        float r = (float(i) + dither) / float(AO_SAMPLES);
        float a = float(i) * 2.3999632 + dither * 6.2831853;
        vec2 offset = vec2(cos(a) / aspectRatio, sin(a)) * radius * r;
        float first = length(viewFromDepth(texcoord + offset, texture2D(depthtex0, texcoord + offset).r)) - dist;
        float second = length(viewFromDepth(texcoord - offset, texture2D(depthtex0, texcoord - offset).r)) - dist;
        if (abs(first) < 1.2 && abs(second) < 1.2) {
            occlusion += clamp(-(first + second) * 3.0 / (0.15 + dist * 0.02), 0.0, 1.0);
        }
    }
    return 1.0 - occlusion / float(AO_SAMPLES) * clamp(0.65 * AO_STRENGTH, 0.0, 0.95) * (1.0 - smoothstep(32.0, 64.0, dist));
#else
    return 1.0;
#endif
}

void main() {
    vec3 color = texture2D(colortex0, texcoord).rgb;
    vec3 mask = texture2D(colortex3, texcoord).rgb;
    float depth = texture2D(depthtex0, texcoord).r;
    float dither = screenDither(gl_FragCoord.xy);

    if (depth >= 1.0) {
        vec3 view = viewFromDepth(texcoord, 1.0);
        vec3 dir = normalize(mat3(gbufferModelViewInverse) * view);
        vec3 emission = vec3(0.0);
        if (isEyeInWater == 0) {
            color = renderSky(dir, dither, CLOUD_STEPS, emission);
        } else {
            color = fogColor;
        }
        float visibility = (1.0 - blindness) * (1.0 - darknessFactor);
        color *= visibility;
        color += (dither - 0.5) / 255.0;
        mask = emission * visibility;
    } else {
        color *= mix(ambientOcclusion(depth, dither), 1.0, clamp(dot(mask, vec3(1.0)), 0.0, 1.0));
    }
    /* DRAWBUFFERS:03 */
    gl_FragData[0] = vec4(color, 1.0);
    gl_FragData[1] = vec4(mask, 1.0);
}
