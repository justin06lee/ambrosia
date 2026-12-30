// The single source of truth for how ambrosia looks and moves.
//
// Every theme in dist/ (GTK, KDE, the QML shell, fontconfig, the web preview)
// is generated from this file by tools/gen. Never hand-edit generated output.
// DESIGN.md explains the reasoning behind the numbers.
//
// Colors are OKLCH strings, "oklch(L C H)" or "oklch(L C H / A)", so lightness
// steps are perceptually even. The generator converts and gamut-maps to sRGB.

export type Mode = "light" | "dark";
export type Pair<T> = Record<Mode, T>;
export const modes: Mode[] = ["light", "dark"];

/** Hue of the faint warmth in every neutral: paper, not steel. */
const warm = 85;
const neutral = (l: number, a = 1, c = 0.004) => `oklch(${l} ${c} ${warm} / ${a})`;
const white = (a: number) => `oklch(1 0 0 / ${a})`;

// Typography ----------------------------------------------------------------

export const font = {
  // Logical UI alias resolved by fontconfig (50-ambrosia.conf): prefers
  // locally user-installed SF Pro when present (~/.local/share/fonts/),
  // falling back cleanly to Inter Variable. No Apple fonts are ever bundled.
  uiAlias: "Ambrosia UI",
  uiPreferred: ["SF Pro Text", "SF Pro Display", "SF Pro"],
  // The variable face first: Qt maps the static Inter.ttc (13 MB, every cut
  // in one file) once per weight, which costs each app about 50–75 MB.
  ui: ["Inter Variable", "Inter"],
  // Non-Latin UI fallbacks in 50-ambrosia.conf so Arabic/CJK never fall back
  // to FreeMono (monospace) when Inter lacks coverage (Round AFB).
  uiScripts: ["Noto Sans Arabic UI", "Noto Sans Arabic", "Noto Sans CJK KR", "Noto Sans"],
  monoPreferred: ["SF Mono"],
  mono: ["JetBrains Mono"],
  fallback: { ui: "sans-serif", mono: "monospace" },
} as const;

export interface TextStyle {
  size: number;
  line: number;
  weight: number;
}

export const type = {
  largeTitle: { size: 26, line: 32, weight: 700 },
  title1: { size: 22, line: 28, weight: 700 },
  title2: { size: 17, line: 22, weight: 600 },
  title3: { size: 15, line: 20, weight: 600 },
  headline: { size: 13, line: 16, weight: 600 },
  body: { size: 13, line: 16, weight: 400 },
  callout: { size: 12, line: 15, weight: 400 },
  caption: { size: 11, line: 14, weight: 400 },
  footnote: { size: 10, line: 13, weight: 500 },
} satisfies Record<string, TextStyle>;

/** Inter's dynamic-metrics tracking curve, in em. */
export const tracking = (size: number) => -0.0223 + 0.185 * Math.exp(-0.1745 * size);

// Space and shape ------------------------------------------------------------

export const space = {
  "0": 0, "0.5": 2, "1": 4, "1.5": 6, "2": 8, "3": 12, "4": 16,
  "5": 20, "6": 24, "8": 32, "10": 40, "12": 48, "16": 64,
} as const;

export const radius = {
  window: 16,
  sheet: 16,
  panel: 22, // notifications, launcher
  card: 12, // panel 22 − padding 10
  module: 32, // control center modules: capsules, half the 64 unit
  controlCenter: 46, // its blur region: module 32 + padding 14
  popover: 12,
  row: 6, // popover 12 − padding 6
  control: 8,
  controlSmall: 6,
  tooltip: 8,
  dock: 28, // icon corner 12 + padding 16
  capsule: 9999,
} as const;

/** App-icon corner as a fraction of the icon's size (superellipse). */
export const iconCorner = 0.225;
/** Concentric radii never go below this. */
export const minRadius = 4;

