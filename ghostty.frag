// Oppacrypt: curved glass for Ghostty.
// Colors come from the active palette, so this file needs no hex values.
// The README of the theme shows how to turn it on and off.

// Set a value to 0.0 to turn that part off. Lengths are parts of one text row.
// SCAN and FALLOFF work at half strength on a light theme.
const float BEND   = 0.34;  // curve of the glass edge
const float WARP   = 0.0;   // curve of the text. Above 0.0 the letters get softer (keep below 0.25).
const float CORNER = 0.90;  // radius of the window corners
const float SCAN   = 0.06;  // depth of the scan lines. The average brightness stays the same.
const float BLOOM  = 0.12;  // light around bright text, dark themes only
const float FALLOFF = 0.10; // darker toward the corners. This part costs contrast.
const float RIM    = 1.00;  // line around the glass, in the accent color when focused
const float OPEN   = 0.0;   // seconds a new window takes to open (needs animation)

const int ACCENT = 6; // ANSI slot of the rim color

vec3 decode(vec3 c) { return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), greaterThan(c, vec3(0.04045))); }
vec3 encode(vec3 c) { return mix(c * 12.92, 1.055 * pow(max(c, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055, greaterThan(c, vec3(0.0031308))); }

// Ghostty hands over sRGB or linear light, depending on alpha-blending.
// The window padding is plain background, so one texel there tells which.
bool linearInput() {
    vec3 pad = texelFetch(iChannel0, ivec2(1), 0).rgb;
    vec3 asLinear = abs(pad - decode(iBackgroundColor));
    vec3 asSrgb = abs(pad - iBackgroundColor);
    return dot(asLinear, vec3(1.0)) < dot(asSrgb, vec3(1.0));
}

vec3 cell(vec2 px, bool lin) {
    if (any(lessThan(px, vec2(0.0))) || any(greaterThanEqual(px, iResolution.xy))) return iBackgroundColor;
    vec3 c = texture(iChannel0, px / iResolution.xy).rgb;
    return lin ? encode(c) : c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    bool lin = linearInput();
    bool light = dot(iBackgroundColor, vec3(0.2126, 0.7152, 0.0722)) > 0.5;
    bool focused = iFocus > 0;

    // One text row in pixels. An underline cursor is thin, so fall back to a fixed size.
    float row = iCurrentCursor.w >= 10.0 ? iCurrentCursor.w : 20.0;
    vec2 mid = 0.5 * iResolution.xy;
    vec2 p = fragCoord - mid;

    if (OPEN > 0.0 && focused) {
        float t = clamp(iTime / OPEN, 0.0, 1.0);
        p.y /= max(t * t * (3.0 - 2.0 * t), 0.01);
    }

    // Barrel curve. The text has its own value: at 0.0 each letter stays on its exact pixels.
    vec2 n = p / mid;
    vec2 curve = n * n.yx * n.yx * row;
    vec2 q = p + curve * BEND;
    vec2 at = p + curve * WARP + mid;

    // Signed distance to the rounded edge of the glass, positive inside.
    float radius = CORNER * row;
    vec2 d = abs(q) - (mid - radius);
    float inside = radius - length(max(d, 0.0)) - min(max(d.x, d.y), 0.0);

    vec3 c = cell(at, lin);

    if (BLOOM > 0.0 && !light) {
        vec3 sum = vec3(0.0);
        for (int y = -2; y <= 2; y++)
            for (int x = -2; x <= 2; x++) {
                vec2 o = vec2(x, y);
                sum += max(cell(at + o * row * 0.11, lin) - iBackgroundColor, 0.0) * exp(-0.5 * dot(o, o));
            }
        c += sum * BLOOM / 6.2;
    }

    float period = max(3.0, round(row / 7.0));
    float soft = light ? 0.5 : 1.0;
    c *= 1.0 + 0.5 * SCAN * soft * cos(6.2831853 * fragCoord.y / period);
    c *= 1.0 - FALLOFF * soft * smoothstep(0.5, 2.0, dot(n, n));

    vec3 edge = focused ? iPalette[ACCENT] : mix(iBackgroundColor, iForegroundColor, 0.25);
    c = mix(c, edge, RIM * (1.0 - smoothstep(0.8, 2.2, abs(inside - 1.6))));

    vec3 frame = iBackgroundColor * (light ? 0.85 : 0.45);
    c = mix(frame, clamp(c, 0.0, 1.0), clamp(inside + 0.5, 0.0, 1.0));
    fragColor = vec4(lin ? decode(c) : c, 1.0);
}
