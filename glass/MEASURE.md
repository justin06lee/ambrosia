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

A second round the same day (`glassprobe2`, `3` and `4` beside the first,
with `samp.py`, `tab.py` and `fit.py`): sixteen grays and sixteen colors
behind panes 60, 90 and 120 high; six grays behind panes 40 to 240 high and
boxes from 40 by 200 to 240 by 240; black and white behind one pane in five
proportions; AppKit's older materials (`NSVisualEffectView`) for
comparison. Each in Dark and Light, regular and clear.

**Whose values.** A capture is in the display's own color space (this
Mac's screen has a profile of its own: sRGB gray 128 reads 117 there, pure
red 246/33/27). Converted to sRGB (`sips -m`) it gives our patches back
exactly. But the glass does its arithmetic on the display's values: clear
glass is a straight line there (no gray further than 0.4 from it) and bent
when read as sRGB. So the laws below are read from the captures as they
are, and hold as arithmetic on whatever values the screen is sent.

## What it does

**Blur.** Regular softens an edge as a Gaussian of about 13 points does,
whatever the pane's size (a step from 204 to 255 rises from a tenth to nine
tenths over 32 pt). Clear goes by the pane's smaller side:

| the pane's smaller side | 40 | 60 | 70 | 80 | 90 | 100 | 120 and more |
|---|---|---|---|---|---|---|---|
| clear, the rise in Dark (pt) | 24.3 | 28.4 | 32.4 | 36.9 | 40.4 | 44.4 | 49.9 |
| clear, the rise in Light | 25.0 | 31.5 | 35.6 | 40.6 | 44.6 | 48.6 | 53.6 |
| as a Gaussian of | 10 | 12 | 13 | 15 | 17 | 18 | 20 |

Ours has one blur a material: 13 for regular; 15 for clear, which is the
Dock's (about 80 high).

**The law.** Each style in each appearance comes to one law: what is
behind, softened, saturated by `s` about its lightness (Rec. 709's
weights), times `gain` less `knee` times that lightness, plus `lift` of
white. Nothing is clipped on the way: red behind any of them still shows
with its red at 255, which a tint laid over the picture can't do (it would
stop at 198 under regular in Dark). Fitted to the sixteen grays and
sixteen colors (the worst of them in brackets, of 255):

| | saturate | gain | knee | lift | fits within |
|---|---|---|---|---|---|
| clear, Dark | 1.32 | 0.708 | 0 | 0.100 | 0.7 rms (2.4) |
| clear, Light | 1.32 | 0.672 | 0 | 0.281 | 0.7 rms (2.2) |
| regular, Light | 2.13 | 0.417 | 0 | 0.528 | 1.2 rms (4.2) |
| regular, Dark | 1.33 | 1.013 | 0.393 small, 0.649 large | 0.085 | 2.1 rms (9.4) |