export const size = {
  menubar: { height: 30, itemPadding: 10, icon: 16 },
  dock: { icon: 52, padding: 16, gap: 16, margin: 4, indicator: 4, badge: 18 },
  controlCenter: { unit: 64, gap: 12, padding: 14, columns: 4, toggle: 36, track: 4 },
  /** What the volume and brightness keys show: a 306x66 clear Liquid Glass
   *  capsule with 16 segmented ticks, matched to live macOS 27.2.1. */
  hud: { width: 300, height: 62, padding: 20, glyph: 24, gap: 14 },
  /** A screenshot just taken, floating in the screen's bottom right corner:
   *  the box the picture is fitted in, how far from the screen's edges, its
   *  white edge and its corners. By eye, not measured yet. */
  screenshot: { width: 192, height: 128, margin: 20, border: 2, radius: 10 },
  /** Icons on the desktop (what is in ~/Desktop): an icon, the cell it and
   *  its two lines of name take, the room kept between the icons and the
   *  screen's edges, a picture's white edge, and the corners of a chosen
   *  icon's backing. By eye from macOS 26's defaults (64 pt icons, 12 pt
   *  names), not measured yet. */
  desktop: { icon: 64, cellWidth: 108, cellHeight: 112, margin: 8, edge: 2, radius: 8 },
  /** A Dock stack opened (Downloads): a grid of the folder's newest things,
   *  so many across and at most so many rows before it scrolls; a cell, the
   *  icon in it, and the panel's own padding. By eye, not measured yet. */
  stack: { columns: 4, rows: 4, cell: 96, icon: 56, padding: 16, newest: 24 },
  /** The emoji picker (⌃⌘Space): measured from live macOS 26 (320×480 pt,
   *  6 columns × 8 visible rows, 44 pt row pitch, 30 pt emoji glyphs,
   *  5 rows = 30 Frequently Used starters, 28 pt search capsule, 44 pt
   *  bottom category strip). */
  emoji: { columns: 6, rows: 8, cell: 44, glyph: 30, heading: 12, bar: 44, field: 28, padding: 10, recent: 30 },
  /** A new account's welcome: the panel, the mark on its first page, a
   *  picture of each look (`look`, with the ring round the chosen one and
   *  the gap to it) and the room between pictures. By eye from macOS 26's
   *  setup, not measured. */
  welcome: { width: 800, height: 560, padding: 48, mark: 96, lookWidth: 192, lookHeight: 120, lookGap: 32, ring: 4, ringGap: 4 },
  /** The installer's assistant, on the welcome's panel: a text field and the
   *  name before it, a list (networks, time zones) and a row of one, a
   *  disk's tile and its drawing, the bar that fills. By eye from macOS 26's
   *  setup and installer, not measured. */
  installer: { field: 260, label: 120, list: 380, row: 36, disk: 152, driveIcon: 64, bar: 320, barHeight: 6 },
  /** ⌘Tab's strip of apps: an icon, the room round it its highlight takes
   *  (`pad`), the strip's own margin, the row the chosen app's name gets,
   *  and how small icons may get when there are many. By eye from macOS 26,
   *  not measured yet. */
  switcher: { icon: 104, pad: 8, margin: 28, label: 24, minimum: 40 },
  /** Mission Control: the spaces bar while it shows names only (`bar`), a
   *  space's picture once it is opened (`space`, its height) and the room
   *  round it, the ring round the window the pointer is on, and the capsule
   *  with a window's name under it (`label`, `gap` below the window). By eye
   *  from macOS 26, not measured yet. */
  mission: { bar: 40, space: 96, pad: 12, ring: 4, label: 28, gap: 10 },
  /** The picture while the computer starts (Plymouth): the mark in the
   *  middle of a black screen and a thin bar under it, on a screen 1080
   *  high; a taller screen draws them larger by as much. `field` is where a
   *  disk's password goes. By eye from a Mac starting up, not measured. */
  boot: { mark: 96, bar: 192, track: 4, gap: 56, field: 28, dot: 8 },
  // macOS 26: a titled window's bar is 32, a toolbar 52. The controls sit
  // centered in either, as far from the left edge as from the top.
  titlebar: { height: 32, toolbar: 52 },
  windowControls: { diameter: 14, gap: 9 },
  sidebar: { width: 220, row: 28, rowInset: 10 },
  control: { small: 22, regular: 28, large: 36 },
  row: { compact: 24, regular: 28, large: 44 },
  // macOS 26 regular NSSwitch measured at 2x Retina: 52x24pt track, 2pt inset, horizontal pill thumb.
  switch: { width: 52, height: 24, knobWidth: 24, knob: 20 },
  focusRing: { width: 3, offset: 1 },
  scrollbar: { thin: 7, hover: 11, inset: 2 },
  hitTarget: 24,
} as const;

