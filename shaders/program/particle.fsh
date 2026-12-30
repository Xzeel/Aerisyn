#include "/lib/varyings.glsl"
#include "/lib/fog.glsl"
#include "/lib/tone.glsl"

#ifdef MC_RENDER_STAGE_WORLD_BORDER
uniform int renderStage;
#endif

float glowAmount() {
#ifdef PARTICLE_GLOW
#ifdef MC_RENDER_STAGE_WORLD_BORDER
    if (renderStage == MC_RENDER_STAGE_WORLD_BORDER) return 0.0;
#endif
#if defined WORLD_NETHER || defined WORLD_END
    return 0.7;
#else
#ifdef UNLIT_PASS
    float skyLight = float(eyeBrightnessSmooth.y) / 240.0;
#else
    float skyLight = clamp((lmcoord.y - 0.03125) / 0.9375, 0.0, 1.0);
#endif
    return max(nightAmount(sunDirection().y), 1.0 - smoothstep(0.1, 0.7, skyLight));
#endif
#else
    return 0.0;
#endif
}

void main() {
    vec4 albedo = texture2D(texture, texcoord) * glcolor;
    if (albedo.a < 0.02) discard;

    vec3 lit = albedo.rgb;
#ifndef UNLIT_PASS
    lit *= texture2D(lightmap, lmcoord).rgb;
#endif

    float glow = glowAmount();
#ifdef WEATHER_PASS
    float emissive = 0.45;
    float halo = 0.40;
#else
    float emissive = 1.00;
    float halo = 1.25;
#endif

    float strength = glow * GLOW_STRENGTH;
    vec3 color = mix(lit, max(lit, albedo.rgb), clamp(strength * emissive, 0.0, 1.0));
    color += albedo.rgb * strength * emissive * 0.55;
    color = applyFog(highlightRolloff(color), viewPos);

    float brightness = 0.55 + 0.45 * luminance(albedo.rgb);
    vec3 mask = albedo.rgb * brightness * clamp(strength * halo, 0.0, 1.0);
    mask *= mix(1.0, 0.45, smoothstep(0.55, 0.90, min(albedo.r, min(albedo.g, albedo.b))));
    mask *= 1.0 - smoothstep(24.0, 96.0, length(viewPos)) * 0.7;

    /* DRAWBUFFERS:03 */
    gl_FragData[0] = vec4(color, albedo.a);
    gl_FragData[1] = vec4(mask, albedo.a);
}
