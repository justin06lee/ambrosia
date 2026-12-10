// The materials as a C++ header for our KWin effect (glass/effect): how each
// one blurs and saturates what is behind it, and the lens a pane is. The
// order is the protocol's (glass/protocol/ambrosia-glass-v1.xml, enum
// material): a pane names its material by that number.

import * as t from "../../../design/tokens";
import { kawaseFor } from "../kawase";
import { HEADER } from "./shared";

/** The materials in the protocol's order: the design's, then those that
 *  the compositor treats differently where the session is dark (the shell
 *  names such a one by its dark name there). */
export const GLASS_MATERIALS = ["thin", "regular", "thick", "clear", "backdrop", "regular_dark"] as const;

/** What the compositor does behind a material: its blur, its saturation,
 *  and its tone (what is behind times gain less knee times its lightness). */
export function glassMaterial(name: (typeof GLASS_MATERIALS)[number]): { blur: number; saturate: number; gain: number; knee: number } {
  const dark = name.endsWith("_dark");
  const m: t.Material = t.material[(dark ? name.slice(0, -5) : name) as keyof typeof t.material];
  if (dark && !m.dark) throw new Error(`${name}: the material has nothing of its own in Dark`);
  return dark ? { blur: m.blur, ...m.dark! } : { blur: m.blur, saturate: m.saturate, gain: 1, knee: 0 };
}

const f = (n: number) => (Number.isInteger(n) ? `${n}.0f` : `${n}f`);

export function glassTokens(): string {
  const rows = GLASS_MATERIALS.map((name) => {
    const m = glassMaterial(name);
    const k = kawaseFor(m.blur);
    return `    {"${name}", ${k.iterations}, ${f(k.offset)}, ${k.expand}, ${f(m.saturate)}, ${f(m.gain)}, ${f(m.knee)}}, // blur(${m.blur}px)`;
  });
  const r = t.glass.refraction;
  return `// ${HEADER}
#pragma once

namespace Ambrosia::Tokens {

// A material's blur as the effect's dual Kawase passes: how many times the
// background is halved, the sampling offset, and how far outside a pane the
// blur reads (tools/gen/kawase.ts finds them from the design's blur radius).
struct Material {
    const char *name;
    int iterations;
    float offset;
    int expand;
    float saturation;
    // The tone: what is behind, saturated, times gain less knee times its
    // own lightness (1 and 0: as it is).
    float gain;
    float knee;
};

inline constexpr Material materials[] = {
${rows.join("\n")}
};
inline constexpr int materialCount = ${GLASS_MATERIALS.length};

// What a surface that only asks for a blur gets (other apps, by KDE's or
// the ext protocol), and a menu of such an app.
inline constexpr int fallbackMaterial = ${GLASS_MATERIALS.indexOf("regular")};
inline constexpr int menuMaterial = ${GLASS_MATERIALS.indexOf("thick")};

// The lens a rounded pane is: a slab of glass \`depth\` pixels thick whose
// rim rounds down over \`bevel\` pixels; light bends in it as in glass of
// \`index\`; a pane whose half-side is \`whole\` pixels or more has all
// of the depth, a smaller one a share (shaders/onscreen.frag, lensShift).
struct Lens {
    float bevel;
    float depth;
    float index;
    float whole;
};
inline constexpr Lens lens = {${f(r.bevel)}, ${f(r.depth)}, ${f(r.index)}, ${f(r.whole)}};

// The room's light, which the lens's bevel throws back: toward it on the
// screen (x right, y down) and how bright the rim shows it.
struct Light {
    float x;
    float y;
    float strength;
};
inline constexpr Light light = {${f(Number(Math.cos(((r.specularAngle - 90) * Math.PI) / 180).toFixed(4)))}, ${f(Number(Math.sin(((r.specularAngle - 90) * Math.PI) / 180).toFixed(4)))}, ${f(r.specular)}};

// Grain over the blur, against banding: a share of full white.
inline constexpr float noise = ${f(t.glass.noise)};

} // namespace Ambrosia::Tokens
`;
}