/**
 * Controls as macOS 26 draws them, measured on the Mac (Settings carries the
 * same numbers in settings/qml/Look.qml). The Qt widget style (style/) draws
 * every other app's buttons, boxes and menus from these. They are the Mac's
 * own sizes, so like the window controls they needn't sit on the 2px grid.
 * Its colors (controlColor, the window controls) were read off pictures of
 * the Mac's screen, which hold its display's own values, and are given here
 * as sRGB (ColorSync's conversion: docs/measuring.md).
 */
export const controls = {
  /** A push button: its height, corner, and the room either side of its title. */
  push: { height: 24, radius: 6, padding: 13, minimumDefault: 64 },
  /** A text field, and the box of a combo or a stepper. */
  field: { height: 24, radius: 6, padding: 6 },
  /** A checkbox and a radio button: the box, its corner, the gap to its label. */
  check: { size: 16, radius: 4, gap: 6 },
  /** A slider's track and its knob; a progress bar is a track alone. */
  slider: { track: 6, knobWidth: 20, knobHeight: 16 },
  /** A pop-up button's arrows, and a stepper's. */
  arrows: { width: 20 },
  /** A menu: its corner and inner margin, a row, the highlight's corner and
   *  the room a rule takes (measured live on macOS 26: 12pt outer, 5pt pad, 7pt concentric pill). */
  menu: { radius: 12, margin: 5, row: 24, rowRadius: 7, rowPadding: 9, rule: 11, icon: 16, gap: 6, shortcutGap: 24 },
  /** A tool button's hover, and a tooltip. */
  tool: { radius: 6 },
  tooltip: { radius: 6, padding: 6 },
  /** A segmented control, which is what a tab view's tabs are (Settings'
   *  Segmented.qml): its height and corner, the room either side of a title.
   *  A window's own tabs (Qt's document mode) are taller; `close` is the
   *  button on one of those. */
  tab: { height: 24, radius: 6, padding: 12, document: 28, close: 16 },
  /** A box round a group of controls, and a tab view's pane. Settings' boxes
   *  have corners of 10; other apps put lists edge to edge inside theirs, so
   *  8 here. `padding` is what the box adds to the app's own margins,
   *  `title` how far in its heading starts and `titleGap` the room under it. */
  box: { radius: 12, padding: 4, title: 10, titleGap: 6 },
  /** A row of a list, a tree or a table and its highlight's corner (Files'
   *  rowRadius); a table's header (Settings' tableHeader). */
  row: { height: 24, radius: 6, header: 28 },
  /** How much smaller a table's header and a menu's heading are set. */
  caption: 0.85,
  /** Anything disabled is this opaque. */
  disabled: 0.45,
} as const;

/** The control colors the palette has no role for. */
export const controlColor = {
  /** A button's face, and pressed (measured macOS 27.3: #efefef Light, #383737 Dark over window). */
  face: { light: "oklch(0.18 0.006 85 / 0.068)", dark: white(0.09) },
  facePressed: { light: "oklch(0.18 0.006 85 / 0.14)", dark: white(0.16) },
  /** An empty checkbox, a slider's or progress bar's track. */
  track: { light: "oklch(0.18 0.006 85 / 0.10)", dark: white(0.14) },
  /** A text field and its hairline (measured macOS 27.3: #ffffff Light, #191818 Dark). */
  field: { light: "oklch(1 0 0)", dark: "oklch(0.214 0.002 30)" },
  fieldBorder: { light: "oklch(0.18 0.006 85 / 0.11)", dark: white(0.10) },
  /** A slider's knob (pure #ffffff in both Light and Dark on macOS 27.3). */
  knob: { light: "oklch(1 0 0)", dark: "oklch(1 0 0)" },
  /** A menu, its rim and its rules; a tooltip takes the same. */
  menu: { light: "oklch(0.967 0 0)", dark: "oklch(0.285 0.006 91.6)" },
  menuRim: { light: "oklch(0.879 0 0)", dark: "oklch(0.457 0.003 84.6)" },
  menuRule: { light: "oklch(0.901 0 0)", dark: "oklch(0.394 0.005 91.5)" },
  /** A scroll bar's thumb, at rest and under the pointer. */
  scroller: { light: "oklch(0.18 0.006 85 / 0.35)", dark: white(0.35) },
  scrollerHover: { light: "oklch(0.18 0.006 85 / 0.55)", dark: white(0.55) },
  /** A box's fill, over the window (macOS 27.3 borderless tinted card: #f8f8f8 Light, #2d2c2b Dark). */
  box: { light: "oklch(0.18 0.006 85 / 0.030)", dark: white(0.041) },
  /** A chosen row where the keyboard isn't: in a list without the focus, or
   *  a window behind (Files' selectionInactive). */
  rowUnfocused: { light: "oklch(0.907 0 0)", dark: "oklch(0.426 0.011 100.2)" },
} as const;

