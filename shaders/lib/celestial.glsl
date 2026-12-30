#ifndef AERISYN_CELESTIAL
#define AERISYN_CELESTIAL

#include "/lib/sky.glsl"
#include "/lib/noise.glsl"

#include "/lib/time.glsl"
uniform float sunAngle;
uniform int moonPhase;

vec3 starLayer(vec3 p, float threshold, float radius) {
    vec3 cell = floor(p);
    float seed = hash13(cell);
    if (seed < threshold) return vec3(0.0);
    vec3 offset = vec3(hash13(cell + 1.7), hash13(cell + 5.3), hash13(cell + 9.1)) - 0.5;
    float spot = 1.0 - smoothstep(0.04, radius, length(fract(p) - 0.5 - offset * 0.5));
    float twinkle = 0.75 + 0.25 * sin(frameTimeCounter * (0.8 + seed * 2.0) + seed * 600.0);
    float pick = hash13(cell + 2.9);
    vec3 tint = mix(vec3(0.55, 0.78, 1.0), vec3(1.0, 0.95, 0.90), smoothstep(0.0, 0.6, pick));
    if (pick > 0.90) tint = vec3(0.85, 0.50, 1.0);
    return tint * spot * twinkle * (0.45 + (seed - threshold) / (1.0 - threshold) * 0.75);
}

vec3 stars(vec3 dir) {
    float angle = sunAngle * 6.2831853;
    float c = cos(angle);
    float s = sin(angle);
    vec3 p = vec3(c * dir.x + s * dir.y, c * dir.y - s * dir.x, dir.z);
    return starLayer(p * 75.0, 0.972, 0.24) + starLayer(p * 170.0 + 41.0, 0.975, 0.34) * 0.55;
}

vec3 meteors(vec3 dir) {
    vec3 total = vec3(0.0);
#ifdef CLASSIC_COMETS
    for (int i = 0; i < COMET_DENSITY; i++) {
        float track = float(i);
        float period = 14.0 + track * 5.0;
        float clock = frameTimeCounter / period + track * 0.37;
        float local = fract(clock) * period;
        const float duration = 4.2;
        vec3 seed = vec3(floor(clock), track * 13.0, 3.0);
        if (local > duration || hash13(seed) > 0.72) continue;

        float azimuth = hash13(seed + 11.0) * 6.2831853;
        float height = 0.42 + 0.36 * hash13(seed + 23.0);
        float radius = sqrt(1.0 - height * height);
        vec3 start = vec3(cos(azimuth) * radius, height, sin(azimuth) * radius);
        vec3 side = normalize(cross(start, vec3(0.0, 1.0, 0.0)));
        vec3 down = normalize(cross(start, side));
        if (down.y > 0.0) down = -down;
        float turn = hash13(seed + 37.0) > 0.5 ? 1.0 : -1.0;
        vec3 velocity = normalize(down * 0.75 + side * turn);

        float travel = local * 0.14;
        vec3 head = normalize(start + velocity * travel);
        if (dot(dir, head) < 0.82) continue;
        vec3 tail = normalize(start + velocity * max(travel - 0.46 * COMET_TRAIL, 0.0));
        vec3 axis = head - tail;
        float along = clamp(dot(dir - tail, axis) / max(dot(axis, axis), 1e-6), 0.0, 1.0);
        float offAxis = length(dir - tail - axis * along);
        float width = mix(0.0009, 0.0040, along);
        float trail = exp(-offAxis * offAxis / (width * width)) * along * along;
        float toHead = length(dir - head);
        float core = exp(-toHead * toHead / 0.000016) + exp(-toHead * 80.0) * 0.35;
        float fade = smoothstep(0.0, 0.6, local) * (1.0 - smoothstep(duration - 1.6, duration, local));
        vec3 trailColor = mix(vec3(0.20, 0.45, 1.00), vec3(0.60, 1.00, 0.98), along);
        total += (trailColor * trail + vec3(0.85, 0.98, 1.0) * core) * fade;
    }
#endif
    return total;
}

float band(float v, float center, float width) {
    float d = (v - center) / width;
    return exp(-d * d);
}

