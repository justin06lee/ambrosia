#version 140

// The last pass: liquid glass drawn inside one pane's continuous-curvature
// outline, refracting the blurred background through the curved bevel by
// Snell's law, applying the material's optical law, and lighting the bevel
// with macOS 27's measured vertical specular rim and color-preserving lift.
// Forked from KWin's blur (onscreen_rounded.frag).

uniform sampler2D texUnit;
uniform mat4 colorMatrix;
uniform float offset;
uniform vec2 halfpixel;
uniform vec4 box;
uniform vec4 cornerRadius;
uniform float opacity;
uniform float noise;
// The lens: the bevel's width and the glass's depth in pixels (a bevel of 0
// for a flat sheet), the glass's index of refraction, and the half-side
// (pixels) from which a pane has the whole depth.
uniform vec4 lens;
// A material's law: what is behind is multiplied by tone.x less tone.y
// times its own lightness, and tone.z of white is added (1, 0, 0: left as
// it is). Nothing is clipped between the saturation and here, so a strong
// color keeps its strength, as through a Mac's glass.
uniform vec3 tone;
// The room's light: which way it comes from on the screen (a unit vector
// toward it) and how bright the bevel shoulder shows it.
uniform vec3 light;
// One pixel of the screen in the texture's coordinates.
uniform vec2 texel;
// Rim parameters: x = specular rim strength, y = light-mode additive lift,
// z = dark appearance (0 light, 1 dark), w = outer cut-glass edge darkening.
uniform vec4 rim;
// Viewport scale (1.0 at 1x, 2.0 at 2x) so rim curves match across DPIs.
uniform float scale;

in vec2 uv;
in vec2 vertex;

out vec4 fragColor;

// Continuous-curvature superellipse rounded box fitted to macOS 27.2.1's
// measured ⌘Tab corner outline (expn = 2.64 with continuous turn-in 1.52 * r,
// clamped to minSide; 0.47 pt RMS across dy = 0.5..70.5 pt). Full circles and
// pill capsules (r >= minSide - 0.5) use true circular arcs (expn = 2.0).
float sdfGlass(vec2 position, vec2 center, vec2 extents, vec4 radius)
{
    vec2 p = position - center;
    float r = p.x > 0.0
        ? (p.y < 0.0 ? radius.y : radius.w)
        : (p.y < 0.0 ? radius.x : radius.z);
    float minSide = min(extents.x, extents.y);
    bool pill = r >= minSide - 0.5;
    float re = pill ? minSide : min(r * 1.52, minSide);
    vec2 q = abs(p) - extents + vec2(re);
    if (!pill && re > 1.0 && q.x > 0.0 && q.y > 0.0) {
        const float expn = 2.64;
        vec2 u = q / re;
        float k = pow(pow(u.x, expn) + pow(u.y, expn), 1.0 / expn);
        vec2 g = pow(max(u, vec2(1.0e-5)), vec2(expn - 1.0)) * pow(max(k, 1.0e-5), 1.0 - expn);
        return (k - 1.0) * re / max(length(g), 1.0e-4);
    }
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - re;
}

// Continuous outward unit normal matching sdfGlass: C1 across corner seams.
vec2 outwardGlass(vec2 position, vec2 center, vec2 extents, vec4 radius)
{
    vec2 p = position - center;
    float r = p.x > 0.0
        ? (p.y < 0.0 ? radius.y : radius.w)
        : (p.y < 0.0 ? radius.x : radius.z);
    float minSide = min(extents.x, extents.y);
    bool pill = r >= minSide - 0.5;
    float re = pill ? minSide : min(r * 1.52, minSide);
    vec2 q = abs(p) - extents + vec2(re);
    vec2 side = vec2(p.x < 0.0 ? -1.0 : 1.0, p.y < 0.0 ? -1.0 : 1.0);
    if (!pill && re > 1.0 && q.x > 0.0 && q.y > 0.0) {
        const float expn = 2.64;
        vec2 u = max(q / re, vec2(1.0e-5));
        vec2 g = pow(u, vec2(expn - 1.0));
        return normalize(g) * side;
    }
    if (q.x > 0.0 && q.y > 0.0) {
        return normalize(q) * side;
    }
    return q.x > q.y ? vec2(side.x, 0.0) : vec2(0.0, side.y);
}