**Regular in Dark goes by the pane's size.** Its knee is the small one
under a pane up to 64 points on its smaller side, the large one from 104,
in proportion between (white behind shows as 179 at 40 and 60, 169 at 70,
153 at 80, 136 at 90, 120 at 100, 113 at 120, 160 and 240; a box 60 by 240
as one 60 high, 120 by 240 as one 120 high). It does not go by what else
is behind the pane: black and white behind one pane in any proportion show
as under a pane all of one (the first round's "153 where half is black" was
the pane's height, 80). Under a large pane white shows dimmer than light
gray does. Regular in Light and clear in both show the same at every size.

Gray behind (as the display has it) and what shows, regular in Dark:

| behind | 0 | 18 | 31 | 45 | 60 | 75 | 91 | 108 | 125 | 142 | 160 | 179 | 197 | 216 | 235 | 255 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| pane 60 high | 20 | 39 | 51 | 64 | 77 | 89 | 101 | 114 | 125 | 135 | 145 | 154 | 162 | 169 | 175 | 179 |
| pane 90 high | 20 | 38 | 50 | 63 | 75 | 86 | 96 | 106 | 114 | 121 | 127 | 132 | 135 | 137 | 137 | 136 |
| pane 120 high | 20 | 38 | 50 | 62 | 73 | 83 | 93 | 102 | 109 | 114 | 119 | 122 | 122 | 121 | 118 | 113 |

The others are straight lines: regular in Light 134 + 0.42 of what is
behind, clear in Dark 25 + 0.71, clear in Light 71 + 0.68. Colors under
each are in `tools/gen/glass.test.ts`, which holds the tokens to all of
this.

**Ours against it.** Our effect drawn on tenet's card over flat bands
(`tools/glass-try.sh` with a picture of sixteen bands, a banner raised),
read in pixels, 2026-12-10: the Dock (clear) in Dark shows white as 207,
black as 26, gray 125 as 114, red as 238/39/33, green as 35/216/38, blue as
43/31/248 (a Mac: 207, 25, 114, 238/39/32, 35/214/39, 42/32/248); in Light
243, 72, 156, 255/84/79 (a Mac: 244, 71, 156, 255/85/78). A banner 68 high
(regular) in Dark shows white as 172, gray as 122, green as 30/206/33 (the
law for that height: 173, 123, 30/208/34); in Light 241, 187, 92/255/96 (a
Mac: 241, 187, 94/255/98).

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

## Live Dock, ⌘Tab and key-window rim (2026-12-12)

Captured live on macOS 27.2.1 over dark, gradient, horizontal-bar and rainbow-stripe test scenes:

- **Blur & bevel depth:** The live Dock blurs at σ ≈ 2 pt and ⌘Tab at σ ≈ 4.5–5 pt (both far crisper than `NSGlassEffectView` `.clear`'s 10–20 pt). Refraction bends the blurred image smoothly with no unblurred ring and no chromatic dispersion, and live `clear` glass uses a shallower ~12 pt lip bevel (~0.30× of `NSGlassEffectView`'s 43 pt bevel); `clear` is set to `blur: 4.5`. Neither the live Dock nor ⌘Tab casts a dark drop shadow (`shadow: null`).
- **Dark optical law (Dock & ⌘Tab):** Both follow the exact same law — `saturate: 1.50, gain: 0.84, knee: 0.20, lift: 0.05` (fits black `20→29`, white `244→171`, orange `250/167/60→215/127/13`, green `73/202/108→30/169/68`, purple `163/88/241→153/69/241`, and gold `217/176/105→178/134/60` to **0.53 / 255 RMS**).
- **Active specular rim:** Symmetric top and bottom, following `out2.y²` (1.0 at top & bottom, 0.5 at all four 45° corners, 0 on vertical sides, with a subtle 0.5 pt dark outer cut-glass edge on vertical sides). Radial profile is a crisp 1 pt edge (`0.78 * exp(-d * 2.4)`) plus a 6 pt inner bevel tail (`0.22 * exp(-d * 0.42)`). In Dark mode it preserves color via saturation boost (`1 + 0.28 r`) plus low-luminance lift (`0.36 (1 - L)^1.5 r`), fitting black, white, orange, green, purple and gold edge pixels to **1.48 / 255 RMS**.
- **Light-mode Liquid Glass showcase & `thick_dark` tuning (2026-12-14):** Verified all four Light-mode Liquid Glass materials (`clear` Dock & 16-segment HUD, `thin` Control Center capsules, `regular` pull-down menus, `thick` Spotlight pill & Notification cards) simultaneously on `tenet`'s NVIDIA GPU over dark/sky/white/warm/coral bands; updated Control Center slider fill to remain legible in Light mode (`Theme.color.label.primary`), and tuned `thick_dark` `lift` to `0.088` so both small Dark Notification cards (`128`) and Spotlight pills (`122`) sit at `124.5 / 255` over white (within ≤ 3.5 / 255 of live macOS 27.2.1).
- **System Settings, Files (Finder) & GTK switches (`settings/qml/`, `files/qml/`, `files/src/main.cpp`, `design/tokens.ts`, `tools/gen/targets/gtkcontrols.ts`):** Measured live at 2× Retina on macOS 27.2.1 (`System Settings` and `Finder`): both windows use `16 pt` continuous corners, neutral dark content `#212020` (`rgb(33,32,32)`), flush translucent Liquid Glass sidebars (`232 pt` in Settings, `176 pt` in Finder) separated by a `1 px` vertical hairline `#433F3E` (`GlassPane` extends `+windowRadius` behind opaque `Backing` for razor-sharp square right edges), luminous `36 pt` Liquid Glass toolbar capsules (`#20ffffff` fill, `#38ffffff` rim, top/bottom specular meniscus sheen), `12 pt` cards (`#282727`) and `212 × 28 pt` glass search pill in Settings, `36 × 16 pt` switches with `21 × 13 pt` elongated white pill thumbs (`1.5 pt` inset; GTK 3/4 updated to `36 × 16 pt` pill switches with `16 × 12 pt` thumb and `#3C3B3B` off-track).
- **Window traffic lights & shell dialogs (`design/tokens.ts`, `decoration/src/button.cpp`, `*/qml/TrafficLights.qml`, `calculator/qml/CalculatorWindow.qml`, `tools/gen/targets/gtk.ts`, `shell/{ConfirmDialog,ForceQuit,EmojiPicker,StackGrid,NotificationCenter}.qml`):** Measured live at 2× Retina on macOS 27.2.1 (`14 pt` diameter, `23 pt` pitch). Base jewel orb tones are `close #E95750`, `minimize #F8B634`, `zoom #35B52D`, with subtle deeper side rims (`#E14E47`, `#EEAE2D`, `#2BAA23`), a crisp `1.0 pt` bright top & bottom Liquid Glass specular meniscus arc fading to zero on vertical sides, a subtle lower-half internal caustic dome glow, and jewel-tinted dark hover glyphs (`#8A0000`, `#AC2900`, `#004700`). 2× Retina pixel-diff against live macOS 27.2.1 measures **7.26 / 255 MAE** normal and **7.50 / 255 MAE** hovered across all three orbs. Shell dialogs and overlays (`ConfirmDialog`, `ForceQuit`, `EmojiPicker`, `StackGrid`, `NotificationCenter`) use `regular` Liquid Glass with `18 pt` continuous corners, `ring: true`, and `Theme.color.shadow.popover`.
- **Volume/Brightness HUD & Notification cards (`shell/HudPanel.qml`, `shell/NotificationCard.qml`, `design/tokens.ts`):** Volume/brightness HUD is a `306 × 66 pt` `clear` Liquid Glass capsule (`radius = 33`, `ring: true`, `shadow: null`) with a `22 pt` glyph and `16` segmented rounded pill ticks (`4 pt` tall, `2 pt` spacing), matching live macOS 27.2.1's redesigned HUD. Notification cards are `344 × 58 pt` min (`thick` Liquid Glass → `121` vs macOS's `128 / 255` over white, `18 pt` continuous corners, `ring: true`, soft popover shadow) with a vertically centered `32 pt` squircle icon (`256/208` scaling), bold white title + right-aligned timestamp on line 1, and crisp white body on line 2 (no uppercase app-name header).
- **Spotlight Search (`shell/Search.qml`, `design/tokens.ts`):** Compact search bar is a `640 × 57 pt` full Liquid Glass pill (`radius = 28.5`, `thick_dark` tuned with `knee[0] = 0.44` → `121` vs live macOS 27.2.1's `122 / 255` over white) with a `0.5 pt` outer cut-glass rim, `24 pt` magnifier, `"Spotlight Search"` placeholder, and `30 pt` top-hit app tile on the right end. Expanded results card uses `regular` Liquid Glass (`21 pt` continuous corners), `16 pt` inset separator, and `10 pt` rounded highlight rows.
- **Control Center (`shell/ControlCenter.qml`, `design/tokens.ts`, `onscreen.frag`):** Floating Liquid Glass capsules with no container backdrop blur, soft hole-cutout module shadow (`y: 4, blur: 18, alpha: 0.14`), `thin_dark` optical law (`saturate: 1.4, gain: 0.81, knee: [0.22, 0.22], lift: 0.15`) matching live macOS 27.2.1 over pure white to **1 / 255** (`189` vs `188` across pills, Now Playing, and sliders) and over dark (`72` vs `60`), `4 pt` translucent slider tracks, Liquid Glass off-circles and solid white+black Dark Mode circle, and true circular arcs (`expn = 2.0`) in `onscreen.frag` whenever `r >= minSide - 0.5` so circles and full capsules stay round while rounded rectangles keep `1.52 r / expn = 2.64`.
- **Menu Bar & pull-down menus (`shell/MenuBar.qml`, `shell/MenuBarItem.qml`, `shell/MenuView.qml`):** Menu bar defaults to transparent (`menuBarBackground: false`), matching macOS 27.2.1's default; active title pill is `24 pt` tall (`radius = 12`). Pull-down menus use `regular` Liquid Glass (`10 pt` continuous corner → **0.50 pt MAE**; **6.66 / 255** glass MAE over white), `5 pt` inner padding, `24 pt` rows, `11 pt` separators (`15%` white), `8 pt` highlight pill, per-row icon indent (`12 pt` flush left without icons/checkmarks, `28 pt` with), and macOS 27.2.1's softer popover shadow (`0.24 / 0.14` dark). Pixel-diff against live macOS 27.2.1 Apple Menu measures **0 px height error** (`335 vs 335 pt`).
- **Continuous corners, badge, halo, Dock & app icon squircle:** Continuous superellipse (`expn = 2.64`, turn-in `1.52 r`, `47 pt` radius → `71.4 pt` turn-in) matches live macOS 27.2.1 ⌘Tab corners to **0.67 pt MAE** (`0 pt` error for `dy = 24..70 pt`, zero double edge lines). ⌘Tab is `1516 × 176 pt` for 11 apps (`28 pt` side margins, `104 pt` visible app tiles via `256/208` canvas scaling dead-centered vertically on `134 pt` pitch, `120 pt` frosted continuous-squircle selection halo `R = 0.33 * s, expn = 2.40` at **0.40 pt MAE**, bold label aligned to `dy = 154..164 pt`). The Dock (`shell/Dock.qml`) uses `24 pt` continuous corners (**0.85 pt MAE**), `256/208` icon tile scaling, `thickness - 22` translucent dividers (`25%` white), `4 pt` translucent white running dots inset `4 pt` from the outer edge, and a `26 pt` Liquid Glass pill hover tooltip with curved caret (`10 pt` above Dock), matching live macOS 27.2.1 across all seven rainbow stripes to **7.41 / 255 MAE**. Notification badge (`shell/Badge.qml`) matches macOS 27.2.1 at **0 px position/size error** (`0.48×` on both Dock `25 × 25 pt` and ⌘Tab `50 × 50 pt`; overhang `+22%` right, `+27%` top; `#EF3E30→#F1463C` gradient to **≤ 1/255** + soft drop shadow; `0.49×` Medium white digits). App icon squircles (`tools/gen/targets/shared.ts`, `shell/icons.js`, `preview/preview.js`, `assets/icons/org.ambrosia.{files,settings}.svg`) use continuous superellipse corners (`R = 0.300 * s, expn = 2.45`), matching macOS 27.2.1 to **0.10 pt MAE** (9 of 10 measured rows at **0 pt**).

## Not measured

Light mode live glass laws across all surfaces (Dark mode laws are live-measured above) and interactive spring motion. AppKit's older materials within a window (`NSVisualEffectView`) are plain tints and say nothing of macOS 27's own glass.
