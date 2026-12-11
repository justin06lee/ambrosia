// The materials as a C++ header for our KWin effect (glass/effect): how each
// one blurs and saturates what is behind it, and the lens a pane is. The
// order is the protocol's (glass/protocol/ambrosia-glass-v1.xml, enum
// material): a pane names its material by that number.

import * as t from "../../../design/tokens";
import { rgba } from "../color";
import { kawaseFor } from "../kawase";
import { HEADER } from "./shared";

/** The materials in the protocol's order: the design's, then the dark
 *  names of those the compositor draws by a law (the shell names such a one
 *  by its dark name where the session is dark; clear's from version 2). */
export const GLASS_MATERIALS = ["thin", "regular", "thick", "clear", "backdrop", "regular_dark", "clear_dark", "thin_dark", "thick_dark"] as const;

/** A law: what is behind times `gain` less `knee` times its lightness,
 *  plus `lift`; the knee under a small pane and under a large one. */
export interface GlassLaw {
  gain: number;
  knee: [number, number];
  lift: number;
}

export interface GlassMaterial extends GlassLaw {
  blur: number;
  saturate: number;
  /** Has a law: a client bound at version 2 lays no tint over it. */
  whole: boolean;
  /** The same law for a pane whose owner lays the material's tint over it
   *  (a version 1 client, KWin's own windows): what, under that tint, comes
   *  to the law wherever nothing is clipped. */
  tinted: GlassLaw;
}

const PLAIN: GlassLaw = { gain: 1, knee: [0, 0], lift: 0 };

/** What the compositor does behind a material: its blur, its saturation,
 *  and its law, where it has one. */
export function glassMaterial(name: (typeof GLASS_MATERIALS)[number]): GlassMaterial {
  const dark = name.endsWith("_dark");
  const m: t.Material = t.material[(dark ? name.slice(0, -5) : name) as keyof typeof t.material];
  if (dark && !m.law) throw new Error(`${name}: the material has no law of its own in Dark`);
  if (!m.law) return { blur: m.blur, saturate: m.saturate, ...PLAIN, whole: false, tinted: PLAIN };
  const law = dark ? m.law.dark : m.law.light;
  const knee = law.knee ?? [0, 0];
  // The tint is a gray: `level` of white at `a`. Under it, a share 1 - a shows.
  const tint = rgba(dark ? m.tint.dark : m.tint.light);
  const level = (tint.r + tint.g + tint.b) / 3 / 255;
  const share = 1 - tint.a;
  const round = (n: number) => Number(n.toFixed(4));
  return {
    blur: m.blur, saturate: law.saturate, gain: law.gain, knee, lift: law.lift, whole: true,
    tinted: { gain: round(law.gain / share), knee: [round(knee[0] / share), round(knee[1] / share)], lift: round((law.lift - tint.a * level) / share) },
  };
}

/** A law's knee under a pane whose smaller side is `side` pixels
 *  (glass.cpp does the same). */
export function kneeFor(law: GlassLaw, side: number): number {
  const { small, large } = t.glass.tone;
  const along = Math.min(1, Math.max(0, (side - small) / (large - small)));
  return law.knee[0] + (law.knee[1] - law.knee[0]) * along;
}

/** What shows of a color (red, green, blue of 255) lying flat behind a pane
 *  of a material, the pane's smaller side `side` pixels: the shader's
 *  arithmetic (shaders/onscreen.frag: the color matrix, the tone, the
 *  lift), for holding the tokens to what was measured. With `tinted`, a
 *  pane whose owner lays the material's tint over what the compositor
 *  drew (which can hold nothing above white or below black). */
export function glassShows(name: (typeof GLASS_MATERIALS)[number], rgb: [number, number, number], side: number, tinted = false): [number, number, number] {
  const m = glassMaterial(name);
  const law = tinted ? m.tinted : m;
  const c = rgb.map((v) => v / 255);
  const light = 0.2126 * c[0]! + 0.7152 * c[1]! + 0.0722 * c[2]!;
  const tone = Math.max(law.gain - kneeFor(law, side) * light, 0);
  const drawn = c.map((v) => Math.min(1, Math.max(0, (light + m.saturate * (v - light)) * tone + law.lift)));
  if (!tinted) return drawn.map((v) => 255 * v) as [number, number, number];
  const dark = name.endsWith("_dark");
  const tint = rgba(t.material[(dark ? name.slice(0, -5) : name) as keyof typeof t.material].tint[dark ? "dark" : "light"]);
  return drawn.map((v, i) => 255 * v * (1 - tint.a) + tint.a * [tint.r, tint.g, tint.b][i]!) as [number, number, number];
}

const f = (n: number) => (Number.isInteger(n) ? `${n}.0f` : `${n}f`);

export function glassTokens(): string {
  const rows = GLASS_MATERIALS.map((name) => {
    const m = glassMaterial(name);
    const k = kawaseFor(m.blur);
    const law = (l: GlassLaw) => `{${f(l.gain)}, ${f(l.knee[0])}, ${f(l.knee[1])}, ${f(l.lift)}}`;
    return `    {"${name}", ${k.iterations}, ${f(k.offset)}, ${k.expand}, ${f(m.saturate)}, ${law(m)}, ${law(m.tinted)}}, // blur(${m.blur}px)`;
  });
  const r = t.glass.refraction;
  return `// ${HEADER}
#pragma once

namespace Ambrosia::Tokens {

// A material's blur as the effect's dual Kawase passes: how many times the
// background is halved, the sampling offset, and how far outside a pane the
// blur reads (tools/gen/kawase.ts finds them from the design's blur radius).
// A law: what is behind, saturated, times gain less knee times its own
// lightness, plus lift (1, 0, 0: as it is). The knee is kneeSmall under a
// pane up to toneSmall pixels on its smaller side, kneeLarge from toneLarge.
struct Law {
    float gain;
    float kneeSmall;
    float kneeLarge;
    float lift;
};

struct Material {
    const char *name;
    int iterations;
    float offset;
    int expand;
    float saturation;
    // The material's law where the compositor draws it whole (a pane of a
    // version 2 client), and the same for a pane whose owner lays the
    // material's tint over it (a version 1 client, KWin's own windows).
    Law whole;
    Law tinted;
};

inline constexpr Material materials[] = {
${rows.join("\n")}
};
inline constexpr int materialCount = ${GLASS_MATERIALS.length};
inline constexpr float toneSmall = ${f(t.glass.tone.small)};
inline constexpr float toneLarge = ${f(t.glass.tone.large)};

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