// How far in from a place the background shows there, in pixels: `t` is
// how far the place is into the bevel (0 at the pane's edge, 1 where the
// flat top begins). The glass is a slab `depth` thick lying on the
// background, its rim rounded down along a convex squircle. Seen from
// straight above, a ray meets that surface at the angle its slope makes,
// bends toward the normal by Snell's law and goes on down through the
// glass's height: it lands further in by height * tan(i - r).
// (tools/gen/lens.ts is the same arithmetic, tested.)
float lensShift(float t, float bevel, float depth, float index)
{
    float u = 1.0 - t;
    float u2 = u * u;
    float u4 = u2 * u2;
    float under = max(1.0 - u4 * u4, 1.0e-4);
    float height = depth * pow(under, 0.125);
    float rise = depth / bevel * u4 * u2 * u * pow(under, -0.875);
    float len = sqrt(1.0 + rise * rise);
    float sinI = rise / len;
    float cosI = 1.0 / len;
    float sinR = sinI / index;
    float cosR = sqrt(1.0 - sinR * sinR);
    return height * (sinI * cosR - cosI * sinR) / (cosI * cosR + sinI * sinR);
}
// end lensShift

// How much of the light the surface there throws back instead of letting
// it through, over what the flat top does (Fresnel, as Schlick has it):
// nothing where the glass lies flat, nearly all where it stands upright.
float lensShine(float t, float bevel, float depth, float index)
{
    float u = 1.0 - t;
    float u2 = u * u;
    float u4 = u2 * u2;
    float under = max(1.0 - u4 * u4, 1.0e-4);
    float rise = depth / bevel * u4 * u2 * u * pow(under, -0.875);
    float cosI = 1.0 / sqrt(1.0 + rise * rise);
    float straight = (index - 1.0) / (index + 1.0);
    return (1.0 - straight * straight) * pow(1.0 - cosI, 5.0);
}
// end lensShine

// The last upsampling of the blur, read at a place.
vec4 blurred(vec2 at)
{
    vec4 sum = texture(texUnit, at + vec2(-halfpixel.x * 2.0, 0.0) * offset);
    sum += texture(texUnit, at + vec2(-halfpixel.x, halfpixel.y) * offset) * 2.0;
    sum += texture(texUnit, at + vec2(0.0, halfpixel.y * 2.0) * offset);
    sum += texture(texUnit, at + vec2(halfpixel.x, halfpixel.y) * offset) * 2.0;
    sum += texture(texUnit, at + vec2(halfpixel.x * 2.0, 0.0) * offset);
    sum += texture(texUnit, at + vec2(halfpixel.x, -halfpixel.y) * offset) * 2.0;
    sum += texture(texUnit, at + vec2(0.0, -halfpixel.y * 2.0) * offset);
    sum += texture(texUnit, at + vec2(-halfpixel.x, -halfpixel.y) * offset) * 2.0;
    return sum / 12.0;
}

