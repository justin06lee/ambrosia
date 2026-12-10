#version 140

// The last pass: the blurred background drawn back on the screen inside one
// pane's rounded outline, through the material's saturation and through the
// lens the pane is, with a little grain against banding. From KWin's blur
// (onscreen_rounded.frag).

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
// color keeps its strength, as through a Mac's glass. Regular glass in
// Dark lets darks through and holds whites down, the more the larger the
// pane (glass.cpp sets tone.y by the pane's size).
uniform vec3 tone;
// The room's light: which way it comes from on the screen (a unit vector
// toward it) and how bright the rim shows it.
uniform vec3 light;
// One pixel of the screen in the texture's coordinates.
uniform vec2 texel;

in vec2 uv;
in vec2 vertex;

out vec4 fragColor;

// KWin's (opengl/sdf.glsl): how far outside a rounded box a place is.
float sdfRoundedBox(vec2 position, vec2 center, vec2 extents, vec4 radius)
{
    vec2 p = position - center;
    float r = p.x > 0.0
        ? (p.y < 0.0 ? radius.y : radius.w)
        : (p.y < 0.0 ? radius.x : radius.z);
    vec2 q = abs(p) - extents + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

// Which way is out from there: straight off the nearest side, or along the
// corner's own radius.
vec2 outward(vec2 position, vec2 center, vec2 extents, vec4 radius)
{
    vec2 p = position - center;
    float r = p.x > 0.0
        ? (p.y < 0.0 ? radius.y : radius.w)
        : (p.y < 0.0 ? radius.x : radius.z);
    vec2 q = abs(p) - extents + vec2(r);
    vec2 side = vec2(p.x < 0.0 ? -1.0 : 1.0, p.y < 0.0 ? -1.0 : 1.0);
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
    float f = sdfRoundedBox(vertex, box.xy, box.zw, cornerRadius);

    vec4 color;
    // A pane's lens goes by its size, as a Mac's does: all of the glass's
    // depth where half its shorter side is lens.w or more, a share of it on
    // a smaller pane; the bevel no wider than three such halves; however
    // round the corners are. A square-cornered sheet is flat
    // (tools/gen/lens.ts, lensFor).
    float middle = min(box.z, box.w);
    float corner = min(min(cornerRadius.x, cornerRadius.y), min(cornerRadius.z, cornerRadius.w));
    float bevel = lens.x > 0.0 && corner > 0.0 ? min(lens.x, 3.0 * middle) : 0.0;
    float depth = lens.y * min(1.0, middle / max(lens.w, 1.0));
    if (bevel > 0.0 && f > -bevel) {
        float t = clamp(-f / bevel, 0.0, 1.0);
        // Never read past the pane's middle.
        float room = max(middle + min(f, 0.0), 0.0);
        // The texture's rows run upward, the screen's down.
        vec2 inward = -outward(vertex, box.xy, box.zw, cornerRadius);
        vec2 toward = vec2(inward.x, -inward.y) * texel;
        color = vec4(blurred(uv + toward * min(lensShift(t, bevel, depth, lens.z), room)).rgb, 1.0);
    } else {
        color = blurred(uv);
    }

    color = color * colorMatrix;
    color.rgb = color.rgb * max(tone.x - tone.y * dot(color.rgb, vec3(0.2126, 0.7152, 0.0722)), 0.0) + vec3(tone.z);
    // The bevel throws back the room's light where it stands steep: most
    // on the side facing the light, some on the side facing away (light
    // that came through the glass), a little all round.
    if (bevel > 0.0 && f > -bevel && light.z > 0.0) {
        vec2 out2 = outward(vertex, box.xy, box.zw, cornerRadius);
        float facing = dot(out2, light.xy);
        float lit = 0.2 + max(facing, 0.0) + 0.45 * max(-facing, 0.0);
        float shine = lensShine(clamp(-f / bevel, 0.0, 1.0), bevel, depth, lens.z);
        color.rgb = mix(color.rgb, vec3(1.0), clamp(shine * lit * light.z, 0.0, 1.0));
    }
    color.rgb = max(color.rgb + vec3(grain(gl_FragCoord.xy) * noise), vec3(0.0));

    float df = fwidth(f);
    float coverage = 1.0 - clamp(0.5 + f / df, 0.0, 1.0);

    // What is behind glass is the finished picture: opaque.
    fragColor = vec4(color.rgb, 1.0) * (opacity * coverage);
}