vec3 cometRibbon(vec2 q, float len, float spread, float seed, float trailGain, float headGain) {
    float s = q.x / len;
    if (s < -0.06 || s > 1.30) return vec3(0.0);
    float along = clamp(s, 0.0, 1.0);
    float width = 0.0035 + spread * pow(along, 1.25);
    float v = q.y - 0.11 * len * along * (1.0 - along);
    float n = v / width;
    if (abs(n) > 5.0) return vec3(0.0);

    float flow = frameTimeCounter * 0.05;
    float streak = valueNoise(vec2(s * 7.0 - flow * 6.0 + seed, n * 5.0));
    float thread = valueNoise(vec2(s * 2.5 - flow * 2.0 + seed, n * 13.0 + 7.0));
    float grain = 0.55 + 0.90 * streak * thread;
    float fade = smoothstep(-0.01, 0.07, s) * (1.0 - smoothstep(0.75, 1.30, s));

    vec3 color = vec3(0.62, 1.00, 1.00) * band(n, 0.10, 0.20) * 1.35 * (1.0 - 0.45 * along);
    color += vec3(0.04, 0.85, 0.78) * band(n, -0.55, 0.30) * grain;
    color += vec3(0.62, 0.16, 0.82) * band(n, -1.25, 0.34) * grain * 0.90;
    color += vec3(0.08, 0.42, 1.00) * band(n, 0.75, 0.55) * grain * 0.85;
    color += vec3(0.02, 0.10, 0.55) * band(n, 0.0, 2.3) * (0.45 + 0.55 * streak);
    color *= fade * trailGain;

#ifdef ICONIC_DETAIL
    vec2 dustCell = floor(vec2(q.x, v) * 260.0);
    float dust = step(0.975, hash13(vec3(dustCell, 5.0 + seed)));
    float glint = 0.6 + 0.4 * sin(frameTimeCounter * 2.0 + dust * 40.0 + dustCell.x);
    color += vec3(0.70, 0.85, 1.00) * dust * glint * band(n, -0.4, 1.8) * fade * smoothstep(0.1, 0.35, s) * trailGain;
#endif

    float head = length(q);
    color += vec3(0.80, 0.98, 1.00) * exp(-head * head / 0.000045) * 1.4 * headGain;
    color += vec3(0.10, 0.55, 1.00) * exp(-head * 55.0) * 0.55 * headGain;
    return color;
}

vec3 cometPath(float progress) {
    float azimuth = radians(float(ICONIC_AZIMUTH)) + mix(0.75, -0.65, progress);
    float elevation = mix(0.82, 0.24, progress) + 0.07 * sin(progress * 3.14159);
    float flatLength = cos(elevation);
    return vec3(sin(azimuth) * flatLength, sin(elevation), -cos(azimuth) * flatLength);
}

vec3 iconicComet(vec3 dir) {
#ifdef ICONIC_COMET
#if ICONIC_FREQUENCY == 1
    const float period = 300.0;
    const float duration = 60.0;
#elif ICONIC_FREQUENCY == 2
    const float period = 150.0;
    const float duration = 60.0;
#elif ICONIC_FREQUENCY == 3
    const float period = 75.0;
    const float duration = 50.0;
#else
    const float period = 60.0;
    const float duration = 60.0;
#endif
    float local = mod(frameTimeCounter, period);
    if (local > duration) return vec3(0.0);
    float progress = local / duration;

    vec3 head = cometPath(progress);
    if (dot(dir, head) < 0.20) return vec3(0.0);
    vec3 velocity = normalize(cometPath(progress + 0.01) - head);
    vec3 toward = normalize(-velocity + vec3(0.0, 0.45, 0.0));
    vec3 ex = normalize(toward - head * dot(toward, head));
    vec3 ey = cross(head, ex);
    vec2 q = vec2(dot(dir, ex), dot(dir, ey)) / max(dot(dir, head), 0.2);

    float len = 1.60 * ICONIC_TRAIL_LENGTH * mix(0.35, 1.0, smoothstep(0.0, 0.25, progress));
    vec3 color = cometRibbon(q, len, 0.150, 0.0, ICONIC_TRAIL_INTENSITY, ICONIC_GLOW);
#ifdef ICONIC_DETAIL
    float split = smoothstep(0.35, 1.0, progress);
    if (split > 0.0) {
        vec2 piece = q - vec2(0.03 + 0.11 * split, -0.012 - 0.055 * split);
        piece = vec2(piece.x * 0.985 + piece.y * 0.17, piece.y * 0.985 - piece.x * 0.17);
        float strength = 0.55 * smoothstep(0.35, 0.45, progress);
        color += cometRibbon(piece, len * 0.38, 0.016, 23.0, ICONIC_TRAIL_INTENSITY, ICONIC_GLOW) * strength;
    }
#endif
    return color * smoothstep(0.0, 0.08, progress) * (1.0 - smoothstep(0.85, 1.0, progress));
#else
    return vec3(0.0);
#endif
}

