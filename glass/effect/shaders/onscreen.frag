#version 140

// The last pass: liquid glass drawn inside one pane's continuous-curvature
// outline, refracting the live background through the curved bevel with
// crisp optical lensing at the rim transitioning smoothly into the blurred
// interior, applying the material's optical law, and lighting the bevel with
// physical directional specular highlights and inner meniscus depth.
// Forked from KWin's blur (onscreen_rounded.frag).

uniform sampler2D texUnit;
uniform sampler2D sharpUnit;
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
// Rim parameters: x = specular rim strength, y = inner meniscus trough,
// z = dark appearance (0 light, 1 dark), w = grazing edge dispersion.
uniform vec4 rim;
// Viewport scale (1.0 at 1x, 2.0 at 2x) so rim curves match across DPIs.
uniform float scale;

in vec2 uv;
in vec2 vertex;

out vec4 fragColor;

// Continuous-curvature superellipse rounded box (Apple G2-like corners):
// smooth exponent from 2.25 on full capsules (so pill ends remain graceful)
// to 3.0 on rounded rectangles (organic squircle shoulders with no kink).
float sdfGlass(vec2 position, vec2 center, vec2 extents, vec4 radius)
{
    vec2 p = position - center;
    float r = p.x > 0.0
        ? (p.y < 0.0 ? radius.y : radius.w)
        : (p.y < 0.0 ? radius.x : radius.z);
    float minSide = min(extents.x, extents.y);
    r = min(r, minSide);
    vec2 q = abs(p) - extents + vec2(r);
    if (r > 1.0 && q.x > 0.0 && q.y > 0.0) {
        float pill = clamp(r / max(minSide, 1.0), 0.0, 1.0);
        float expn = mix(3.0, 2.25, smoothstep(0.65, 1.0, pill));
        vec2 u = q / r;
        float k = pow(pow(u.x, expn) + pow(u.y, expn), 1.0 / expn);
        vec2 g = pow(max(u, vec2(1.0e-5)), vec2(expn - 1.0)) * pow(max(k, 1.0e-5), 1.0 - expn);
        return (k - 1.0) * r / max(length(g), 1.0e-4);
    }
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

// Continuous outward unit normal matching sdfGlass: C1 across corner seams so
// refraction and specular highlights wrap seamlessly around the bevel.
vec2 outwardGlass(vec2 position, vec2 center, vec2 extents, vec4 radius)
{
    vec2 p = position - center;
    float r = p.x > 0.0
        ? (p.y < 0.0 ? radius.y : radius.w)
        : (p.y < 0.0 ? radius.x : radius.z);
    float minSide = min(extents.x, extents.y);
    r = min(r, minSide);
    vec2 q = abs(p) - extents + vec2(r);
    vec2 side = vec2(p.x < 0.0 ? -1.0 : 1.0, p.y < 0.0 ? -1.0 : 1.0);
    if (r > 1.0 && q.x > 0.0 && q.y > 0.0) {
        float pill = clamp(r / max(minSide, 1.0), 0.0, 1.0);
        float expn = mix(3.0, 2.25, smoothstep(0.65, 1.0, pill));
        vec2 u = max(q / r, vec2(1.0e-5));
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

// Micro-antialiased sample of the crisp unblurred background behind the pane:
// used in the curved bevel lip so Snell refraction visibly bends real sharp
// imagery around the glass rim before smoothly melting into the blurred interior.
vec3 sharpAt(vec2 at)
{
    vec2 d = texel * max(scale, 1.0) * 0.8;
    vec2 lo = vec2(0.001);
    vec2 hi = vec2(0.999);
    vec3 c = texture(sharpUnit, clamp(at, lo, hi)).rgb * 0.44;
    c += texture(sharpUnit, clamp(at + vec2( d.x,  d.y), lo, hi)).rgb * 0.14;
    c += texture(sharpUnit, clamp(at + vec2(-d.x,  d.y), lo, hi)).rgb * 0.14;
    c += texture(sharpUnit, clamp(at + vec2( d.x, -d.y), lo, hi)).rgb * 0.14;
    c += texture(sharpUnit, clamp(at + vec2(-d.x, -d.y), lo, hi)).rgb * 0.14;
    return c;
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

    if (bevel > 0.0 && f > -bevel) {
        t = clamp(-f / bevel, 0.0, 1.0);
        // Never read past the pane's middle.
        float room = max(middle + min(f, 0.0), 0.0);
        out2 = outwardGlass(vertex, box.xy, box.zw, cornerRadius);
        // The texture's rows run upward, the screen's down.
        vec2 inward = -out2;
        vec2 toward = vec2(inward.x, -inward.y) * texel;
        float shift = min(lensShift(t, bevel, depth, lens.z), room);
        vec2 refrUv = clamp(uv + toward * shift, vec2(0.001), vec2(0.999));
        vec3 softCol = blurred(refrUv).rgb;

        // Clear optical lensing right inside the curved meniscus lip (outer ~19dp),
        // smoothly transitioning to the velvety blurred interior.
        float edgeDp = max(-f, 0.0) / pxScale;
        float lipWidth = min(19.0, (middle / pxScale) * 0.48);
        float lip = 1.0 - smoothstep(0.0, max(lipWidth, 2.0), edgeDp);
        float clarity = pow(lip, 1.8) * 0.85;

        // Subtle physical crown-glass dispersion only at the steep outer lip.
        float disp = clamp(shift * 0.036, 0.0, 2.4 * pxScale) * clarity * rim.w;
        vec3 crispCol;
        if (disp > 0.05) {
            crispCol.r = sharpAt(uv + toward * max(shift - disp, 0.0)).r;
            crispCol.g = sharpAt(refrUv).g;
            crispCol.b = sharpAt(uv + toward * min(shift + disp, room)).b;
        } else {
            crispCol = sharpAt(refrUv);
        }

        color = vec4(mix(softCol, crispCol, clarity), 1.0);
    } else {
        color = blurred(uv);
    }

    // Material's optical law: saturation + non-clipping luminance response.
    color = color * colorMatrix;
    color.rgb = color.rgb * max(tone.x - tone.y * dot(color.rgb, vec3(0.2126, 0.7152, 0.0722)), 0.0) + vec3(tone.z);

    if (bevel > 0.0 && f > -bevel) {
        float edgeDp = max(-f, 0.0) / pxScale;
        float facing = dot(out2, light.xy);

        // Inner meniscus refractive depth trough just inside the bright rim,
        // giving physical 3D glass thickness without muddying the interior.
        if (rim.y > 0.0) {
            float troughBand = smoothstep(0.8, 2.5, edgeDp) * (1.0 - smoothstep(2.5, 9.5, edgeDp));
            float shadowBias = 0.50 + 0.50 * clamp(-facing, 0.0, 1.0);
            color.rgb *= 1.0 - troughBand * shadowBias * rim.y;
        }

        // Broad Fresnel shoulder across the curved bevel.
        if (light.z > 0.0) {
            float lit = 0.12 + max(facing, 0.0) + 0.48 * max(-facing, 0.0);
            float shine = lensShine(t, bevel, depth, lens.z);
            color.rgb = mix(color.rgb, vec3(1.0), clamp(shine * lit * light.z, 0.0, 1.0));
        }

        // Directional crisp specular rim: razor-clean highlight gleaming along
        // the top-left curve and counter-reflecting along the bottom-right curve,
        // tapering smoothly along straight edges (macOS 26/27 Liquid Glass lip).
        if (rim.x > 0.0) {
            float rimLine = exp(-edgeDp * 2.15);
            float primaryLobe = pow(max(facing, 0.0), 1.65);
            float counterLobe = pow(max(-facing, 0.0), 1.95) * 0.68;
            float ambientRim = mix(0.22, 0.16, rim.z);
            float rimGlow = clamp((ambientRim + primaryLobe * 0.92 + counterLobe) * rimLine * rim.x, 0.0, 0.88);
            vec3 specTint = mix(vec3(1.0), clamp(color.rgb * 1.30 + vec3(0.50), 0.0, 1.0), 0.20);
            color.rgb = mix(color.rgb, specTint, rimGlow);

            // Delicate outer edge definition in Light mode so glass separates cleanly on white.
            if (rim.z < 0.5) {
                float outerEdge = 1.0 - smoothstep(0.0, 0.70, edgeDp);
                color.rgb *= 1.0 - outerEdge * 0.07;
            }
        }
    }

    color.rgb = max(color.rgb + vec3(grain(gl_FragCoord.xy) * noise), vec3(0.0));

    float df = fwidth(f);
    float coverage = 1.0 - clamp(0.5 + f / df, 0.0, 1.0);

    // What is behind glass is the finished picture: opaque.
    fragColor = vec4(color.rgb, 1.0) * (opacity * coverage);
}
