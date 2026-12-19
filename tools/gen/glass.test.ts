import { expect, test } from "bun:test";
import { join } from "node:path";
import * as t from "../../design/tokens";
import { KAWASE_LEVELS, kawaseFor, kawaseSigma } from "./kawase";
import { GLASS_MATERIALS, glassMaterial, glassShows, glassTokens, kneeFor } from "./targets/glass";

// The effect can't be run here: what can be held is that each material's
// blur settings give the softness the design asks for, and that the numbers
// a pane names its material by are the same on both sides of the protocol.

test("a wider offset or one more halving blurs more", () => {
  expect(kawaseSigma(3, 4)).toBeGreaterThan(kawaseSigma(3, 3));
  expect(kawaseSigma(4, 3)).toBeGreaterThan(kawaseSigma(3, 3));
});

test("each material's settings blur as its Gaussian does, within 3%", () => {
  for (const name of GLASS_MATERIALS) {
    const want = glassMaterial(name).blur;
    const k = kawaseFor(want);
    expect(Math.abs(kawaseSigma(k.iterations, k.offset) - want) / want).toBeLessThan(0.03);
    const level = KAWASE_LEVELS.find((l) => l.iterations === k.iterations)!;
    expect(k.offset).toBeLessThanOrEqual(level.max * 1.15);
    expect(k.expand).toBe(level.expand);
  }
});

test("heavier materials never take fewer halvings", () => {
  const by = (name: (typeof GLASS_MATERIALS)[number]) => kawaseFor(glassMaterial(name).blur).iterations;
  expect(by("thin")).toBeLessThanOrEqual(by("regular"));
  expect(by("regular")).toBeLessThanOrEqual(by("thick"));
  expect(by("clear")).toBeLessThanOrEqual(by("backdrop"));
});