vec3 aurora(vec3 dir, float dither) {
#ifdef AURORA
    if (dir.y < 0.04) return vec3(0.0);
    float time = frameTimeCounter * 0.020 * AURORA_SPEED;
#if AURORA_COLOR == 0
    vec3 lower = vec3(0.08, 1.00, 0.62);
    vec3 middle = vec3(0.05, 0.85, 0.92);
    vec3 upper = vec3(0.15, 0.45, 1.00);
#elif AURORA_COLOR == 1
    vec3 lower = vec3(0.08, 1.00, 0.62);
    vec3 middle = vec3(0.12, 0.55, 1.00);
    vec3 upper = vec3(0.70, 0.22, 1.00);
#else
    vec3 lower = vec3(0.25, 0.60, 1.00);
    vec3 middle = vec3(0.58, 0.28, 1.00);
    vec3 upper = vec3(0.98, 0.25, 0.72);
#endif
    vec3 total = vec3(0.0);
    for (int i = 0; i < AURORA_STEPS; i++) {
        float layer = (float(i) + 0.3 + dither * 0.4) / float(AURORA_STEPS);
        vec2 p = dir.xz * ((1.0 + layer * 0.42) / (dir.y + 0.16));
        float warp = valueNoise(p * 1.3 + vec2(time * 1.5, -time));
        vec2 q = vec2(p.x * 0.75 + warp * 1.10 + time, p.y * 1.55 + warp * 0.55 - time * 0.6);
        float ridge = 1.0 - abs(valueNoise(q) * 2.0 - 1.0);
        float curtain = pow(ridge, 14.0);
        float patches = smoothstep(0.38, 0.74, valueNoise(p * 0.55 + vec2(-time * 0.8, time * 0.5) + 19.0));
        float rays = 0.20 + 1.60 * smoothstep(0.30, 0.80, valueNoise(vec2(q.x * 13.0 + time * 7.0, q.y * 0.8)));
        vec3 tone = mix(lower, middle, smoothstep(0.0, 0.5, layer));
        tone = mix(tone, upper, smoothstep(0.45, 1.0, layer));
        float profile = smoothstep(0.0, 0.08, layer) * (1.0 - layer);
        total += tone * curtain * patches * rays * profile;
    }
    float fade = smoothstep(0.04, 0.22, dir.y) * (1.0 - smoothstep(0.75, 1.0, dir.y) * 0.6);
    return total * (2.8 / float(AURORA_STEPS)) * fade * AURORA_BRIGHTNESS;
#else
    return vec3(0.0);
#endif
}

vec3 sunAndMoon(vec3 dir, vec3 sunDir) {
    float toSun = dot(dir, sunDir);
    float visibleSun = smoothstep(-0.08, 0.02, sunDir.y);
    float disc = smoothstep(0.99905, 0.99935, toSun);
    float glow = pow(max(toSun, 0.0), 180.0) * 0.40 + pow(max(toSun, 0.0), 12.0) * 0.14;
    vec3 sunColor = mix(vec3(1.0, 0.56, 0.26), vec3(1.0, 0.95, 0.82), smoothstep(0.0, 0.35, sunDir.y));
    vec3 result = sunColor * (disc + glow) * visibleSun;

    vec3 moonDir = -sunDir;
    float toMoon = dot(dir, moonDir);
    float visibleMoon = smoothstep(-0.08, 0.04, moonDir.y);
    if (toMoon > 0.998) {
        vec3 right = normalize(cross(moonDir, vec3(0.0, 0.0, 1.0)));
        vec3 upward = cross(right, moonDir);
        vec2 local = vec2(dot(dir, right), dot(dir, upward)) / 0.026;
        float body = 1.0 - smoothstep(0.92, 1.0, length(local));
        float phase = float(moonPhase) / 8.0 * 6.2831853;
        float depth = sqrt(max(1.0 - dot(local, local), 0.0));
        float lit = smoothstep(-0.12, 0.12, local.x * sin(phase) + depth * cos(phase));
        result += vec3(0.86, 0.92, 1.0) * body * (0.010 + 0.97 * lit) * visibleMoon;
    }
    result += vec3(0.25, 0.45, 0.75) * pow(max(toMoon, 0.0), 220.0) * 0.35 * visibleMoon;
    return result;
}

#endif
