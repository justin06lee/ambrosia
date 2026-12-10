import { expect, test } from "bun:test";
import { join } from "node:path";
import * as t from "../../design/tokens";
import { lensFor, lensProfile, lensShift, lensShine } from "./lens";

// The effect can't be run here; its lens is a few lines of arithmetic, kept
// twice (here and in the shader). These hold the arithmetic to the physics
// and the shader to the same formula.

const lens = t.glass.refraction;

test("the glass stands on the background at its edge and is flat past the bevel", () => {
  expect(lensProfile(0)).toBeLessThan(0.11);
  expect(lensProfile(1)).toBe(1);
  expect(lensShift(lens.bevel, lens)).toBe(0);
  expect(lensShift(lens.bevel + 5, lens)).toBe(0);
  expect(lensShift(lens.bevel - 0.01, lens)).toBeLessThan(0.01);
});

test("what shows in the rim lies further in, most near the edge", () => {
  let last = Infinity;
  for (let inside = 1; inside < lens.bevel; inside += 1) {
    const shift = lensShift(inside, lens);
    expect(shift).toBeGreaterThan(0);
    expect(shift).toBeLessThanOrEqual(last);
    last = shift;
  }
  // Enough to see behind a blur: a quarter of the way in it reads further
  // in than the rim is wide there.
  expect(lensShift(1, lens)).toBeGreaterThan(lens.bevel * 0.6);
});

test("a ray never bends past what glass of this index can do", () => {
  // At grazing incidence the ray inside stands at the critical angle:
  // tan(90° - asin(1/n)) times the height is the most it can travel.
  const most = Math.tan(Math.PI / 2 - Math.asin(1 / lens.index));
  for (let inside = 0; inside < lens.bevel; inside += 0.25) {
    expect(lensShift(inside, lens)).toBeLessThanOrEqual(lens.depth * lensProfile(inside / lens.bevel) * most + 1e-9);
  }
});

test("no glass bends nothing, denser glass bends more, blue more than red", () => {
  expect(lensShift(3, { ...lens, index: 1 })).toBeCloseTo(0, 9);
  const red = lensShift(3, { ...lens, index: lens.index - lens.dispersion });
  const green = lensShift(3, lens);
  const blue = lensShift(3, { ...lens, index: lens.index + lens.dispersion });
  expect(red).toBeLessThan(green);
  expect(green).toBeLessThan(blue);
  // Fringes, not rainbows: within a couple of pixels of each other.
  expect(blue - red).toBeLessThan(4);
});

test("a pane's lens fits its corner and its middle; a square pane has none", () => {
  expect(lensFor(lens, 0, 200).bevel).toBe(0);
  expect(lensFor(lens, 12, 200)).toEqual({ bevel: 12, depth: (lens.depth * 12) / lens.bevel, index: lens.index });
  expect(lensFor(lens, 9999, 14).bevel).toBe(14);
  expect(lensFor(lens, 28, 200).bevel).toBe(lens.bevel);
  // Never read past the pane's middle: the effect also clamps, but the
  // design's own numbers shouldn't need it on a menu or the Dock.
  for (const [radius, half] of [[t.radius.popover, 60], [t.radius.panel, 40], [t.radius.dock, 36]] as const) {
    const fitted = lensFor(lens, radius, half);
    for (let inside = 0; inside < fitted.bevel; inside += 0.5) {
      expect(inside + lensShift(inside, fitted)).toBeLessThan(half);
    }
  }
});

test("the rim throws light back where it stands steep, the flat top none", () => {
  expect(lensShine(lens.bevel, lens)).toBe(0);
  expect(lensShine(lens.bevel * 0.6, lens)).toBeLessThan(0.001);
  expect(lensShine(0, lens)).toBeGreaterThan(0.6);
  expect(lensShine(0, lens)).toBeLessThanOrEqual(1);
  // A band a few pixels wide, not a glow over the pane.
  expect(lensShine(4, lens)).toBeLessThan(0.05);
});

test("the shader computes the same lens", async () => {
  const frag = await Bun.file(join(import.meta.dir, "../../glass/effect/shaders/onscreen.frag")).text();
  const body = frag.slice(frag.indexOf("float lensShift("), frag.indexOf("// end lensShift"));
  expect(body.length).toBeGreaterThan(100);
  // The same steps, in the shader's words.
  for (const line of [
    "float under = max(1.0 - u * u * u * u, 1.0e-4);",
    "float height = depth * pow(under, 0.25);",
    "float rise = depth / bevel * u * u * u * pow(under, -0.75);",
    "float sinR = sinI / index;",
    "return height * (sinI * cosR - cosI * sinR) / (cosI * cosR + sinI * sinR);",
  ]) {
    expect(body).toContain(line);
  }
  const shine = frag.slice(frag.indexOf("float lensShine("), frag.indexOf("// end lensShine"));
  for (const line of [
    "float rise = depth / bevel * u * u * u * pow(under, -0.75);",
    "float cosI = 1.0 / sqrt(1.0 + rise * rise);",
    "return (1.0 - straight * straight) * pow(1.0 - cosI, 5.0);",
  ]) {
    expect(shine).toContain(line);
  }
});
