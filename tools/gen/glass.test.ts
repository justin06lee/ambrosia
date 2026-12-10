import { expect, test } from "bun:test";
import { join } from "node:path";
import * as t from "../../design/tokens";
import { KAWASE_LEVELS, kawaseFor, kawaseSigma } from "./kawase";
import { GLASS_MATERIALS, glassMaterial, glassTokens } from "./targets/glass";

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
    expect((GLASS_MATERIALS as readonly string[]).includes(`${name}_dark`)).toBe(m.dark !== undefined);
  }
  const header = glassTokens();
  const listed = [...header.matchAll(/^\s+\{"(\w+)", /gm)].map((m) => m[1]);
  expect(listed).toEqual([...GLASS_MATERIALS]);
});

test("regular glass in Dark shows black, gray and white as a Mac's does", () => {
  // Measured (macOS 27, NSGlassEffectView regular, Dark, values of 255):
  // black shows as 20, mid gray 116 as 117 to 119, white as 153 to 179 (it
  // goes by what else is behind the pane). Ours: the tone, then the tint.
  const { gain, knee } = glassMaterial("regular_dark");
  const [, lightness, alpha] = t.material.regular.tint.dark.match(/oklch\(([\d.]+) [\d.]+ [\d.]+ \/ ([\d.]+)\)/)!.map(Number);
  const tint = 1.055 * Math.pow(lightness! ** 3, 1 / 2.4) - 0.055;
  const shown = (v: number) => 255 * ((1 - alpha!) * (v / 255) * (gain - (knee * v) / 255) + alpha! * tint);
  expect(Math.abs(shown(0) - 20)).toBeLessThan(4);
  expect(Math.abs(shown(116) - 118)).toBeLessThan(4);
  expect(shown(255)).toBeGreaterThan(150);
  expect(shown(255)).toBeLessThan(182);
});
