# A Mac's glass, measured

macOS 27.2 (Dark and Light), 2026-12-10. What `design/tokens.ts` sets the
`regular` and `clear` materials and `glass.refraction` to, and what
`tools/gen/lens.test.ts` and `glass.test.ts` hold them to.

## How

A small program of ours (`~/.cache/amb-measure/glass/glassprobe.swift`, not
in the repo) opens one borderless window, never active and ordered behind
every other window, draws test patches in it and lays AppKit's own glass
over them: `NSGlassEffectView`, style `.regular` in the left column and
`.clear` in the right. The window is photographed by its number
(`screencapture -x -o -l`) and closed, about two seconds in all. Values are
the display's own, of 255, at 2x. Nothing of Apple's is copied: these are
readings of how its glass treats a picture of ours.

The patches: black | white with the edge down the middle (the blur),
a diagonal black and white edge (the lens: where the edge shows in each row
of the bevel says how far the picture is read from), six flat colors (tint,
saturation), two grays (the rim). Options: `--light`, `--radius N`,
`--dheight N` (the diagonal pane's height).

## What it does

**Blur.** Both styles soften an edge as a Gaussian of about 15 points does
(clear: the 10 to 90% rise is 38.8 pt; the profile is Gaussian with a
slightly sharper middle).

**Clear** is linear: the picture saturated by 1.33, then 71% of it plus a
neutral tint. In Dark the tint is #575757 at 29%; in Light #dcdcdc at 32%.

| behind | black | gray 116 | white | red 246/33/27 | green 58/252/62 | blue 26/13/245 |
|---|---|---|---|---|---|---|
| clear, Dark | 25 | 107 | 207 | 240/38/32 | 33/218/37 | 42/29/250 |
| clear, Light | 71 | 150 | 244 | 255/84/78 | 79/254/83 | 88/76/255 |
| regular, Dark | 20 | 119 | 179 | 255/39/31 | 26/216/30 | 44/28/255 |
| regular, Light | 133 | 184 | 240 | 255/125/119 | 88/255/92 | 141/129/255 |

**Regular in Light** is linear too: saturated by about 2.15, then 42% of the
picture plus #e5e5e5 at 58%.

**Regular in Dark** is not: black shows as 20, gray 34 as 54, gray 116 as
117 to 119, white as 153 where half of what is behind the pane is black and
as 179 where all of it is white (it goes by the whole pane). Colors fit
"saturated by about 1.3, then times (b - c x lightness), plus 20" with b near
1.05 to 1.10 and c near 0.42 to 0.58. Ours takes the middle: the compositor
multiplies by 1.53 - 0.71 x lightness, and the tint (#424242 at 30%) goes
over it.

**The lens.** In the bevel the picture is read from further inside the
pane. How far, by how far in from the edge (points), clear glass, the top
edge; the same in Light and for corner radii of 10, 20 and 40:

| in from the edge | 0.5 | 1.5 | 2.5 | 4.5 | 6.5 | 8.5 | 10.5 | 12.5 | 16.5 | 20.5 | 28.5 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| pane 100 or 120 high | 43.5 | 35.2 | 29.5 | 21.8 | 16.0 | 11.8 | 8.5 | 6.0 | 2.8 | 1.2 | 0.5 |
| pane 60 high | 28.2 | 23.0 | 19.5 | 14.0 | 10.2 | 7.2 | 5.0 | 3.2 | 1.0 | 0.2 | 0 |
| pane 40 high | 17.7 | 13.7 | 10.8 | 7.2 | 4.7 | 2.7 | 1.2 | 0.5 | 0 | 0 | 0 |

So it goes by the pane's size and not by its corners, and is whole from
about 100 points of height. Red, green and blue are read from the same
place: no color is split.

**The rim.** In this window (not the front one) there is no bright rim: the
glass's own value runs to its edge. Outside the edge lies a hairline about a
quarter darker than what is behind, and just inside the top edge near the
top left corner the glass is 3% lighter over white. The corners are of
continuous curvature: a radius of 20 begins to turn 15 points from the
corner's end, where a circle's would at 20.

## Not measured

The Dock, a menu, a banner and Control Center themselves (the Dock hides,
and the others need the pointer): they may differ from `NSGlassEffectView`.
The glass of a window in front (its rim may light up). How the regular
style goes from its dark to its light treatment as what is behind gets
brighter. Motion.
