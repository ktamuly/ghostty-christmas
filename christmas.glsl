// set any of these to 0.0 to turn it off
const float SMOKE = 0.55;
const float STARS = 0.9;
const float TREE_LIGHTS = 1.0;
const float WINDOWS = 0.30;
const float SNOWFALL = 0.45;
const float SURPRISES = 1.0;

const float STRIPE_SPEED = 0.35;
const float GLOW = 0.30;
const float SNOW_AMOUNT = 0.5;
const float MIN_JUMP = 10.0; // in letters

const float DOWN = 1.0; // -1.0 on linux
const vec2 IMG = vec2(1800.0, 1170.0);
const float LIFE = 1.1;
const vec3 RED = vec3(0.86, 0.13, 0.20);
const vec3 WHITE = vec3(1.0, 0.96, 0.92);
const vec3 WARM = vec3(1.0, 0.62, 0.34);
const vec2 MOON = vec2(1330.0, 250.0);

float hash1(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}
float vnoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash1(i), hash1(i + vec2(1.0, 0.0)), f.x),
               mix(hash1(i + vec2(0.0, 1.0)), hash1(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
    return vnoise(p) * 0.55 + vnoise(p * 2.1 + 7.3) * 0.30 + vnoise(p * 4.3 + 1.9) * 0.15;
}

vec3 toLinear(vec3 c) {
    return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}
float isCursor(vec3 c) {
    float d = min(distance(c, iCurrentCursorColor.rgb), distance(c, toLinear(iCurrentCursorColor.rgb)));
    return 1.0 - smoothstep(0.06, 0.22, d);
}

float seg(vec2 p, float ax, float ay, float bx, float by, float r) {
    vec2 a = vec2(ax, ay);
    vec2 b = vec2(bx, by) - a;
    p -= a;
    return length(p - b * clamp(dot(p, b) / dot(b, b), 0.0, 1.0)) - r;
}
float deer(vec2 p) {
    float d = min(seg(p, -9.0, 0.0, 7.0, -1.0, 3.4), seg(p, 7.0, -1.0, 12.0, -9.0, 2.0));
    d = min(d, min(seg(p, 12.0, -9.0, 17.0, -8.0, 1.8), seg(p, 12.0, -10.0, 9.0, -17.0, 0.6)));
    d = min(d, min(seg(p, 11.0, -13.0, 14.5, -17.0, 0.6), seg(p, 7.0, 1.0, 13.0, 7.0, 0.9)));
    d = min(d, min(seg(p, 6.0, 1.0, 9.0, 9.0, 0.9), seg(p, -8.0, 1.0, -14.0, 8.0, 0.9)));
    return min(d, seg(p, -8.0, 1.0, -9.0, 9.0, 0.9));
}
float sleigh(vec2 p) {
    float d = min(seg(p, -14.0, -2.0, 8.0, 0.0, 5.0), seg(p, -15.0, -3.0, -19.0, -11.0, 2.0));
    d = min(d, min(seg(p, -18.0, 9.0, 14.0, 9.0, 0.8), seg(p, 14.0, 9.0, 18.0, 4.0, 0.8)));
    d = min(d, min(seg(p, -8.0, 3.0, -8.0, 9.0, 0.6), seg(p, 5.0, 3.0, 5.0, 9.0, 0.6)));
    d = min(d, min(seg(p, -4.0, -9.0, -4.0, -5.0, 4.6), length(p - vec2(-3.0, -16.0)) - 3.0));
    return min(d, min(seg(p, -4.0, -19.0, -10.0, -20.0, 1.3), length(p - vec2(-13.0, -11.0)) - 5.0));
}

void scene(inout vec3 rgb, vec3 src, vec2 px) {
    // skip text
    float lum = dot(src, vec3(0.299, 0.587, 0.114));
    float keep = 1.0 - smoothstep(0.28, 0.50, lum);
    if (lum > 0.62) return;
    // screen to image coords
    float sc = max(iResolution.x / IMG.x, iResolution.y / IMG.y);
    vec2 p = IMG - (iResolution.xy - px) / sc;
    float t = mod(iTime, 3600.0);
    vec3 add = vec3(0.0);

    // stars
    if (p.y < 520.0) {
        vec2 g = p / 62.0;
        vec2 id = floor(g);
        float r = hash1(id + 3.1);
        if (r < 0.42) {
            vec2 c = (id + 0.15 + 0.7 * vec2(hash1(id + 11.0), hash1(id + 23.0))) * 62.0;
            float d = distance(p, c);
            float speed = 0.6 + 2.2 * hash1(id + 5.0);
            float tw = 0.5 + 0.5 * sin(t * speed + r * 90.0);
            tw = 0.12 + 0.88 * tw * tw;
            float size = 0.8 + 0.9 * hash1(id + 31.0);
            float core = smoothstep(size + 0.9, size * 0.3, d) + 0.16 * exp(-d * d / (size * size * 9.0));
            float sky = smoothstep(500.0, 260.0, p.y) * smoothstep(70.0, 130.0, distance(p, vec2(1330.0, 250.0)));
            add += vec3(0.85, 0.93, 1.0) * core * tw * sky * STARS;
        }
    }

    // smoke
    vec2 s = p - vec2(1257.0, 830.0);
    float up = -s.y;
    if (up > -4.0 && up < 330.0 && s.x > -90.0 && s.x < 210.0) {
        float k = clamp(up / 330.0, 0.0, 1.0);
        float bend = 75.0 * k * k + sin(up * 0.021 - t * 0.55) * 20.0 * k + sin(up * 0.047 - t * 0.9) * 7.0 * k;
        float width = 6.0 + 44.0 * k;
        float x = (s.x - bend) / width;
        float n = fbm(vec2(s.x * 0.030 - bend * 0.02, up * 0.022 - t * 0.42));
        float dens = exp(-x * x * 1.6) * smoothstep(0.22, 0.72, n + 0.22 * (1.0 - k));
        dens *= smoothstep(-4.0, 12.0, up) * pow(1.0 - k, 1.3);
        rgb = mix(rgb, vec3(0.62, 0.71, 0.75), dens * SMOKE * keep);
    }

    // windows
    float cab = distance(p * vec2(1.0, 1.25), vec2(1235.0, 916.0 * 1.25));
    if (cab < 330.0) {
        float fl = 0.6 * vnoise(vec2(t * 1.7, 2.0)) + 0.4 * vnoise(vec2(t * 5.3, 9.0));
        add += vec3(1.0, 0.58, 0.24) * exp(-cab * cab / 14000.0) * fl * WINDOWS;
    }

    // tree lights
    if (p.x > 1490.0 && p.x < 1710.0 && p.y > 570.0 && p.y < 1040.0) {
        // nearest bulbs only
        float first = floor((p.y - 600.0) / 409.2 * 36.0 - 1.5) - 1.0;
        for (int i = 0; i < 4; i++) {
            float fi = first + float(i);
            if (fi < 0.0 || fi > 33.0) continue;
            float q = (fi + 1.5) / 36.0;
            vec2 c = vec2(1600.0 + sin(fi * 2.399) * 83.6 * pow(q, 0.85) * 0.85, 600.0 + 409.2 * q);
            float d = distance(p, c);
            if (d > 20.0) continue;
            float m = mod(fi, 3.0);
            vec3 col = m < 0.5 ? vec3(1.0, 0.74, 0.35) : (m < 1.5 ? vec3(1.0, 0.36, 0.30) : vec3(0.55, 0.85, 1.0));
            float b = 0.5 + 0.5 * sin(t * (0.9 + 0.9 * hash1(vec2(fi, 2.0))) + fi * 2.1);
            b = 0.15 + 0.85 * b * b;
            add += col * (smoothstep(3.2, 1.4, d) + 0.42 * exp(-d * d / 55.0)) * b * TREE_LIGHTS;
        }
        float star = distance(p, vec2(1600.0, 600.0));
        add += vec3(1.0, 0.82, 0.5) * exp(-star * star / 500.0) * (0.12 + 0.16 * sin(t * 1.3)) * TREE_LIGHTS;
    }

    // snow
    if (SNOWFALL > 0.0) {
        vec2 q = p - vec2(t * 4.0, t * 22.0);
        vec2 id = floor(q / 105.0);
        float r = hash1(id);
        if (r < 0.6) {
            vec2 c = (id + 0.25 + 0.5 * vec2(fract(r * 91.7), fract(r * 47.3))) * 105.0;
            c.x += sin(t * 0.7 + r * 60.0) * 18.0;
            float size = 1.1 + 1.4 * fract(r * 23.9);
            add += vec3(0.88, 0.94, 1.0) * smoothstep(size + 0.8, size * 0.2, distance(q, c)) * SNOWFALL;
        }
    }

    if (SURPRISES > 0.0 && p.y < 420.0) {
        float a = mod(t - 45.0, 300.0);
        if (a < 24.0) {
            vec2 c = vec2(-160.0 + 2120.0 * a / 24.0, 0.0);
            c.y = 252.0 + 26.0 * sin((c.x - MOON.x) * 0.006);
            vec2 q = p - c;
            if (abs(q.x) < 100.0 && abs(q.y) < 34.0) {
                q.y += 1.5 * sin(t * 5.0 + q.x * 0.05);
                float d = min(sleigh(q + vec2(44.0, 0.0)), min(deer(q - vec2(20.0, 0.0)), deer(q - vec2(58.0, 0.0))));
                d = min(d, seg(q, -36.0, -3.0, 66.0, -5.0, 0.35));
                vec3 ink = mix(vec3(0.02, 0.05, 0.08), vec3(0.36, 0.47, 0.54), smoothstep(40.0, 60.0, distance(p, MOON)));
                rgb = mix(rgb, ink, smoothstep(0.8, -0.5, d) * (1.0 - smoothstep(0.48, 0.60, lum)));
                float nose = distance(q, vec2(76.5, -8.0));
                add += vec3(1.0, 0.2, 0.15) * (smoothstep(2.0, 0.8, nose) + 0.5 * exp(-nose * nose / 26.0));
            } else if (q.x < -95.0 && q.x > -330.0 && abs(q.y) < 26.0) {
                vec2 id = floor(p / 13.0);
                vec2 g = (id + 0.2 + 0.6 * vec2(hash1(id + 2.0), hash1(id + 8.0))) * 13.0;
                float on = step(0.72, hash1(id + 17.0)) * (0.5 + 0.5 * sin(t * 9.0 + hash1(id) * 40.0));
                add += vec3(1.0, 0.85, 0.5) * smoothstep(1.7, 0.4, distance(p, g)) * on * (1.0 + q.x / 330.0);
            }
        }
        float n = floor((t + 60.0) / 83.0);
        float b = mod(t + 60.0, 83.0);
        if (b < 1.0) {
            vec2 s0 = vec2(350.0 + 800.0 * hash1(vec2(n, 1.0)), 40.0 + 120.0 * hash1(vec2(n, 2.0)));
            vec2 dir = normalize(vec2(1.0, 0.36));
            vec2 q = p - s0 - dir * 420.0 * b;
            float al = dot(q, dir);
            float ac = abs(dot(q, vec2(-dir.y, dir.x)));
            if (al < 2.0 && al > -130.0) add += vec3(0.9, 0.96, 1.0) * smoothstep(1.7, 0.2, ac) * pow(1.0 + min(al, 0.0) / 130.0, 2.0) * sin(b * 3.1416) * 0.9;
        }
    }
    if (SURPRISES > 0.0) {
        vec2 q = p - vec2(1731.0, 812.0);
        if (abs(q.x) < 14.0 && abs(q.y) < 8.0) {
            float o = mod(t, 47.0);
            float lid = smoothstep(20.0, 20.4, o) * smoothstep(29.0, 28.6, o) * (1.0 - smoothstep(0.14, 0.0, abs(o - 23.0))) * (1.0 - smoothstep(0.14, 0.0, abs(o - 26.2)));
            vec2 e = vec2(abs(q.x) - 5.2, q.y / max(lid, 0.05));
            float eye = smoothstep(3.4, 2.5, length(e)) * step(0.05, lid);
            rgb = mix(rgb, mix(vec3(0.03), vec3(1.0, 0.76, 0.28), smoothstep(1.0, 1.6, length(e))), eye * keep);
        }
    }
    rgb = min(rgb + add * keep * (1.0 - 0.5 * rgb), vec3(1.0));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);
    vec3 src = fragColor.rgb;
    scene(fragColor.rgb, src, DOWN > 0.0 ? fragCoord : vec2(fragCoord.x, iResolution.y - fragCoord.y));

    vec2 size = iCurrentCursor.zw;
    float h = size.y;
    if (h < 1.0) return;
    float dt = max(iTime - iTimeCursorChange, 0.0);
    vec2 mid = iCurrentCursor.xy + 0.5 * vec2(size.x, -h);
    vec2 rel = fragCoord - mid;
    vec2 e = abs(rel) - 0.5 * size;
    if (max(e.x, e.y) < 0.5) {
        float u = (rel.x + rel.y * DOWN) / (h * 0.40) - mod(iTime, 1000.0) * STRIPE_SPEED;
        float f = abs(fract(u) - 0.5) * 2.0;
        vec3 cane = mix(WHITE, RED, smoothstep(0.42, 0.58, f));
        cane *= 1.0 - 0.16 * smoothstep(0.1, 0.5, abs(rel.x) / size.x);
        cane += 0.25 * exp(-60.0 * pow(rel.x / size.x + 0.22, 2.0)) * (1.0 - f * 0.5);
        fragColor.rgb = mix(fragColor.rgb, min(cane, 1.0), isCursor(src));
        return;
    }
    if (dot(rel, rel) < h * h * 9.0) {
        // no glow when unfocused
        vec2 c1 = iCurrentCursor.xy + vec2(size.x * 0.5, -h + 2.5);
        vec2 c2 = iCurrentCursor.xy + vec2(size.x * 0.5, -2.5);
        float solid = max(isCursor(texture(iChannel0, c1 / iResolution.xy).rgb),
                          isCursor(texture(iChannel0, c2 / iResolution.xy).rgb));
        float d = length(max(e, 0.0)) / h;
        float breathe = 0.82 + 0.18 * sin(iTime * 1.8);
        float pop = 1.0 + 0.45 * exp(-dt * 7.0);
        float g = (0.7 * exp(-d * 5.0) + 0.3 * exp(-d * 1.9)) * smoothstep(2.4, 1.2, d) * GLOW * breathe * pop * step(0.5, solid);
        fragColor.rgb = min(fragColor.rgb + WARM * g * (1.0 - fragColor.rgb), 1.0);
    }

    if (SNOW_AMOUNT <= 0.0 || dt > LIFE) return;
    // snow on big jumps
    vec2 a = mid;
    vec2 b = iPreviousCursor.xy + 0.5 * vec2(size.x, -h);
    float len = distance(a, b);
    float cw = max(size.x, h * 0.35);
    if (len < cw * MIN_JUMP) return;
    vec2 dir = (b - a) / len;
    vec2 rp = fragCoord - a;
    float along = clamp(dot(rp, dir), 0.0, len);
    if (distance(rp, dir * along) > h * 2.2) return;

    float snow = 0.0;
    int count = int(clamp(len / cw, 12.0, 44.0) * SNOW_AMOUNT);
    for (int i = 0; i < count; i++) {
        float fi = float(i);
        vec2 seed = vec2(fi * 1.7, mod(floor(iTimeCursorChange * 60.0), 5000.0));
        float r1 = hash1(seed + 1.3);
        float r2 = hash1(seed + 4.7);
        float r3 = hash1(seed + 8.9);
        float s = len * (fi + r2) / float(count);
        float t = (dt + 0.15 * s / len) / (LIFE * (0.55 + 0.45 * r3));
        if (t > 1.0) continue;
        vec2 p = a + dir * s + vec2(r1 - 0.5, r3 - 0.5) * vec2(cw * 1.6, h * 0.7);
        p.x += sin(dt * (2.0 + 3.0 * r2) + r1 * 6.283) * h * 0.2 * t;
        p.y += DOWN * h * 1.3 * (0.4 + 0.6 * r1) * t * (0.4 + 0.6 * t);
        float rad = h * 0.07 * (0.5 + 0.8 * r3) * (1.0 - 0.3 * t);
        float d = distance(fragCoord, p);
        snow += (smoothstep(rad, rad * 0.35, d) + 0.12 * exp(-d * d / (rad * rad * 5.0)))
              * smoothstep(0.0, 0.08, t) * (1.0 - t * t) * (0.45 + 0.45 * r2);
    }
    fragColor.rgb = mix(fragColor.rgb, vec3(0.93, 0.97, 1.0), clamp(snow, 0.0, 0.85));
}
