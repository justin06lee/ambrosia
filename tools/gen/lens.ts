// The lens a pane of glass is, as the effect's last pass computes it
// (glass/effect/shaders/onscreen.frag, lensShift): the same arithmetic here,
// where it can be tested and the design's numbers tried.
//
// A pane is a slab of glass `depth` thick on the background, with no gap.
// Within `bevel` of its edge the top rounds down to the background along a
// convex squircle of the eighth power: at a share t of the way in (0 at the
// edge, 1 where the flat top begins) the glass is depth * (1 - (1 - t)^8)^(1/8)
// high. Looked at from straight above, a ray meets that surface at the angle
// its slope makes, bends toward the normal by Snell's law (sin i = index *
// sin r), and travels on down through the glass's height: it lands further
// in, by height * tan(i - r). That is how far in from a pixel the background
// is read. Past the bevel the top is flat and nothing bends.
//
// The power, and the design's bevel, depth and `whole`, are what make this
// read as macOS 27's own glass does (lens.test.ts holds the measurements).

export interface Lens {
  bevel: number;
  depth: number;
  index: number;
}

/** How high the glass stands at a share `t` of the way into the bevel, as a share of its depth. */
export function lensProfile(t: number): number {
  const u = 1 - Math.max(0, Math.min(1, t));
  const u4 = u * u * u * u;
  return Math.pow(Math.max(1 - u4 * u4, 1e-4), 0.125);
}

/** How far inward (pixels) the background is read at `inside` pixels in from the pane's edge. */
export function lensShift(inside: number, lens: Lens): number {
  if (lens.bevel <= 0 || inside >= lens.bevel) return 0;
  const u = 1 - Math.max(0, inside / lens.bevel);
  const u2 = u * u;
  const u4 = u2 * u2;
  const under = Math.max(1 - u4 * u4, 1e-4);
  const height = lens.depth * Math.pow(under, 0.125);
  // The surface's slope: the tangent of the angle the ray meets it at.
  const rise = (lens.depth / lens.bevel) * u4 * u2 * u * Math.pow(under, -0.875);
  const length = Math.sqrt(1 + rise * rise);
  const sinI = rise / length;
  const cosI = 1 / length;
  const sinR = sinI / lens.index;
  const cosR = Math.sqrt(1 - sinR * sinR);
  return (height * (sinI * cosR - cosI * sinR)) / (cosI * cosR + sinI * sinR);
}

/** How much of the light the surface throws back there, over what the flat
 *  top does (Schlick's Fresnel): the shader's lensShine. */
export function lensShine(inside: number, lens: Lens): number {
  if (lens.bevel <= 0 || inside >= lens.bevel) return 0;
  const u = 1 - Math.max(0, inside / lens.bevel);
  const u2 = u * u;
  const u4 = u2 * u2;
  const under = Math.max(1 - u4 * u4, 1e-4);
  const rise = (lens.depth / lens.bevel) * u4 * u2 * u * Math.pow(under, -0.875);
  const cosI = 1 / Math.sqrt(1 + rise * rise);
  const flat = (lens.index - 1) / (lens.index + 1);
  return (1 - flat * flat) * Math.pow(1 - cosI, 5);
}

/** The lens a pane gets, by its corner radius and half its shorter side: all
 *  of the design's depth from a half-side of `whole` up, a share of it below
 *  (a small button's rim bends less far); the bevel no wider than three
 *  half-sides (its flat inner part does nothing anyway). How round the
 *  corners are doesn't matter, as on a Mac; a square-cornered pane has none. */
export function lensFor(lens: Lens & { whole: number }, radius: number, half: number): Lens {
  if (radius <= 0 || lens.bevel <= 0) return { bevel: 0, depth: 0, index: lens.index };
  return { bevel: Math.min(lens.bevel, 3 * half), depth: lens.depth * Math.min(1, half / lens.whole), index: lens.index };
}
