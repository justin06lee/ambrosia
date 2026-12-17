// GTK themes as color overrides on top of the stock themes:
//   gtk-4.0/gtk.css    libadwaita ≥ 1.6 CSS variables, light and dark in one file
//   gtk-3.0/gtk-*.css  named colors for adw-gtk3 / Adwaita GTK3, one file per mode
//                      (GTK3 has no prefers-color-scheme, so the active one is copied)
// Both also draw client-side titlebars' window controls as our traffic lights,
// with the glyphs Files draws (assets/*.svg beside each CSS file).

import * as t from "../../../design/tokens";
import type { Mode } from "../../../design/tokens";
import { rgba, toCss, toHex, type RGBA } from "../color";
import type { Resolved, ResolvedMode } from "../resolve";
import { HEADER, fontStack, pt, svgPath, windowGlyphPolygons } from "./shared";
import { checkGlyphs, controlVars, controls } from "./gtkcontrols";

const WHITE: RGBA = { r: 255, g: 255, b: 255, a: 1 };
const DARK_FG: RGBA = { r: 0, g: 0, b: 0, a: 0.8 };

/** The shared role → color mapping, in libadwaita's vocabulary. */
function roles(m: ResolvedMode, mode: Mode): Record<string, RGBA> {
  const a = m.accents[t.accent.default]!;
  const fg = m.label.primary;
  // True sRGB surfaces calibrated against macOS 26 (sips --matchTo sRGB).
  const win: RGBA = mode === "light" ? { r: 0xff, g: 0xff, b: 0xff, a: 1 } : { r: 0x24, g: 0x23, b: 0x22, a: 1 };
  const view: RGBA = mode === "light" ? { r: 0xff, g: 0xff, b: 0xff, a: 1 } : { r: 0x1e, g: 0x1e, b: 0x1e, a: 1 };
  const side: RGBA = mode === "light" ? { r: 0xf0, g: 0xef, b: 0xee, a: 1 } : { r: 0x30, g: 0x2b, b: 0x28, a: 1 };
  return {
    "accent-bg-color": a.bg,
    "accent-fg-color": a.fg,
    "accent-color": a.text,
    "destructive-bg-color": m.status.destructive,
    "destructive-fg-color": WHITE,
    "success-bg-color": m.status.success,
    "success-fg-color": WHITE,
    "warning-bg-color": m.status.warning,
    "warning-fg-color": DARK_FG,
    "error-bg-color": m.status.error,
    "error-fg-color": WHITE,
    "window-bg-color": win,
    "window-fg-color": fg,
    "view-bg-color": view,
    "view-fg-color": fg,
    "headerbar-bg-color": win,
    "headerbar-fg-color": fg,
    "headerbar-border-color": m.separator,
    "headerbar-backdrop-color": win,
    "headerbar-shade-color": m.separator,
    "headerbar-darker-shade-color": m.fill.primary,
    "sidebar-bg-color": side,
    "sidebar-fg-color": fg,
    "sidebar-backdrop-color": side,
    "sidebar-border-color": m.separator,
    "sidebar-shade-color": m.separator,
    "secondary-sidebar-bg-color": side,
    "secondary-sidebar-fg-color": fg,
    "secondary-sidebar-backdrop-color": side,
    "secondary-sidebar-border-color": m.separator,
    "secondary-sidebar-shade-color": m.separator,
    "card-bg-color": mode === "light" ? { r: 0xf9, g: 0xf9, b: 0xf9, a: 1 } : { r: 0x28, g: 0x28, b: 0x28, a: 1 },
    "card-fg-color": fg,
    "card-shade-color": m.separator,
    "overview-bg-color": win,
    "overview-fg-color": fg,
    "thumbnail-bg-color": view,
    "thumbnail-fg-color": fg,
    "active-toggle-bg-color": mode === "light" ? m.bg.control : m.fill.primary,
    "active-toggle-fg-color": fg,
    "dialog-bg-color": m.bg.elevated,
    "dialog-fg-color": fg,
    "popover-bg-color": m.bg.elevated,
    "popover-fg-color": fg,
    "popover-shade-color": m.separator,
    "shade-color": { ...m.shadow, a: mode === "light" ? 0.07 : 0.36 },
    "scrollbar-outline-color": mode === "light" ? WHITE : { r: 0, g: 0, b: 0, a: 0.5 },
  };
}