test("the header lists every material in the protocol's order", async () => {
  const xml = await Bun.file(join(import.meta.dir, "../../glass/protocol/ambrosia-glass-v1.xml")).text();
  const entries = [...xml.matchAll(/<entry name="(\w+)" value="(\d+)"/g)].map((m) => [m[1], Number(m[2])]);
  expect(entries).toEqual(GLASS_MATERIALS.map((name, i) => [name, i]));
  expect(Object.keys(t.material).sort()).toEqual(GLASS_MATERIALS.filter((name) => !name.endsWith("_dark")).sort());
  // A material with its own ways in Dark has its dark name on the list, and no other has.
  for (const [name, m] of Object.entries(t.material) as [string, t.Material][]) {
    expect((GLASS_MATERIALS as readonly string[]).includes(`${name}_dark`)).toBe(m.law !== undefined);
  }
  const header = glassTokens();
  const listed = [...header.matchAll(/^\s+\{"(\w+)", /gm)].map((m) => m[1]);
  expect(listed).toEqual([...GLASS_MATERIALS]);
});

// A Mac's glass as measured (macOS 27.2, NSGlassEffectView over flat patches
// in a window of ours, 2026-12-10; glass/MEASURE.md): what lies behind and
// what shows, of 255, as the display has them (the glass works on those).
const GRAYS = [0, 18, 31, 45, 60, 75, 91, 108, 125, 142, 160, 179, 197, 216, 235, 255];
const MAC = {
  // Regular in Dark under a pane 60 high (small) and one 120 high (large).
  regularDarkSmall: [20, 39, 51, 64, 77, 89, 101, 114, 125, 135, 145, 154, 162, 169, 175, 179],
  regularDarkLarge: [20, 38, 50, 62, 73, 83, 93, 102, 109, 114, 119, 122, 122, 121, 118, 113],
  regularDark90: [20, 38, 50, 63, 75, 86, 96, 106, 114, 121, 127, 132, 135, 137, 137, 136],
  regularLight: [133, 142, 148, 154, 160, 166, 173, 180, 187, 194, 201, 210, 217, 225, 232, 240],
  clearDark: [25, 38, 47, 57, 68, 78, 90, 102, 114, 126, 139, 152, 165, 179, 192, 207],
  clearLight: [71, 84, 92, 102, 112, 122, 133, 144, 156, 167, 179, 192, 204, 217, 230, 244],
};
// Colors behind, and what shows of each: regular in Dark small and large,
// regular in Light, clear in Dark and in Light (under the 60 high pane).
const COLORS: [number[], number[], number[], number[], number[], number[]][] = [
  [[246, 33, 27], [255, 42, 32], [255, 39, 30], [255, 128, 118], [238, 39, 32], [255, 85, 78]],
  [[58, 252, 62], [31, 209, 35], [23, 161, 26], [94, 255, 98], [35, 214, 39], [81, 251, 85]],
  [[26, 13, 245], [44, 34, 255], [43, 33, 255], [139, 135, 255], [42, 32, 248], [87, 78, 255]],
  [[63, 253, 253], [30, 200, 211], [22, 148, 157], [91, 255, 255], [36, 212, 215], [82, 248, 252]],
  [[248, 36, 247], [255, 42, 255], [247, 38, 247], [255, 125, 255], [236, 39, 235], [255, 85, 255]],
  [[254, 255, 68], [191, 185, 24], [129, 125, 17], [248, 245, 80], [209, 208, 33], [246, 245, 80]],
  [[248, 120, 39], [248, 113, 26], [211, 96, 21], [255, 176, 100], [227, 106, 29], [255, 149, 75]],
  [[248, 121, 119], [242, 111, 106], [203, 93, 88], [255, 174, 168], [224, 106, 102], [255, 148, 144]],
  [[128, 253, 130], [88, 200, 90], [64, 144, 65], [146, 255, 148], [96, 212, 98], [139, 249, 140]],
  [[119, 117, 247], [117, 116, 249], [102, 101, 217], [180, 180, 255], [108, 106, 227], [150, 149, 255]],
];
const off = (ours: number[], mac: number[]) => Math.max(...ours.map((v, i) => Math.abs(v - mac[i]!)));
const gray = (name: Parameters<typeof glassShows>[0], v: number, side: number) => glassShows(name, [v, v, v], side)[0];

test("regular and clear glass show grays as a Mac's does, within 3 of 255", () => {
  expect(off(GRAYS.map((v) => gray("regular_dark", v, 60)), MAC.regularDarkSmall)).toBeLessThan(3);
  expect(off(GRAYS.map((v) => gray("regular_dark", v, 120)), MAC.regularDarkLarge)).toBeLessThan(3);
  expect(off(GRAYS.map((v) => gray("regular", v, 60)), MAC.regularLight)).toBeLessThan(3);
  // clear (Light & Dark) fitted directly to live macOS 27.3 Golden Gate (build 26C62, 2026-12-19)
  // 4-band neutral calibration: Light 0->45, 64->92, 128->139, 255->233; Dark 0->11, 64->68, 128->113, 255->186.
  for (const [bg, want] of [[0, 45], [64, 92], [128, 139], [255, 233]] as const) {
    expect(Math.abs(gray("clear", bg, 80) - want)).toBeLessThan(2);
  }
  for (const [bg, want] of [[0, 11], [64, 68], [128, 113], [255, 186]] as const) {
    expect(Math.abs(gray("clear_dark", bg, 80) - want)).toBeLessThan(2);
  }
});

test("regular glass in Dark dims with the pane's size, as a Mac's does", () => {
  // White behind a pane, by the pane's smaller side: 179 up to 60, 169 at
  // 70, 153 at 80, 136 at 90, 120 at 100, 113 from 120. Only regular in Dark.
  const white: [number, number][] = [[40, 179], [60, 179], [70, 169], [80, 153], [90, 136], [100, 120], [120, 113], [240, 113]];
  for (const [side, shown] of white) expect(Math.abs(gray("regular_dark", 255, side) - shown)).toBeLessThan(4);
  expect(off(GRAYS.map((v) => gray("regular_dark", v, 90)), MAC.regularDark90)).toBeLessThan(3);
  // Under a large pane white shows dimmer than a light gray does.
  expect(gray("regular_dark", 255, 120)).toBeLessThan(gray("regular_dark", 197, 120));
  for (const name of ["regular", "clear", "clear_dark"] as const) expect(kneeFor(glassMaterial(name), 60)).toBe(kneeFor(glassMaterial(name), 240));
});

test("a color keeps its strength through glass, as a Mac's does", () => {
  const each: [Parameters<typeof glassShows>[0], number, number][] = [["regular_dark", 60, 1], ["regular_dark", 120, 2], ["regular", 60, 3]];
  for (const [name, side, column] of each) {
    let worst = 0;
    for (const row of COLORS) worst = Math.max(worst, off(glassShows(name, row[0] as [number, number, number], side), row[column]!));
    expect(worst, name).toBeLessThan(10);
  }
  // Live macOS 27.3 Golden Gate (build 26C62, 2026-12-19) Dock over Nectar Night & Day:
  const liveDockDark: [[number, number, number], [number, number, number]][] = [
    [[73, 43, 136], [79, 43, 153]],
    [[73, 39, 123], [80, 42, 138]],
    [[143, 64, 37], [149, 58, 28]],
  ];
  for (const [inp, want] of liveDockDark) {
    expect(off(glassShows("clear_dark", inp, 80), want)).toBeLessThan(6);
  }
  const liveDockLight: [[number, number, number], [number, number, number]][] = [
    [[197, 150, 232], [203, 145, 246]],
    [[245, 173, 94], [255, 165, 58]],
    [[237, 180, 166], [240, 172, 153]],
  ];
  for (const [inp, want] of liveDockLight) {
    expect(off(glassShows("clear", inp, 80), want)).toBeLessThan(9);
  }
  // Red stays full under every one of them: nothing is laid over it.
  expect(glassShows("regular_dark", [246, 33, 27], 60)[0]).toBe(255);
  expect(glassShows("clear_dark", [246, 33, 27], 60)[0]).toBeGreaterThan(240);
});

test("a pane whose owner lays the tint over it shows the same, where nothing is clipped", () => {
  // KWin's own windows (the window strip, the outline) and a client at the
  // protocol's version 1 draw the tint themselves: under it the compositor
  // draws the law less the tint.
  for (const name of ["regular", "regular_dark", "clear", "clear_dark", "thin", "thin_dark", "thick", "thick_dark"] as const) {
    for (const side of [60, 120]) {
      for (const v of [30, 128, 220]) expect(Math.abs(gray(name, v, side) - glassShows(name, [v, v, v], side, true)[0]), `${name} ${v}`).toBeLessThan(1.5);
    }
  }
});

test("a tint says a law as nearly as a tint can", () => {
  // Where no compositor of ours is behind a pane (the web preview, KWin's
  // own blur), the tint over the picture shows black and white as the law
  // does, within 5 of 255 (regular in Dark has no such tint: its white
  // goes by the pane).
  const shade = (c: string) => {
    const [, lightness, alpha] = c.match(/oklch\(([\d.]+) [\d.]+ [\d.]+ \/ ([\d.]+)\)/)!.map(Number);
    const linear = lightness! ** 3;
    return { level: 255 * (linear <= 0.0031308 ? 12.92 * linear : 1.055 * Math.pow(linear, 1 / 2.4) - 0.055), alpha: alpha! };
  };
  const cases: [Parameters<typeof glassShows>[0], string][] = [["regular", t.material.regular.tint.light], ["clear", t.material.clear.tint.light]];
  for (const [name, tint] of cases) {
    const { level, alpha } = shade(tint);
    for (const v of [0, 255]) expect(Math.abs((1 - alpha) * v + alpha * level - gray(name, v, 60)), `${name} ${v}`).toBeLessThan(5);
  }
});

test("macOS 27.3 Golden Gate glassTint slider modulates regular glass at 0.0 (Clear) and 1.0 (Tinted)", () => {
  // Empirically measured live on macOS 27.3 Golden Gate NSGlassEffectView.regular (2026-12-19)
  // over 4-band neutral [0, 64, 128, 255]:
  // Light: 0.0 -> [113,144,175,239], 0.5 -> [144,167,192,242], 1.0 -> [187,201,216,247]
  // Dark : 0.0 -> [20,83,128,174],   0.5 -> [20,83,126,164],   1.0 -> [26,58,82,102]
  const applyTint = (name: Parameters<typeof glassShows>[0], v: number, tint: number) => {
    const m = glassMaterial(name);
    const isDark = name.endsWith("_dark");
    let gain = m.gain;
    let knee = kneeFor(m, 80);
    let lift = m.lift;
    if (!isDark) {
      if (tint < 0.5) {
        const s = (0.5 - tint) * 2;
        gain *= 1 + 0.286 * s;
        lift = Math.max(0, lift - 0.122 * s);
      } else if (tint > 0.5) {
        const s = (tint - 0.5) * 2;
        gain *= 1 - 0.388 * s;
        lift = Math.min(0.95, lift + 0.168 * s);
      }
    } else {
      if (tint < 0.5) {
        const s = (0.5 - tint) * 2;
        knee *= 1 - 0.10 * s;
      } else if (tint > 0.5) {
        const s = (tint - 0.5) * 2;
        gain *= 1 - 0.39 * s;
        knee *= 1 - 0.39 * s;
        lift = Math.min(0.45, lift + 0.024 * s);
      }
    }
    const L = v / 255;
    return Math.min(1, Math.max(0, L * Math.max(gain - knee * L, 0) + lift)) * 255;
  };
  const bands = [0, 64, 128, 255];
  expect(off(bands.map((v) => applyTint("regular", v, 0.0)), [113, 144, 175, 239])).toBeLessThan(12);
  expect(off(bands.map((v) => applyTint("regular", v, 1.0)), [187, 201, 216, 247])).toBeLessThan(12);
  expect(off(bands.map((v) => applyTint("regular_dark", v, 1.0)), [26, 58, 82, 102])).toBeLessThan(12);
  // Default 0.5 is exact identity
  for (const v of bands) {
    expect(applyTint("regular", v, 0.5)).toBeCloseTo(gray("regular", v, 80), 4);
    expect(applyTint("regular_dark", v, 0.5)).toBeCloseTo(gray("regular_dark", v, 80), 4);
  }
});
