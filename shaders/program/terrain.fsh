#include "/lib/varyings.glsl"
#include "/lib/lighting.glsl"
#include "/lib/fog.glsl"
#include "/lib/material.glsl"

void main() {
    vec4 albedo = texture2D(texture, texcoord) * vec4(glcolor.rgb, 1.0);
    if (albedo.a < 0.1) discard;

    Surface s;
    s.albedo = albedo.rgb;
    s.flatNormal = normalize(mat3(gbufferModelViewInverse) * viewNormal);
    s.normal = s.flatNormal;
    s.worldPos = mat3(gbufferModelViewInverse) * viewPos + gbufferModelViewInverse[3].xyz;
    s.light = lmcoord;
    s.ao = clamp(mix(1.0, glcolor.a, AO_STRENGTH), 0.0, 1.0);
    s.foliage = abs(blockId - 10002.0) < 0.5 ? 1.0 : 0.0;
    s.emission = 0.0;
#ifdef BLOCK_GLOW
    if (abs(blockId - 10003.0) < 0.5) {
        float bright = max(max(albedo.r, albedo.g), albedo.b);
        s.emission = smoothstep(0.42, 0.88, bright);
    }
#endif
    readMaterial(s);

    vec3 color = shadeSurface(s);
    float exposed = smoothstep(0.85, 0.95, lmcoord.y) * wetness * max(s.normal.y, 0.0);
    color = mix(color, color * 0.80 + skyGradient(reflect(normalize(s.worldPos), s.normal), sunDirection()) * 0.10, exposed);

#ifdef RIM_LIGHT
    if (s.foliage > 0.5) {
        float grazing = pow(max(dot(normalize(s.worldPos), lightDirection()), 0.0), 6.0);
        color += albedo.rgb * directLightColor(sunDirection().y) * grazing * 0.30 * smoothstep(0.6, 0.95, lmcoord.y);
    }
#endif
    color = applyFog(highlightRolloff(color), viewPos);
    vec3 mask = albedo.rgb * s.emission * GLOW_STRENGTH * 0.60;

    /* DRAWBUFFERS:03 */
    gl_FragData[0] = vec4(color, albedo.a);
    gl_FragData[1] = vec4(mask, 1.0);
}