/** GNOME's accent picker choices, filled from our accents where names match. */
function accentPicker(m: ResolvedMode): Record<string, RGBA> {
  const pick = (accent: string) => m.accents[accent]!.bg;
  return {
    "accent-blue": pick("blue"),
    "accent-teal": m.palette.teal!,
    "accent-green": pick("green"),
    "accent-yellow": pick("honey"),
    "accent-orange": pick("orange"),
    "accent-red": pick("red"),
    "accent-pink": pick("pink"),
    "accent-purple": pick("purple"),
    "accent-slate": pick("graphite"),
  };
}

// Window controls ---------------------------------------------------------------

/** GTK 3 draws a titlebutton's image at its 16px menu-icon size; GTK 4 takes
 *  -gtk-icon-size, the light's own 14. */
const GTK3_ICON = 16;

/** The pictures beside each CSS file: the glyphs titlebuttons show on hover,
 *  one file each (GTK calls zoom "maximize"), and the marks of a checkbox and
 *  a radio button. GTK 3's glyphs are solid black: the image's opacity makes
 *  them 50%, since GTK 3 recolours them as symbolic icons and would drop the
 *  SVG's own. They are 16px canvases with the light's 14px box centred, so
 *  the glyph isn't scaled. */
export const titlebuttonGlyphs = (gtk: "gtk-3.0" | "gtk-4.0"): Record<string, string> => {
  const glyphs = windowGlyphPolygons();
  const d = t.size.windowControls.diameter;
  const four = gtk === "gtk-4.0";
  const canvas = four ? d : GTK3_ICON;
  const o = -(canvas - d) / 2;
  // GTK 4 paints its glyph as the light's background, a picture scaled to
  // the light: four times the size, so it stays sharp on a dense screen,
  // and with the opacity in the file.
  const px = four ? canvas * GTK4_GLYPH_SCALE : canvas;
  const glyphKey = (name: "close" | "minimize" | "maximize") => (name === "maximize" ? "zoom" : name);
  return {
    ...Object.fromEntries(
      (["close", "minimize", "maximize"] as const).map((name) => {
        const key = glyphKey(name);
        const fill = `fill="${toHex(rgba(t.windowControlGlyphs[key].dark))}"`;
        return [
          `assets/${name}.svg`,
          `<svg xmlns="http://www.w3.org/2000/svg" width="${px}" height="${px}" viewBox="${o} ${o} ${canvas} ${canvas}">` +
            `<path d="${svgPath(glyphs[key])}" ${fill}/></svg>\n`,
        ];
      }),
    ),
    ...checkGlyphs(),
  };
};
const GTK4_GLYPH_SCALE = 4;

/** GTK 3's Adwaita headerbar: 46 tall, 6 of padding at each end, and 6
 *  between its buttons (a widget property CSS can't reach). */
const GTK3_HEADERBAR = { height: 46, padding: 6, spacing: 6 };

/**
 * Close, minimize and zoom on GTK's own titlebars: 14px circles 9 apart, gray
 * on backdrop, each glyph on hover (GTK 4: all three while the pointer is over
 * any, as on a Mac; GTK 3 hovers buttons one at a time). `group` is GTK 4's
 * node holding the three. GTK 3 spaces them by margins, less its own spacing,
 * sets the first as far from the left edge as from the top, as macOS does, and
 * pulls its 16px image in to the light's 14.
 */