// Color ----------------------------------------------------------------------

export interface ModeColors {
  bg: { window: string; content: string; sidebar: string; elevated: string; control: string };
  label: { primary: string; secondary: string; tertiary: string; quaternary: string };
  fill: { primary: string; secondary: string; tertiary: string; quaternary: string };
  separator: string;
  border: string;
  shadow: string;
}

export const color: Pair<ModeColors> = {
  light: {
    bg: {
      window: "oklch(1 0 0)",
      content: "oklch(1 0 0)",
      sidebar: "oklch(0.952 0.001 45)",
      elevated: neutral(0.985, 1, 0.002),
      control: neutral(1, 1, 0),
    },
    label: {
      primary: neutral(0.18, 0.88, 0.006),
      secondary: neutral(0.18, 0.52, 0.006),
      tertiary: neutral(0.18, 0.28, 0.006),
      quaternary: neutral(0.18, 0.12, 0.006),
    },
    fill: {
      primary: neutral(0.18, 0.1, 0.006),
      secondary: neutral(0.18, 0.075, 0.006),
      tertiary: neutral(0.18, 0.05, 0.006),
      quaternary: neutral(0.18, 0.03, 0.006),
    },
    separator: neutral(0.18, 0.1, 0.006),
    border: neutral(0.18, 0.14, 0.006),
    shadow: "oklch(0.16 0.02 60)",
  },
  dark: {
    bg: {
      window: "oklch(0.256 0.002 30)",
      content: "oklch(0.234 0 0)",
      sidebar: "oklch(0.292 0.009 55)",
      elevated: neutral(0.31, 1, 0.005),
      control: neutral(0.4, 1, 0.005),
    },
    label: {
      primary: white(0.9),
      secondary: white(0.56),
      tertiary: white(0.3),
      quaternary: white(0.14),
    },
    fill: {
      primary: white(0.16),
      secondary: white(0.12),
      tertiary: white(0.08),
      quaternary: white(0.05),
    },
    separator: white(0.12),
    border: white(0.14),
    shadow: "oklch(0.08 0.01 60)",
  },
};

export const palette: Record<string, Pair<string>> = {
  red: { light: "oklch(0.63 0.22 25)", dark: "oklch(0.68 0.21 25)" },
  orange: { light: "oklch(0.72 0.18 52)", dark: "oklch(0.76 0.17 54)" },
  yellow: { light: "oklch(0.84 0.17 88)", dark: "oklch(0.87 0.16 90)" },
  green: { light: "oklch(0.68 0.18 148)", dark: "oklch(0.74 0.18 148)" },
  mint: { light: "oklch(0.78 0.13 175)", dark: "oklch(0.82 0.13 175)" },
  teal: { light: "oklch(0.68 0.11 200)", dark: "oklch(0.74 0.11 200)" },
  cyan: { light: "oklch(0.72 0.13 225)", dark: "oklch(0.78 0.12 225)" },
  blue: { light: "oklch(0.6 0.2 258)", dark: "oklch(0.66 0.19 258)" },
  indigo: { light: "oklch(0.52 0.2 280)", dark: "oklch(0.6 0.19 280)" },
  purple: { light: "oklch(0.58 0.2 305)", dark: "oklch(0.65 0.19 305)" },
  pink: { light: "oklch(0.63 0.22 5)", dark: "oklch(0.69 0.21 5)" },
  brown: { light: "oklch(0.6 0.06 65)", dark: "oklch(0.66 0.06 65)" },
  gray: { light: "oklch(0.6 0.01 85)", dark: "oklch(0.66 0.01 85)" },
};

/** Status roles, as names in `palette`. */
export const status = { destructive: "red", error: "red", warning: "orange", success: "green" } as const;

