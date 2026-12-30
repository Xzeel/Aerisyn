#ifndef AERISYN_MATERIAL
#define AERISYN_MATERIAL

uniform sampler2D normals;
uniform sampler2D specular;

void readMaterial(inout Surface s) {
    s.roughness = 1.0;
    s.reflectance = 0.0;
#ifdef PBR
    vec4 spec = texture2D(specular, texcoord);
    s.roughness = 1.0 - spec.r;
    s.reflectance = spec.g;
#if PBR_FORMAT == 0
    if (spec.a < 0.998) s.emission = max(s.emission, spec.a);
#else
    s.emission = max(s.emission, spec.b);
#endif

    float tangentLength = dot(viewTangent.xyz, viewTangent.xyz);
    vec4 map = texture2D(normals, texcoord);
    if (tangentLength > 0.01 && dot(map.rg, map.rg) > 0.001) {
        vec3 n = normalize(viewNormal);
        vec3 t = normalize(viewTangent.xyz);
        vec3 b = normalize(cross(t, n)) * (viewTangent.w < 0.0 ? -1.0 : 1.0);
        vec2 xy = map.rg * 2.0 - 1.0;
        vec3 local = vec3(xy, sqrt(max(1.0 - dot(xy, xy), 0.0)));
        s.normal = normalize(mat3(gbufferModelViewInverse) * (mat3(t, b, n) * local));
        #if PBR_FORMAT == 0
        s.ao *= mix(1.0, map.b, clamp(0.8 * AO_STRENGTH, 0.0, 1.0));
#endif
    }
#endif
}

#endif