function titlebuttons(m: ResolvedMode, mode: Mode, buttons: string, group: string | null): string {
  const c = m.windowControls;
  const d = t.size.windowControls.diameter;
  const gap = t.size.windowControls.gap;
  const rim = mode === "light" ? 0.12 : 0.25;
  const glyphOn = group ? [`${group}:hover ${buttons}`, `${buttons}:hover`] : [`${buttons}:hover`];
  const each = (sel: string[], suffix: string) => sel.map((s) => s + suffix).join(",\n");
  const bar = GTK3_HEADERBAR;
  const spacing = group
    ? `${group} { border-spacing: ${gap}px; }`
    : `${buttons}:first-child { margin-left: ${Math.round((bar.height - d) / 2 - bar.padding)}px; }\n` +
      `${buttons} + ${buttons} { margin-left: ${gap - bar.spacing}px; }`;
  return `
/* Window controls: traffic lights. */
${buttons} {
  min-width: ${d}px; min-height: ${d}px; padding: 0; margin: 0;
  border: none; border-radius: 50%; outline: none;
  background-image: none; box-shadow: inset 0 0 0 0.5px rgba(0, 0, 0, ${rim});
  -gtk-icon-shadow: none;
}
${spacing}
${buttons} image { opacity: 0; color: #000;${group ? ` -gtk-icon-size: ${d}px; min-width: ${d}px; min-height: ${d}px;` : ` margin: ${-(GTK3_ICON - d) / 2}px;`} }
${buttons}.close { background-color: ${toCss(c.close)}; box-shadow: inset 0 1px 0.5px rgba(255, 255, 255, 0.52), inset 0 -1px 0.5px rgba(255, 255, 255, 0.48), inset 0 0 0 0.5px ${toCss(c.closeRim)}; }
${buttons}.minimize { background-color: ${toCss(c.minimize)}; box-shadow: inset 0 1px 0.5px rgba(255, 255, 255, 0.52), inset 0 -1px 0.5px rgba(255, 255, 255, 0.48), inset 0 0 0 0.5px ${toCss(c.minimizeRim)}; }
${buttons}.maximize { background-color: ${toCss(c.zoom)}; box-shadow: inset 0 1px 0.5px rgba(255, 255, 255, 0.52), inset 0 -1px 0.5px rgba(255, 255, 255, 0.48), inset 0 0 0 0.5px ${toCss(c.zoomRim)}; }
${buttons}:backdrop, ${buttons}:disabled { background-color: ${toCss(c.inactive)}; box-shadow: inset 0 0 0 0.5px rgba(0, 0, 0, ${rim}); }
${each(glyphOn, ".close image")} { opacity: 1; -gtk-icon-source: url("assets/close.svg"); }
${each(glyphOn, ".minimize image")} { opacity: 1; -gtk-icon-source: url("assets/minimize.svg"); }
${each(glyphOn, ".maximize image")} { opacity: 1; -gtk-icon-source: url("assets/maximize.svg"); }
${buttons}:backdrop:hover.close { background-color: ${toCss(c.close)}; }
${buttons}:backdrop:hover.minimize { background-color: ${toCss(c.minimize)}; }
${buttons}:backdrop:hover.maximize { background-color: ${toCss(c.zoom)}; }
${buttons}:active { box-shadow: inset 0 0 0 0.5px rgba(0, 0, 0, ${rim}), inset 0 0 0 ${d}px rgba(0, 0, 0, 0.18); }
`;
}

/**
 * GTK 4's: the button is stretched to the bar's height, so the light is its
 * image (a 14px circle in the button's middle), the icon GTK put there made
 * invisible, and the glyph a background picture on it while the pointer is
 * over any of the three.
 */