/** User-selectable accents. Everything else about each accent is derived. */
export const accent = {
  default: "blue",
  options: {
    blue: { light: "oklch(0.6015 0.2180 257.45)", dark: "oklch(0.6015 0.2180 257.45)" },
    purple: { light: "oklch(0.56 0.2 300)", dark: "oklch(0.64 0.19 300)" },
    pink: { light: "oklch(0.62 0.21 355)", dark: "oklch(0.68 0.2 355)" },
    red: { light: "oklch(0.6 0.21 25)", dark: "oklch(0.66 0.2 25)" },
    orange: { light: "oklch(0.7 0.18 50)", dark: "oklch(0.74 0.17 52)" },
    honey: { light: "oklch(0.8 0.15 80)", dark: "oklch(0.82 0.14 80)" },
    green: { light: "oklch(0.64 0.17 148)", dark: "oklch(0.7 0.17 148)" },
    graphite: { light: "oklch(0.55 0.01 85)", dark: "oklch(0.68 0.01 85)" },
  } as Record<string, Pair<string>>,
  /** Minimum contrast for white text on the accent before falling back to ink. */
  fgContrast: 3,
  /** Minimum contrast for accent-colored text on `bg.content`. */
  textContrast: 4.5,
  /** Opacity of the accent behind selected text. */
  highlight: 0.28,
};

/** Close, minimize and zoom: macOS 27.2.1's Liquid Glass jewel tones, measured
 *  directly at 2x (close rgb(233,87,80), minimize rgb(248,182,52), zoom
 *  rgb(53,181,45)). Inactive windows show them in `fill.primary` on the window. */
export const windowControls: Record<"close" | "minimize" | "zoom", Pair<string>> = {
  close: { light: "oklch(0.685 0.186 25.5)", dark: "oklch(0.648 0.195 25.8)" },
  minimize: { light: "oklch(0.842 0.165 86.2)", dark: "oklch(0.822 0.172 86.0)" },
  zoom: { light: "oklch(0.768 0.200 139.2)", dark: "oklch(0.688 0.215 142.0)" },
};

/** The half point just inside each lit light's side edge: a slightly deeper
 *  shade of its own jewel tone, measured at 2x on macOS 27.2.1 (while top and
 *  bottom catch a bright Liquid Glass specular rim). Inactive lights keep a
 *  ring of black. */
export const windowControlRims: Record<"close" | "minimize" | "zoom", Pair<string>> = {
  close: { light: "oklch(0.648 0.175 26.6)", dark: "oklch(0.625 0.185 26.5)" },
  minimize: { light: "oklch(0.790 0.150 79.0)", dark: "oklch(0.790 0.152 79.4)" },
  zoom: { light: "oklch(0.716 0.187 139.5)", dark: "oklch(0.645 0.200 142.2)" },
};

/** Hover glyph colors inside each lit light: deep jewel-tinted dark tones
 *  measured directly at 2x on macOS 27.2.1 (crimson #8A0000, rust-amber
 *  #AC2900, forest green #004700). */
export const windowControlGlyphs: Record<"close" | "minimize" | "zoom", Pair<string>> = {
  close: { light: "oklch(0.398 0.163 29.2)", dark: "oklch(0.398 0.163 29.2)" },
  minimize: { light: "oklch(0.490 0.184 34.8)", dark: "oklch(0.490 0.184 34.8)" },
  zoom: { light: "oklch(0.345 0.118 142.5)", dark: "oklch(0.345 0.118 142.5)" },
};

/** The glyphs all three lights show while the pointer is over them, fitted to
 *  macOS 26's at 2x (dark and light): filled shapes on the light's 14-unit
 *  box, black at `opacity`. Close is an × of two `stroke`-wide bars cut square
 *  at its box; minimize a capsule between two centres; zoom a square split
 *  along its rising diagonal into two triangles, `gap` apart. A window that
 *  can't go full screen (System Settings) shows plus on zoom instead: the
 *  minimize capsule and its upright twin. */
export const windowGlyphs = {
  opacity: 0.5,
  close: { box: [3.5, 10.5], stroke: 2 },
  minimize: { ends: [4, 10], radius: 1 },
  zoom: { box: [4, 10], gap: 2.0 },
  plus: { ends: [4, 10], radius: 1 },
} as const;

