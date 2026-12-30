#include "/lib/varyings.glsl"
#include "/lib/lighting.glsl"
#include "/lib/fog.glsl"
#include "/lib/material.glsl"

uniform vec4 entityColor;

void main() {
    vec4 albedo = texture2D(texture, texcoord) * glcolor;
    if (albedo.a < 0.1) discard;
    albedo.rgb = mix(albedo.rgb, entityColor.rgb, entityColor.a);

    Surface s;
    s.albedo = albedo.rgb;
    float lengthSquared = dot(viewNormal, viewNormal);
    s.flatNormal = lengthSquared > 0.01 ? normalize(mat3(gbufferModelViewInverse) * viewNormal) : vec3(0.0, 1.0, 0.0);
    s.normal = s.flatNormal;
    s.worldPos = mat3(gbufferModelViewInverse) * viewPos + gbufferModelViewInverse[3].xyz;
    s.light = lmcoord;
    s.ao = 1.0;
    s.foliage = 0.35;
    s.emission = 0.0;
    readMaterial(s);
#ifdef HAND_PASS
    s.worldPos = gbufferModelViewInverse[3].xyz + vec3(0.0, 0.01, 0.0);
    s.foliage = 0.65;
#endif

    s.albedo *= OBJECT_LIGHT;
    vec3 color = shadeSurface(s);
#ifndef HAND_PASS
#ifdef RIM_LIGHT
    float rim = pow(1.0 - clamp(dot(s.normal, normalize(-s.worldPos)), 0.0, 1.0), 4.0);
    float sky = smoothstep(0.1, 0.8, lmcoord.y);
    color += skyGradient(vec3(0.0, 0.25, -0.97), sunDirection()) * rim * sky * 0.28 * OBJECT_LIGHT;
#endif
    color = applyFog(color, viewPos);
#endif

    /* DRAWBUFFERS:03 */
    gl_FragData[0] = vec4(color, albedo.a);
    gl_FragData[1] = vec4(albedo.rgb * s.emission * GLOW_STRENGTH * 0.60, 1.0);
}
