# ambrosia design spec

This is the design authority for ambrosia. When the shell, a theme, or an app
disagrees with this document, the other thing is wrong. Every number here lives
in [`tokens.ts`](tokens.ts); this file explains why the numbers are what they
are. Change a value in `tokens.ts`, never in generated output.

## Principles

1. **Content first, chrome recedes.** Window chrome, bars, and panels are glass
   that takes its color from whatever sits behind it. Nothing in the chrome
   competes with the document.
2. **One of everything.** One UI typeface, one icon style, one corner shape,
   one motion language. A second way of doing something is a bug, not a variant.
3. **Concentric.** Shapes nest. An inner radius is the outer radius minus the
   inset between them, so curves stay parallel.
4. **Physical motion.** Everything that moves is a spring. Animations can be
   interrupted and retargeted mid-flight; nothing teleports and nothing moves
   linearly.
5. **Quiet surfaces.** No gradients on controls, no heavy borders. Elevation is
   shown by shadow and material, separation by hairlines and space.
6. **On the grid.** Every size and gap is a multiple of 4 (2 for hairline-scale
   detail). If a number is not in the tokens, it should not be in the UI.

## Typography

- **UI face: Inter** (variable, with optical sizing so large text uses Inter
  Display's tighter shapes). **Mono: JetBrains Mono.** Both are open-licensed
  and packaged on Arch (`inter-font`, `ttf-jetbrains-mono`).
- Tracking follows Inter's dynamic-metrics curve
  (`-0.0223 + 0.185·e^(-0.1745·size)` em): slightly open at 10–11px, slightly
  tight above 15px. Generated themes apply it wherever the toolkit allows.
- Numbers that change in place (clock, battery, progress) use tabular figures.

| Style | Size / line | Weight | Used for |
|---|---|---|---|
| largeTitle | 26 / 32 | 700 | Onboarding, empty states |
| title1 | 22 / 28 | 700 | Settings page titles |
| title2 | 17 / 22 | 600 | Section titles, dialogs |
| title3 | 15 / 20 | 600 | Group headings |
| headline | 13 / 16 | 600 | Window titles, emphasized rows |
| body | 13 / 16 | 400 | Everything by default |
| callout | 12 / 15 | 400 | Secondary text in rows |
| caption | 11 / 14 | 400 | Sidebar section labels, metadata |
| footnote | 10 / 13 | 500 | Badges, fine print |

Sizes are logical pixels. GTK and KDE take points, so the generator converts
(`pt = px × 0.75`).

**Rendering** (shipped as a fontconfig fragment): grayscale antialiasing, slight
hinting, no LCD filter, embedded bitmaps off, and FreeType stem darkening on.
Stem darkening is the main reason Mac text looks fuller than Linux text at the
same size. Qt's synthetic bold is off in the session: it would thicken Inter
Variable's real Bold again, as the variable file reports a Regular weight.

## Space

A 4px grid: `2 4 6 8 12 16 20 24 32 40 48 64`. Tokens are named by step
(`space["1"] = 4`, `space["4"] = 16`). Default rhythm is 8 between related
items, 16 between groups, 24 around page content.

## Shape

| Surface | Radius | Note |
|---|---|---|
| Window, sheet | 16 | |
| Control center modules | 30 | capsules: half the 60px unit |
| Control center blur region | 44 | module 30 + padding 14 |
| Shell panels (notifications, launcher) | 22 | |
| Panel tiles, cards | 12 | panel 22 − padding 10 |
| Menus, popovers | 12 | |
| Menu items, list selection, sidebar rows | 6 | popover 12 − padding 6 |
| Controls (buttons, fields) | 8 | small controls 6 |
| Tooltips | 8 | |
| Dock | 28 | icon corner 12 + padding 16 |
| App icons | 22.5% of size | continuous-curvature superellipse, never a plain rounded rect |

The concentric rule is `inner = max(outer − inset, 4)`. The floor keeps small
things from turning into sharp-cornered boxes.

## Color

Colors are authored in OKLCH, so lightness steps look even and hues keep their
character between light and dark. Neutrals carry a faint warm tint (hue 85,
chroma ≈ 0.004). That reads as paper rather than steel and is the quietest part
of the ambrosia identity.

**Backgrounds:** `window` (behind toolbars and sidebars), `content` (documents,
lists, text), `sidebar` and `elevated` (opaque fallbacks for when blur is
unavailable), and `control` (button faces).

**Labels and fills are translucent ink**, not fixed grays (`label.primary` is
88% ink, then 52%, 28%, 12%), so they sit correctly on any material or tint.
Toolkits that need opaque colors (KDE color schemes) get them flattened against
the right background by the generator.

**Accent.** Users pick one of eight: blue (default), purple, pink, red, orange,
honey, green, graphite. Honey is the house color. From each accent the
generator derives:

- `bg`: fills for primary buttons, switches, and the focused selection.
- `fg`: text on `bg`. White if it reaches 3:1 against `bg`, otherwise dark ink.
- `text`: the accent used as text or links, darkened or lightened until it
  reaches 4.5:1 on `content`.
- `hover`, `pressed`, and `highlight` (text selection, accent at 28%).

Unfocused selections drop to `fill.primary`. The accent only shows where
attention actually is.

**System palette:** red, orange, yellow, green, mint, teal, cyan, blue, indigo,
purple, pink, brown, gray, with tuned light and dark values. Status roles map
onto it: destructive and error → red, warning → orange, success → green.

## Materials

Glass is the signature of the system, and it is liquid glass: what is behind
a pane shows through it, softened, and bends at its rim. So it has rules:

| Material | Blur | Saturate | Tint (light / dark) | Used for |
|---|---|---|---|---|
| thin | 8 | 1.6 | 38% / 38% | Menu bar, control center modules |
| regular | 13 | 2.13 / 1.33 | by its law | Notifications, OSDs (volume, brightness), anything with a few words on it |
| thick | 20 | 1.8 | 68% / 64% | Menus, popovers, launcher, anything with dense text |
| clear | 15 | 1.32 | by its law | The Dock: glass that carries no text |
| backdrop | 10 | 1.0 | none | Control center: blur only, the modules carry the glass |

Regular and clear are macOS 27's own glass as measured (`glass/MEASURE.md`),
and each is a **law** the compositor draws whole: what is behind, softened and
saturated, times a gain less a knee times its own lightness, plus a lift of
white. Nothing is clipped on the way and no tint is laid over, so a strong
color behind glass keeps its strength (red still shows its red at 255).

| | gain | knee | lift |
|---|---|---|---|
| regular, Light | 0.417 | | 0.528 |
| regular, Dark | 1.013 | 0.393 under a small pane, 0.649 under a large one | 0.085 |
| clear, Light | 0.672 | | 0.281 |
| clear, Dark | 0.708 | | 0.1 |

Regular in Dark lets darks and mids through and holds whites down, the more
the larger the pane: small is up to 64px on the pane's smaller side, large
from 104, in proportion between. White shows as 0.7 under a banner and as
0.45 under a wide panel, dimmer there than light gray does. Clear on a Mac
softens by the pane's size (a Gaussian of 10 at 40 high, 20 from 120); ours
keeps the Dock's 15. Where our compositor isn't behind a pane (the web
preview, KWin's own blur, an older effect in a running KWin) each has a tint
that says its law as nearly as a tint can: 58% near-white / 30% dim gray for
regular, 32% light gray / 29% dim gray for clear. Thin and thick are ours:
Apple has no such styles.

Every glass surface also gets:

- A **rim**: a 1px inner highlight along the top edge (white at 65% light, 16%
  dark). It reads as the lit edge of a pane.
- An **edge**: a 0.5px outside hairline that separates glass from a similar
  background.
- **Noise**: about 2% grain, to stop banding in the blur.

**The lens** (compositor shader only), set to a Mac's as measured. A rounded
pane is a slab of glass 67px thick lying on what is behind it, its rim rounded
down to nothing over 88px along a convex squircle of the eighth power (nearly
all of the rounding is in the first third). Light bends at that surface by
Snell's law (index 1.5) and travels on through the glass's height, so what
shows in the rim lies further in: 43px at the very edge of a large pane, 16px
at 6px in, nothing by 30px. A pane whose half-height is 43px or more has all
of the depth, a smaller one a share in proportion (a 40px control reads 18px
in at its edge), however round its corners are. No color is split. The bevel
throws back a little of the room's light where it stands steep (Fresnel): a
hairline, strongest on the side facing the light at −45°. A square-cornered
pane (the menu bar, a full-screen backdrop) is a flat sheet.
Shell surfaces get the lens. App windows get blur and tint only.

**Fallbacks:** with blur unavailable (software rendering, Reduce Transparency
on), every material becomes its opaque `bg.sidebar` or `bg.elevated` color.
Legibility never depends on the blur.

## Elevation

Shadows are warm (shadow ink is hue 60) and layered: one wide, soft ambient
layer plus one tight contact layer. Dark mode shadows are much stronger,
because they have to be visible against dark wallpapers.

- **window**: active windows float; inactive windows settle (smaller, lighter shadow).
- **popover**: menus and popovers.
- **dock / panel**: shell surfaces.
- **control**: a hairline contact shadow under raised buttons.

## Motion

Everything that moves is a spring, defined by `response` (seconds, roughly the
time to settle) and `damping` (1 = no overshoot):

| Spring | Response | Damping | Used for |
|---|---|---|---|
| snappy | 0.24 | 0.92 | Controls, toggles, menus opening, hover states |
| smooth | 0.38 | 1.00 | Windows opening/closing, panels, layout changes |
| bouncy | 0.45 | 0.72 | Dock feedback, playful moments, sparingly |
| gesture | 0.32 | 0.86 | Settling after a 1:1 gesture is released (velocity carries in) |

Physics: mass 1, stiffness `(2π / response)²`, damping coefficient
`4π·damping / response`. The generator also emits a sampled CSS `linear()`
curve and a settle duration for toolkits without spring support.

Rules:

- **Exits are quicker than entrances**: use 0.7 × the entrance response.
- **Opacity-only changes** use fades (120 / 200 / 320 ms, decelerating), not springs.
- **Menus snap.** Menus, context menus and submenus appear instantly, with no
  entrance animation, and fade out over 120 ms when dismissed. Anything opened
  with a click or a key to be read and acted on at once should be there
  immediately. Panels fade in place instead.
- **Gestures are 1:1.** While a finger is down, the UI follows it exactly.
  On release, the `gesture` spring takes over from the current velocity.
- **Interruptible.** A new target retargets the running spring. Never queue an
  animation behind another one.
- **Reduce Motion** replaces movement and scaling with a 200 ms crossfade.

## Input

- Scrolling uses momentum with a deceleration rate of 0.998 per ms.
- Edges rubber-band with `offset = (1 − 1 / (x·0.55 / d + 1)) · d`, where `x`
  is how far past the edge and `d` is the viewport size.
- Tooltips appear after 600 ms. Once one is showing, the next appears immediately.
- Minimum hit target: 24 × 24.
- **Sounds** are few, short and soft, and ours (`design/sounds.ts`): each a
  recipe of struck tones and filtered noise, synthesized at build. One alert
  (a wooden note at E5, under half a second) for every warning; a shutter for
  a screenshot; a thump into the Trash and paper crumpled when it is emptied;
  a pop for the volume keys, off until asked for. Nothing peaks above -6 dBFS
  or lasts much over a second. Nobody has listened to them yet.
- **The pointer** is ours, drawn once (`design/cursors.ts`) for every toolkit.
  It is a black arrow with a white rim and a soft shadow, so it reads on any
  ground. The shapes that stand in for it (resize arrows, the I-beam, the
  crosshair) keep its ink and rim; the hands are white with a black rim.
- The arrow stays an arrow over buttons, menus and the Dock. The hand is for
  links, and the I-beam for text that can be selected.
- Busy is a wheel in the accent colors that turns once a second, alone when
  the app can't be used and beside the arrow when it still can.

## Keyboard

Onboarding offers two layouts, Mac-first (the default) and Linux-first.

**Mac-first** makes the hands work the way they do on a Mac in every app. A
system-wide remapping layer (keyd) translates shortcuts into what each app
expects:

| Key | Acts as | Glyph |
|---|---|---|
| Super | Command | ⌘ |
| Alt | Option | ⌥ |
| Ctrl | Control | ⌃ |
| Shift | Shift | ⇧ |

- **Editing:** ⌘C ⌘V ⌘X ⌘Z ⇧⌘Z ⌘A ⌘S ⌘F behave as on a Mac. ⌥←/→ moves by
  word, ⌘←/→ to the start or end of the line, ⌘↑/↓ to the start or end of the
  document. ⌥⌫ deletes a word and ⌘⌫ deletes to the line start.
- **Windows and apps:** ⌘W closes, ⌘Q quits, ⌘N opens a new window, ⌘T a new
  tab, ⌘M minimizes, ⌘H hides, ⌃⌘F toggles full screen, and ⌘, opens settings.
- **System:** ⌘Space opens the launcher, ⌘Tab switches apps, and ⌘` cycles an
  app's windows.
- **Terminals:** ⌘C and ⌘V become Ctrl+Shift+C and Ctrl+Shift+V, so Ctrl
  passes straight through to the shell.

Menus show shortcuts as glyphs in the fixed order ⌃ ⌥ ⇧ ⌘, then the key
(`⌃⌘F`), in `label.tertiary`.

**Linux-first** applies no remapping. Menus show shortcuts as `Ctrl+Shift+K`.

## Shell anatomy

The exact metrics live in `size`, `radius` and `choreography` in tokens.ts,
and the preview is the visual reference. In brief:

- **Menu bar:** 28 tall, `thin` glass across the full width. Highlights are
  capsules, and the clock uses tabular figures.
- **Dock:** roomy (16px around and between 52px icons), `regular` glass ringed
  in light. Icons are superellipses with a glassy rim. Hovering lifts an icon,
  and one tooltip follows the pointer. Magnification is opt-in.
- **Control center:** no panel. Capsule modules of `thin` glass on a 4-column
  grid float on a light, untinted blur with soft rounded edges. Toggles that
  are on are solid circles. It fades in place (blur first, then the modules)
  rather than springing.
- **The keys' display:** the volume and brightness keys show a capsule of
  `regular` glass ringed in light, as wide as the control center's modules
  and 44 tall, under the menu bar's right end where the control center
  opens: a glyph and the control center's track with no knob, or a line of
  text when sound moves to another output. It comes at once, stays a second
  and a half after the last press and fades; it takes no clicks.
- **A Dock stack:** Downloads, clicked, opens its newest things as a grid
  on `thick` glass just clear of the Dock: four across, four rows before
  it scrolls, 56px icons with two lines of name, and a button that opens
  the folder in Files.
- **The desktop:** the right button opens a menu at the pointer, like any
  other menu: New Folder, Change Wallpaper….
- **⌘Tab:** the running apps as a row of 104px icons on `thick` glass
  ringed in light, in the middle of the screen; the chosen one sits on a
  soft square with its name under it. With more apps than fit across nine
  tenths of the screen the icons shrink, to no less than 40.
- **Windows:** three 14px controls 23 apart on the left, centered in the bar
  and as far from the left edge as from the top. All three show their glyphs
  while the pointer is over any of them, and they're gray when the window is
  inactive. The glyphs are macOS 26's, fitted to its pixels at 2x: a bold ×,
  a capsule −, and for zoom a square split on its diagonal into two
  triangles, all filled in black at 50%. The title bar is 32 tall, or 52 with
  a toolbar (macOS 26).
- **Sidebar:** 220 wide, flush to the window edge, behind-window glass that
  rounds its own outer corners (a parent's rounded corners don't reliably clip
  a blurred backdrop). It goes opaque when its window is inactive.
- **Controls:** 22 / 28 / 36 tall. The focus ring is 3px of accent at 50%.
  Scrollbars overlay the content and hide when idle.

## Iconography

- **Symbolic icons:** 16/20/24 grids, 1.5px rounded strokes, rounded caps and
  joins, filled only to show state (a selected or active variant). Stroke
  weight follows the text weight next to it.
- **App icons:** the 22.5% superellipse on a 1024 grid with a 100px margin, one
  light source from above. A soft gradient is allowed on app icons only. No
  photorealism.
- Every app a new install starts with wears an icon of ours (`design/icons.ts`),
  whoever wrote the app: one object or mark, in white or its own few colors,
  on the tile. The shapes are drawn here, never taken from another system's.
- **Folders and files** are one folder, one page and one tile, whatever app
  shows them: a special folder has its line glyph pressed into the front, a
  kind of file is the page with one mark on it. Under 32 px a special folder
  is the glyph alone, in the text's color.

## Voice

Sentence case everywhere ("Show hidden files", not "Show Hidden Files").
Buttons name the action ("Delete", not "OK"). Errors say what happened and
what to do next. Settings are worded as statements, not questions.