// Materials and elevation ---------------------------------------------------

export interface Material {
  blur: number;
  saturate: number;
  /** What is laid over what shows through. Where the material has a `law`
   *  and our compositor is behind the pane, nothing is laid over: the tint
   *  is then only for where it isn't (the web preview, KWin's own blur). */
  tint: Pair<string>;
  /** A material our compositor draws whole (from version 2 of its
   *  protocol), in each appearance: what is behind, softened and saturated
   *  by `saturate`, times `gain` less `knee` times its own lightness, plus
   *  `lift` (a share of white). Nothing is clipped on the way, so a strong
   *  color keeps its strength, which a tint laid over can't give. Where
   *  `knee` is a pair the pane's size decides: the first up to
   *  glass.tone.small pixels on its smaller side, the second from
   *  glass.tone.large, in proportion between. */
  law?: Pair<Law>;
}

export interface Law {
  saturate: number;
  gain: number;
  lift: number;
  knee?: [number, number];
}

export const material = {
  // Liquid glass: what is behind shows through, softened, and the pane's
  // lens (glass.refraction) bends it at the rim. Regular and clear are set
  // to macOS 27's own glass (NSGlassEffectView's two styles, measured
  // 2026-12-10 over sixteen grays and sixteen colors under panes of many
  // sizes, in Dark and in Light: glass/MEASURE.md), each as a law the
  // compositor draws whole. Clear lets seven tenths of the picture through,
  // a third more saturated, over a tenth of white in Dark and three tenths
  // in Light. Regular in Light is four tenths of the picture, twice as
  // saturated, over half of white. Regular in Dark lets darks and mids
  // through and holds whites down, the more the larger the pane: white
  // shows as 0.7 under a pane up to 64 on its smaller side and as 0.45
  // from 104 (dimmer than a light gray does), black as 0.08 under any. A
  // Mac's glass softens as a Gaussian of 13 does under regular; under
  // clear by the pane's size (10 at 40 high, 15 at 80, 20 from 120): ours
  // is set for the Dock's height. The tints are those laws as nearly as a
  // tint can say them. Thin and thick are ours (Apple has no such styles).
  thin: {
    blur: 10, saturate: 1.65,
    tint: { light: neutral(0.96, 0.42, 0.002), dark: neutral(0.28, 0.24, 0) },
    law: {
      light: { saturate: 1.65, gain: 0.56, lift: 0.39 },
      dark: { saturate: 1.4, gain: 0.81, knee: [0.22, 0.22], lift: 0.15 },
    },
  },
  regular: {
    blur: 13, saturate: 2.13,
    tint: { light: neutral(0.922, 0.58, 0), dark: neutral(0.38, 0.3, 0) },
    law: {
      light: { saturate: 2.13, gain: 0.417, lift: 0.528 },
      dark: { saturate: 1.33, gain: 1.013, knee: [0.393, 0.649], lift: 0.085 },
    },
  },
  thick: {
    blur: 16, saturate: 1.9,
    tint: { light: neutral(0.96, 0.62, 0.002), dark: neutral(0.22, 0.44, 0) },
    law: {
      light: { saturate: 1.9, gain: 0.36, lift: 0.6 },
      dark: { saturate: 1.35, gain: 0.84, knee: [0.44, 0.56], lift: 0.088 },
    },
  },
  clear: {
    blur: 4.5, saturate: 1.5,
    tint: { light: neutral(0.742, 0.262, 0), dark: neutral(0.28, 0.28, 0) },
    law: {
      light: { saturate: 1.74, gain: 0.738, lift: 0.176 },
      dark: { saturate: 1.38, gain: 0.92, knee: [0.236, 0.236], lift: 0.045 },
    },
  },
  /** Blur only, for surfaces whose content carries the glass (control center). */
  backdrop: {
    blur: 12, saturate: 1,
    tint: { light: white(0), dark: white(0) },
  },
} satisfies Record<string, Material>;