float grain(vec2 place)
{
    return fract(sin(dot(place, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
}

void main(void)
{
    float f = sdfGlass(vertex, box.xy, box.zw, cornerRadius);

    vec4 color;
    float middle = min(box.z, box.w);
    float corner = min(min(cornerRadius.x, cornerRadius.y), min(cornerRadius.z, cornerRadius.w));
    float bevel = lens.x > 0.0 && corner > 0.0 ? min(lens.x, 3.0 * middle) : 0.0;
    float depth = lens.y * min(1.0, middle / max(lens.w, 1.0));
    float pxScale = max(scale, 1.0);
    vec2 out2 = vec2(0.0, -1.0);
    float t = 1.0;

    // Pure blurred Snell refraction (macOS 27 bends the blurred background
    // smoothly with zero sharp-ring seam and zero chromatic dispersion).
    if (bevel > 0.0 && f > -bevel) {
        t = clamp(-f / bevel, 0.0, 1.0);
        float room = max(middle + min(f, 0.0), 0.0);
        out2 = outwardGlass(vertex, box.xy, box.zw, cornerRadius);
        vec2 inward = -out2;
        vec2 toward = vec2(inward.x, -inward.y) * texel;
        float shift = min(lensShift(t, bevel, depth, lens.z), room);
        vec2 refrUv = clamp(uv + toward * shift, vec2(0.001), vec2(0.999));
        color = vec4(blurred(refrUv).rgb, 1.0);
    } else {
        color = blurred(uv);
    }

    // Material's optical law: saturation + non-clipping luminance response.
    color = color * colorMatrix;
    color.rgb = color.rgb * max(tone.x - tone.y * dot(color.rgb, vec3(0.2126, 0.7152, 0.0722)), 0.0) + vec3(tone.z);

    // macOS 27 vertical specular rim: measured symmetric top & bottom (out2.y^2),
    // 0.5 at 45° corners, 0 on vertical sides; razor-crisp 1pt outer edge +
    // silky 6pt inner bevel tail; color-preserving saturation & low-luminance lift.
    if (bevel > 0.0 && f > -bevel && rim.x > 0.0) {
        float edgeDp = max(-f, 0.0) / pxScale;
        // Measure from the outermost inside pixel center so the 1pt specular edge
        // hits the exact macOS peak at both 1x and 2x HiDPI.
        float rimDp = max(edgeDp - 0.5 / pxScale, 0.0);
        float vFace = out2.y * out2.y;
        float radial = 0.78 * exp(-rimDp * 2.4) + 0.22 * exp(-rimDp * 0.42);
        float r = radial * vFace * rim.x;

        if (rim.z > 0.5) {
            // Dark mode vibrant specular rim (fitted to macOS 27 Dock & ⌘Tab to 1.5/255):
            // boosts saturation so orange/green/purple gleam pure color rather than chalky white,
            // and adds low-luminance specular lift over dark areas.
            float lum = dot(color.rgb, vec3(0.2126, 0.7152, 0.0722));
            vec3 satEdge = vec3(lum) + (1.0 + 0.28 * r) * (color.rgb - vec3(lum));
            float liftEdge = 0.36 * pow(max(1.0 - lum, 0.0), 1.5);
            color.rgb = clamp(satEdge + vec3(liftEdge * r), 0.0, 1.0);
        } else {
            // Light mode vibrant specular rim (fitted to macOS 27.3 Golden Gate Light glass:
            // preserves wallpaper hue along the meniscus while attenuating lift over white).
            float lum = dot(color.rgb, vec3(0.2126, 0.7152, 0.0722));
            vec3 satEdge = vec3(lum) + (1.0 + 0.18 * r) * (color.rgb - vec3(lum));
            float liftEdge = rim.y * (1.0 - 0.50 * lum);
            color.rgb = clamp(satEdge + vec3(liftEdge * r), 0.0, 1.0);
        }

        // Subtle 0.5pt outer cut-glass edge darkening where vertical rim is absent (sides).
        if (rim.w > 0.0) {
            float sideEdge = (1.0 - smoothstep(0.0, 0.65, edgeDp)) * (1.0 - vFace);
            color.rgb *= 1.0 - sideEdge * rim.w;
        }
    }

    color.rgb = max(color.rgb + vec3(grain(gl_FragCoord.xy) * noise), vec3(0.0));

    float df = fwidth(f);
    float coverage = 1.0 - clamp(0.5 + f / df, 0.0, 1.0);

    // What is behind glass is the finished picture: opaque.
    fragColor = vec4(color.rgb, 1.0) * (opacity * coverage);
}
