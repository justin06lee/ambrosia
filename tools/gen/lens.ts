// The lens a pane of glass is, as the effect's last pass computes it
// (glass/effect/shaders/onscreen.frag, lensShift): the same arithmetic here,
// where it can be tested and the design's numbers tried.
//
// A pane is a slab of glass `depth` thick on the background, with no gap.
// Within `bevel` of its edge the top rounds down to the background along a
// convex squircle: at a share t of the way in (0 at the edge, 1 where the
// flat top begins) the glass is depth * (1 - (1 - t)^4)^(1/4) high. Looked
// at from straight above, a ray meets that surface at the angle its slope
// makes, bends toward the normal by Snell's law (sin i = index * sin r),
// and travels on down through the glass's height: it lands further in, by
// height * tan(i - r). That is how far in from a pixel the background is
// read. Past the bevel the top is flat and nothing bends.

export interface Lens {
  bevel: number;
  depth: number;
  index: number;
}

/** How high the glass stands at a share `t` of the way into the bevel, as a share of its depth. */
export function lensProfile(t: number): number {
  const u = 1 - Math.max(0, Math.min(1, t));
  return Math.pow(Math.max(1 - u * u * u * u, 1e-4), 0.25);
}

/** How far inward (pixels) the background is read at `inside` pixels in from the pane's edge. */
export function lensShift(inside: number, lens: Lens): number {
  if (lens.bevel <= 0 || inside >= lens.bevel) return 0;
  const u = 1 - Math.max(0, inside / lens.bevel);
  const under = Math.max(1 - u * u * u * u, 1e-4);
  const height = lens.depth * Math.pow(under, 0.25);
  // The surface's slope: the tangent of the angle the ray meets it at.
  const rise = (lens.depth / lens.bevel) * u * u * u * Math.pow(under, -0.75);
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
  const under = Math.max(1 - u * u * u * u, 1e-4);
  const rise = (lens.depth / lens.bevel) * u * u * u * Math.pow(under, -0.75);
  const cosI = 1 / Math.sqrt(1 + rise * rise);
  const flat = (lens.index - 1) / (lens.index + 1);
  return (1 - flat * flat) * Math.pow(1 - cosI, 5);
}

/** The lens a pane with this corner radius and half its shorter side gets:
 *  a bevel no wider than its corner or its middle, the depth in proportion;
 *  none for a square-cornered pane. */
export function lensFor(lens: Lens, radius: number, half: number): Lens {
  const bevel = radius > 0 ? Math.min(lens.bevel, radius, half) : 0;
  return { bevel, depth: lens.bevel > 0 ? (lens.depth * bevel) / lens.bevel : 0, index: lens.index };
}