export const glass = {
  rim: { light: white(0.72), dark: white(0.22) },
  edge: { light: neutral(0.18, 0.12, 0.006), dark: "oklch(0 0 0 / 0.45)" },
  noise: 0.003,
  /** Where a law's knee goes by the pane's size (regular in Dark): its
   *  first figure up to `small` pixels on the pane's smaller side, its
   *  second from `large`, as measured on a Mac. */
  tone: { small: 64, large: 104 },
  /** The lens (compositor shader only), set to macOS 27's glass as
   *  measured (2026-12-10, a diagonal edge behind panes 40, 60, 100 and 120
   *  high: glass/MEASURE.md). A rounded pane is a slab of glass `depth`
   *  thick lying on what is behind it, its rim rounded down to nothing over
   *  `bevel` pixels along a convex squircle of the eighth power (nearly all
   *  of the rounding in the first third). Light bends at that surface by
   *  Snell's law for glass of `index` and goes on through the glass's
   *  height: what shows in the rim lies further in, 43 pixels at the very
   *  edge of a large pane, a third of that 8 in, nothing by 30. A pane
   *  whose half-height is `whole` or more has all of the depth, a smaller
   *  one a depth in proportion; however round its corners, as a Mac's. A
   *  square-cornered one is a flat sheet. The shader blends crisp background
   *  sampling and subtle dispersion inside the outer curved lip, plus
   *  directional specular rim lighting and inner meniscus depth. */
  refraction: { bevel: 88, depth: 67, index: 1.5, whole: 43, specularAngle: -45, specular: 0.08 },
};

/** [x, y, blur, spread, opacity of the mode's shadow ink] */
export type ShadowLayer = [number, number, number, number, number];

export const shadow: Record<string, Pair<ShadowLayer[]>> = {
  // Fitted directly to live macOS 26 active & inactive NSWindow shadows on
  // charizard (2x Retina, bottom + left + top edges simultaneously: RMS < 0.005).
  window: {
    light: [[0, 18, 40, 0, 0.39], [0, 1, 4, 0, 0.03]],
    dark: [[0, 18, 40, 0, 0.69], [0, 2, 8, 0, 0.03]],
  },
  windowInactive: {
    light: [[0, 8, 16, 0, 0.18], [0, 2, 8, 0, 0.06]],
    dark: [[0, 8, 16, 0, 0.39], [0, 2, 8, 0, 0.09]],
  },
  popover: {
    light: [[0, 10, 36, 0, 0.2], [0, 1, 4, 0, 0.1]],
    dark: [[0, 10, 36, 0, 0.24], [0, 1, 4, 0, 0.14]],
  },
  panel: {
    light: [[0, 10, 30, 0, 0.2], [0, 1, 2, 0, 0.08]],
    dark: [[0, 10, 30, 0, 0.45], [0, 1, 2, 0, 0.3]],
  },
  control: {
    light: [[0, 0.5, 1.5, 0, 0.18]],
    dark: [[0, 0.5, 1.5, 0, 0.4]],
  },
};

// Motion and input -----------------------------------------------------------

export interface Spring {
  /** Seconds, roughly the time to settle. */
  response: number;
  /** 1 = critically damped (no overshoot); lower = bouncier. */
  damping: number;
}

export const spring = {
  snappy: { response: 0.24, damping: 0.92 },
  smooth: { response: 0.38, damping: 1 },
  bouncy: { response: 0.45, damping: 0.72 },
  gesture: { response: 0.32, damping: 0.86 },
} satisfies Record<string, Spring>;

/** Exits use this fraction of the entrance spring's response. */
export const exitScale = 0.7;

/** Opacity-only changes, in ms, on a decelerating curve. */
export const fade = { fast: 120, base: 200, slow: 320 } as const;
export const fadeCurve = [0.3, 0, 0, 1] as const;

/**
 * Sequences that aren't a single spring, in ms, measured frame by frame from
 * screen recordings of the reference. Opacity follows `fadeCurve`.
 */
export const choreography = {
  controlCenter: { blurIn: 60, fadeIn: 100, fadeInDelay: 16, lightUpDelay: 70, lightUp: 160, fadeOut: 200 },
  /** The keys' display comes at once, stays this long after the last
   *  press, and fades. Not measured yet: by eye, until there is a recording. */
  hud: { fadeIn: 80, linger: 1500, fadeOut: 300 },
  /** A screenshot's thumbnail slides in from the screen's edge, floats this
   *  long, and slides back out. By eye. */
  screenshot: { slide: 320, linger: 5000 },
};

export const input = {
  scrollDeceleration: 0.998,
  rubberBand: 0.55,
  tooltipDelay: 600,
  scrollbarHide: 800,
} as const;
