import { expect, test } from "bun:test";
import { join } from "node:path";
import * as t from "../../design/tokens";
import { lensFor, lensProfile, lensShift, lensShine } from "./lens";

// The effect can't be run here; its lens is a few lines of arithmetic, kept
// twice (here and in the shader). These hold the arithmetic to the physics
// and the shader to the same formula.

const lens = t.glass.refraction;

test("the glass stands on the background at its edge and is flat past the bevel", () => {
  expect(lensProfile(0)).toBeLessThan(0.33);
  expect(lensProfile(1)).toBe(1);
  expect(lensShift(lens.bevel, lens)).toBe(0);
  expect(lensShift(lens.bevel + 5, lens)).toBe(0);
  expect(lensShift(lens.bevel - 0.01, lens)).toBeLessThan(0.01);
});

test("what shows in the rim lies further in, most near the edge", () => {
  let last = Infinity;
  for (let inside = 0.5; inside < lens.bevel; inside += 1) {
    const shift = lensShift(inside, lens);
    expect(shift).toBeGreaterThanOrEqual(0);
    expect(shift).toBeLessThanOrEqual(last);
    last = shift;
  }
  // Enough to see behind a blur of 15: half a pixel in, it reads some forty further in.
  expect(lensShift(0.5, lens)).toBeGreaterThan(38);
});

// macOS 27's own glass (NSGlassEffectView, clear, Dark; the same in Light
// and whatever the corner radius), measured 2026-12-10 with a diagonal
// black and white edge behind panes 100, 60 and 40 points high: how far
// inward the picture is read, by how far in from the pane's edge
// (glass/MEASURE.md). Ours stays within 2.5 points of it.
const measured: [number, [number, number][]][] = [
  [50, [[0.5, 43.5], [1.5, 35.2], [2.5, 29.5], [3.5, 25.2], [4.5, 21.8], [5.5, 18.5], [6.5, 16.0], [7.5, 13.8], [8.5, 11.8], [9.5, 10.0],
        [10.5, 8.5], [11.5, 7.2], [12.5, 6.0], [14.5, 4.0], [16.5, 2.8], [18.5, 1.8], [20.5, 1.2], [24.5, 0.8], [28.5, 0.5], [31.5, 0]]],
  [30, [[0.5, 28.2], [1.5, 23.0], [2.5, 19.5], [3.5, 16.5], [4.5, 14.0], [5.5, 12.0], [6.5, 10.2], [7.5, 8.8], [8.5, 7.2], [9.5, 6.2],
        [10.5, 5.0], [11.5, 4.0], [12.5, 3.2], [16.5, 1.0], [20.5, 0.2], [24.5, 0.2]]],
  [20, [[0.5, 17.7], [1.5, 13.7], [2.5, 10.8], [3.5, 8.8], [4.5, 7.2], [5.5, 5.8], [6.5, 4.7], [7.5, 3.7], [8.5, 2.7], [9.5, 2.0],
        [10.5, 1.2], [11.5, 0.8], [12.5, 0.5], [16.5, 0]]],
];

test("the lens reads where a Mac's glass reads, for panes of three heights", () => {
  for (const [half, points] of measured) {
    const fitted = lensFor(lens, 20, half);
    for (const [inside, shift] of points) {
      expect(Math.abs(lensShift(inside, fitted) - shift)).toBeLessThan(2.5);
    }
  }
});

test("a ray never bends past what glass of this index can do", () => {
  // At grazing incidence the ray inside stands at the critical angle:
  // tan(90° - asin(1/n)) times the height is the most it can travel.
  const most = Math.tan(Math.PI / 2 - Math.asin(1 / lens.index));
  for (let inside = 0; inside < lens.bevel; inside += 0.25) {
    expect(lensShift(inside, lens)).toBeLessThanOrEqual(lens.depth * lensProfile(inside / lens.bevel) * most + 1e-9);
  }
});

test("no glass bends nothing, denser glass bends more", () => {
  expect(lensShift(3, { ...lens, index: 1 })).toBeCloseTo(0, 9);
  expect(lensShift(3, { ...lens, index: lens.index - 0.04 })).toBeLessThan(lensShift(3, lens));
  expect(lensShift(3, lens)).toBeLessThan(lensShift(3, { ...lens, index: lens.index + 0.04 }));
});

test("a pane's lens goes by its size, not its corners; a square pane has none", () => {
  expect(lensFor(lens, 0, 200).bevel).toBe(0);
  expect(lensFor(lens, 12, 200)).toEqual({ bevel: lens.bevel, depth: lens.depth, index: lens.index });
  expect(lensFor(lens, 9999, 200)).toEqual(lensFor(lens, 12, 200));
  expect(lensFor(lens, 20, lens.whole / 2).depth).toBeCloseTo(lens.depth / 2, 9);
  expect(lensFor(lens, 20, 14).bevel).toBe(42);
  // Never read past the pane's middle: the effect also clamps, but the
  // design's own numbers shouldn't need it on a menu or the Dock.
  for (const [radius, half] of [[t.radius.popover, 60], [t.radius.panel, 40], [t.radius.dock, 36], [12, 16]] as const) {
    const fitted = lensFor(lens, radius, half);
    for (let inside = 0; inside < Math.min(fitted.bevel, half) - 1; inside += 0.5) {
      expect(inside + lensShift(inside, fitted)).toBeLessThan(half);
    }
  }
});

test("the rim throws light back where it stands steep, the flat top none", () => {
  expect(lensShine(lens.bevel, lens)).toBe(0);
  expect(lensShine(lens.bevel * 0.6, lens)).toBeLessThan(0.001);
  expect(lensShine(0, lens)).toBeGreaterThan(0.6);
  expect(lensShine(0, lens)).toBeLessThanOrEqual(1);
  // A hairline, not a glow over the pane.
  expect(lensShine(4, lens)).toBeLessThan(0.05);
});

test("the shader computes the same lens", async () => {
  const frag = await Bun.file(join(import.meta.dir, "../../glass/effect/shaders/onscreen.frag")).text();
  const body = frag.slice(frag.indexOf("float lensShift("), frag.indexOf("// end lensShift"));
  expect(body.length).toBeGreaterThan(100);
  // The same steps, in the shader's words.
  for (const line of [
    "float under = max(1.0 - u4 * u4, 1.0e-4);",
    "float height = depth * pow(under, 0.125);",
    "float rise = depth / bevel * u4 * u2 * u * pow(under, -0.875);",
    "float sinR = sinI / index;",
    "return height * (sinI * cosR - cosI * sinR) / (cosI * cosR + sinI * sinR);",
  ]) {
    expect(body).toContain(line);
  }
  const shine = frag.slice(frag.indexOf("float lensShine("), frag.indexOf("// end lensShine"));
  for (const line of [
    "float rise = depth / bevel * u4 * u2 * u * pow(under, -0.875);",
    "float cosI = 1.0 / sqrt(1.0 + rise * rise);",
    "return (1.0 - straight * straight) * pow(1.0 - cosI, 5.0);",
  ]) {
    expect(shine).toContain(line);
  }
});