function titlebuttons4(m: ResolvedMode, mode: Mode): string {
  const c = m.windowControls;
  const d = t.size.windowControls.diameter;
  const gap = t.size.windowControls.gap;
  const rim = mode === "light" ? 0.12 : 0.25;
  const B = "windowcontrols > button";
  // Named by their classes, so these outrank the controls' rules for a
  // button with an icon and for one in a titlebar.
  const every = ["close", "minimize", "maximize"]
    .flatMap((cls) => ["", ":hover", ":active", ":checked", ":backdrop", ":focus-visible"].map((s) => `${B}.${cls}${s}`))
    .join(", ");
  const light = (cls: string, fill: RGBA, edge: RGBA) => `${B}.${cls} > image { background-color: ${toCss(fill)}; box-shadow: inset 0 1px 0.5px rgba(255, 255, 255, 0.52), inset 0 -1px 0.5px rgba(255, 255, 255, 0.48), inset 0 0 0 0.5px ${toCss(edge)}; }
windowcontrols:hover > button.${cls} > image { background-color: ${toCss(fill)}; background-image: url("assets/${cls}.svg"); }`;
  return `
/* Window controls: traffic lights. */
windowcontrols { border-spacing: ${gap}px; }
windowcontrols.start:not(.empty) { margin-left: ${GTK4_LIGHTS_INSET}px; margin-right: ${GTK4_LIGHTS_INSET}px; }
${every} {
  min-width: ${d}px; min-height: ${d}px; padding: 0; margin: 0;
  border: none; border-radius: 0; outline: none; background: none; box-shadow: none;
}
${B} > image, ${B}:hover > image, ${B}:active > image {
  min-width: ${d}px; min-height: ${d}px; padding: 0; margin: 0; border-radius: 50%;
  -gtk-icon-size: ${d}px; color: transparent; transition: none;
  background-size: ${d}px ${d}px; background-repeat: no-repeat; background-position: center;
}
${light("close", c.close, c.closeRim)}
${light("minimize", c.minimize, c.minimizeRim)}
${light("maximize", c.zoom, c.zoomRim)}
${B}:backdrop > image, ${B}:disabled > image { background-color: ${toCss(c.inactive)}; box-shadow: inset 0 0 0 0.5px rgba(0, 0, 0, ${rim}); }
${B}:active > image { box-shadow: inset 0 0 0 0.5px rgba(0, 0, 0, ${rim}), inset 0 0 0 ${d}px rgba(0, 0, 0, 0.18); }
`;
}
/** How far GTK 4's first light sits from the bar's own padding. */
const GTK4_LIGHTS_INSET = 10;

const vars = (entries: Record<string, RGBA>, indent: string) =>
  Object.entries(entries).map(([k, c]) => `${indent}--${k}: ${toCss(c)};`).join("\n");

export function gtk4(r: Resolved): string {
  const fonts = [
    `  --document-font-family: ${fontStack([...t.font.uiPreferred, ...t.font.ui], t.font.fallback.ui)};`,
    `  --document-font-size: ${pt(t.type.body.size)}pt;`,
    `  --monospace-font-family: ${fontStack(t.font.mono, t.font.fallback.mono)};`,
    `  --monospace-font-size: ${pt(t.type.body.size)}pt;`,
    `  --window-radius: ${t.radius.window}px;`,
  ].join("\n");
  const light = r.modes.light;
  const dark = r.modes.dark;
  return `/* ${HEADER} */

:root {
${vars({ ...roles(light, "light"), ...accentPicker(light) }, "  ")}
${controlVars(light, "light", "  ")}
${fonts}
}

@media (prefers-color-scheme: dark) {
  :root {
${vars({ ...roles(dark, "dark"), ...accentPicker(dark) }, "    ")}
${controlVars(dark, "dark", "    ")}
  }
}
${controls(4)}${titlebuttons4(light, "light")}
@media (prefers-color-scheme: dark) {
${titlebuttons4(dark, "dark")}
}
`;
}

const GTK3_BUTTONS = "button.titlebutton";

export function gtk3(r: Resolved, mode: Mode): string {
  const m = r.modes[mode];
  const named = roles(m, mode);
  const legacy: Record<string, RGBA> = {
    theme_bg_color: named["window-bg-color"]!,
    theme_fg_color: m.label.primary,
    theme_base_color: named["view-bg-color"]!,
    theme_text_color: m.label.primary,
    theme_selected_bg_color: m.accents[t.accent.default]!.bg,
    theme_selected_fg_color: m.accents[t.accent.default]!.fg,
    theme_unfocused_bg_color: named["window-bg-color"]!,
    theme_unfocused_fg_color: m.label.secondary,
    borders: m.border,
    unfocused_borders: m.separator,
  };
  const lines = [
    ...Object.entries(named).map(([k, c]) => `@define-color ${k.replaceAll("-", "_")} ${toCss(c)};`),
    "",
    ...Object.entries(legacy).map(([k, c]) => `@define-color ${k} ${toCss(c)};`),
  ];
  return `/* ${HEADER} */\n/* ${mode} */\n\n${lines.join("\n")}\n${controls(3, m, mode)}${titlebuttons(m, mode, GTK3_BUTTONS, null)}`;
}
