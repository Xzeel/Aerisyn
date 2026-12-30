#include "/lib/skyrender.glsl"
#include "/lib/lighting.glsl"

varying vec2 texcoord;

uniform sampler2D colortex0;
uniform sampler2D colortex2;
uniform sampler2D depthtex0;
uniform sampler2D depthtex1;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;
uniform ivec2 eyeBrightnessSmooth;
uniform int isEyeInWater;

const vec4 colortex2ClearColor = vec4(0.0, 0.0, 0.0, 0.0);

vec3 viewFromDepth(vec2 uv, float depth) {
    vec4 p = gbufferProjectionInverse * vec4(vec3(uv, depth) * 2.0 - 1.0, 1.0);
    return p.xyz / p.w;
}

vec3 worldFromView(vec3 view) {
    return mat3(gbufferModelViewInverse) * view + gbufferModelViewInverse[3].xyz;
}

float causticPattern(vec2 p) {
    float t = frameTimeCounter * 0.45;
    float a = valueNoise(p * 1.1 + vec2(t, t * 0.6));
    float b = valueNoise(p * 1.3 - vec2(t * 0.7, t) + 23.0);
    return pow(1.0 - abs(a - b), 9.0);
}

vec4 traceReflection(vec3 origin, vec3 ray, float dither) {
#if SSR_STEPS > 0
    float stepSize = 0.35;
    vec3 point = origin + ray * stepSize * dither;
    for (int i = 0; i < SSR_STEPS; i++) {
        point += ray * stepSize;
        stepSize *= 1.22;
        vec4 clip = gbufferProjection * vec4(point, 1.0);
        if (clip.w <= 0.0) break;
        vec2 uv = clip.xy / clip.w * 0.5 + 0.5;
        if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) break;
        float depth = texture2D(depthtex1, uv).r;
        if (depth >= 1.0 || depth < 0.56) continue;
        float behind = viewFromDepth(uv, depth).z - point.z;
        if (behind > 0.0 && behind < stepSize * 1.6 + 0.3) {
            vec2 edge = smoothstep(vec2(0.0), vec2(0.12), uv) * smoothstep(vec2(0.0), vec2(0.12), 1.0 - uv);
            return vec4(texture2D(colortex0, uv).rgb, edge.x * edge.y);
        }
    }
#endif
    return vec4(0.0);
}

void main() {
    vec3 color = texture2D(colortex0, texcoord).rgb;
    float depth = texture2D(depthtex0, texcoord).r;
    if (depth >= 0.56) {
        vec4 water = texture2D(colortex2, texcoord);
        vec3 view = viewFromDepth(texcoord, depth);
        vec3 worldPos = worldFromView(view);
        float dither = screenDither(gl_FragCoord.xy);
        float skyExposure = clamp(float(eyeBrightnessSmooth.y) / 200.0, 0.0, 1.0);
        bool isWater = water.a > 0.5;
#ifdef WORLD_OVERWORLD
        float h = sunDirection().y;
        vec3 lightColor = directLightColor(h);
#else
        vec3 lightColor = vec3(0.35, 0.30, 0.45);
#endif

#ifdef CAUSTICS
        if ((isWater && isEyeInWater == 0) || (isEyeInWater == 1 && depth < 1.0 && !isWater)) {
            vec3 floorView = isEyeInWater == 1 ? view : viewFromDepth(texcoord, texture2D(depthtex1, texcoord).r);
            vec3 floorPos = worldFromView(floorView);
            float deep = isEyeInWater == 1 ? 0.0 : length(floorView - view);
            vec2 p = floorPos.xz + cameraPosition.xz + floorPos.y * 0.35;
            float light = causticPattern(p) * exp(-deep * 0.22) * exp(-length(floorView) * 0.035);
            #ifdef WORLD_OVERWORLD
            light *= 0.25 + 0.75 * smoothstep(-0.02, 0.20, h);
#endif
            color += (lightColor * 0.30 + color * 0.35) * light * max(skyExposure, 0.25);
        }
#endif

#ifdef WATER_REFLECTIONS
        if (isWater && isEyeInWater == 0) {
            vec3 normal = normalize(water.rgb * 2.0 - 1.0);
            vec3 incident = normalize(worldPos);
            vec3 reflected = reflect(incident, normal);
            reflected.y = max(reflected.y, 0.015);
            reflected = normalize(reflected);
            float cosine = clamp(dot(-incident, normal), 0.0, 1.0);
            float fresnel = 0.03 + 0.97 * pow(1.0 - cosine, 5.0);
            vec3 emission;
            vec3 sky = renderSky(reflected, dither, CLOUD_STEPS > 0 ? 6 : 0, emission);
            sky = mix(color, sky, skyExposure);
            vec4 hit = traceReflection(view, normalize(transpose(mat3(gbufferModelViewInverse)) * reflected), dither);
            color = mix(color, mix(sky, hit.rgb, hit.a), clamp(fresnel * 1.15 + 0.06, 0.0, 0.92));
#ifdef WORLD_OVERWORLD
            float glint = pow(max(dot(reflected, lightDirection()), 0.0), 260.0);
            color += lightColor * glint * skyExposure * 1.6;
#endif
        }
#endif

#if defined VOLUMETRIC_FOG && defined WORLD_OVERWORLD && defined SHADOWS
        if (isEyeInWater < 2) {
            float dist = length(worldPos);
            vec3 ray = worldPos / max(dist, 0.001);
            float reach = min(dist, shadowDistance * 0.8);
            float stepLength = reach / float(FOG_STEPS);
            float lit = 0.0;
            for (int i = 0; i < FOG_STEPS; i++) {
                vec3 p = ray * (float(i) + dither) * stepLength;
                vec3 coord = distortShadow(shadowClip(p)) * 0.5 + 0.5;
                float height = isEyeInWater == 1 ? 1.0 : exp(-max(p.y + cameraPosition.y - 68.0, 0.0) * 0.035);
                lit += shadowTest(coord) * height;
            }
            lit *= stepLength;
            float cosine = dot(ray, lightDirection());
            float phase = 0.35 + 0.0975 / pow(1.5625 - 1.5 * cosine, 1.5) * 0.45;
            float thickness = isEyeInWater == 1 ? 0.035 : 0.0028 * (1.0 + 2.2 * (goldenWeight(h) + twilightWeight(h)));
            vec3 tint = isEyeInWater == 1 ? vec3(0.20, 0.55, 0.75) : vec3(1.0);
            float amount = 1.0 - exp(-lit * thickness * FOG_STRENGTH);
            vec3 shaft = lightColor * tint * amount * phase * max(skyExposure, 0.15) * mix(1.0, 0.45, dayWeight(h));
            color += shaft * (1.0 - clamp(color, 0.0, 1.0));
        }
#endif
    }
    /* DRAWBUFFERS:0 */
    gl_FragData[0] = vec4(color, 1.0);
}
