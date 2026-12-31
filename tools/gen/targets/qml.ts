// The QML singleton the shell (Quickshell) imports as `import Ambrosia`.
// Colors switch with `Theme.dark`; the accent with `Theme.accentName`.

import * as t from "../../../design/tokens";
import { toQtHex, type RGBA } from "../color";
import type { Resolved, ResolvedMode } from "../resolve";
import { tileIconNames } from "./icons";
import { HEADER, slug, svgPath, windowGlyphPolygons } from "./shared";

type Tree = { [key: string]: Tree | RGBA | number | string | boolean | unknown[] };

const isColor = (v: unknown): v is RGBA =>
  typeof v === "object" && v !== null && !Array.isArray(v) && "r" in v && "a" in v;

function value(v: unknown): [string, string] {
  if (isColor(v)) return ["color", `"${toQtHex(v)}"`];
  if (typeof v === "number") return [Number.isInteger(v) ? "int" : "real", `${v}`];
  if (typeof v === "boolean") return ["bool", `${v}`];
  if (typeof v === "string") return ["string", JSON.stringify(v)];
  return ["var", JSON.stringify(v)];
}

// QML rejects ECMAScript keywords as property names (qmllint caught `switch`);
// those keys get a trailing underscore: `Theme.size.switch_.width`.
const keywords = new Set(
  ("break case catch class const continue debugger default delete do else enum export extends false finally for " +
    "function if import in instanceof let new null return static super switch this throw true try typeof var void " +
    "while with yield await implements interface package private protected public").split(" "),
);

const identifier = (key: string) => {
  const name = slug(key).replace(/^(\d)/, "s$1");
  return keywords.has(name) ? `${name}_` : name;
};

function object(tree: Tree, depth: number): string {
  const pad = "    ".repeat(depth + 1);
  const lines = Object.entries(tree).map(([key, v]) => {
    const name = identifier(key);
    if (typeof v === "object" && v !== null && !Array.isArray(v) && !isColor(v)) {
      return `${pad}readonly property QtObject ${name}: ${object(v as Tree, depth + 1)}`;
    }
    const [kind, literal] = value(v);
    return `${pad}readonly property ${kind} ${name}: ${literal}`;
  });
  return `QtObject {\n${lines.join("\n")}\n${"    ".repeat(depth)}}`;
}

function modeTree(m: ResolvedMode): Tree {
  return {
    bg: m.bg,
    label: m.label,
    fill: m.fill,
    separator: m.separator,
    border: m.border,
    palette: m.palette,
    status: m.status,
    accents: m.accents as unknown as Tree,
    material: Object.fromEntries(Object.entries(m.material).map(([k, v]) => [k, { tint: v.tint }])),
    glass: m.glass,
    windowControls: m.windowControls,
    shadow: Object.fromEntries(
      Object.entries(m.shadows).map(([k, s]) => [
        k,
        {
          color: s.color,
          layers: s.layers.map(([x, y, blur, spread, opacity]) => ({ x, y, blur, spread, opacity })),
        },
      ]),
    ),
  } as Tree;
}

export function qml(r: Resolved): string {
  const statics: Tree = {
    text: Object.fromEntries(
      Object.entries(t.type).map(([k, s]) => [k, { ...s, tracking: +(t.tracking(s.size) * s.size).toFixed(3) }]),
    ),
    space: t.space as unknown as Tree,
    radius: { ...t.radius, minimum: t.minRadius, iconCorner: t.iconCorner },
    size: t.size as unknown as Tree,
    material: Object.fromEntries(Object.entries(t.material).map(([k, m]: [string, t.Material]) => [k, { blur: m.blur, saturate: m.saturate, whole: m.law !== undefined }])),
    refraction: t.glass.refraction,
    spring: Object.fromEntries(
      Object.entries(r.springs).map(([k, s]) => [
        k,
        { mass: s.mass, stiffness: s.stiffness, damping: s.damping, duration: s.duration },
      ]),
    ),
    exit: Object.fromEntries(
      Object.entries(r.exits).map(([k, s]) => [
        k,
        { mass: s.mass, stiffness: s.stiffness, damping: s.damping, duration: s.duration },
      ]),
    ),
    fade: { ...t.fade, curve: [...t.fadeCurve] },
    choreography: t.choreography as unknown as Tree,
    input: t.input as unknown as Tree,
    // The lights' hover glyphs: fill each path in black at `opacity`, on the light's 14-unit box.
    windowGlyphs: {
      opacity: t.windowGlyphs.opacity,
      ...Object.fromEntries(Object.entries(windowGlyphPolygons()).map(([k, polys]) => [k, svgPath(polys)])),
    },
  };

  const staticProps = object(statics, 0)
    .split("\n")
    .slice(1, -1)
    .join("\n");

  return `// ${HEADER}
pragma Singleton
import QtQuick

QtObject {
    property bool dark: false
    property string accentName: ${JSON.stringify(t.accent.default)}
    property string highlightName: "auto"
    property bool reduceTransparency: false
    property bool reduceMotion: false
    property bool increaseContrast: false
    property bool showBorders: false
    property bool differentiateWithoutColor: false
    property real glassTint: 0.5
    property bool wallpaperTint: true
    property string wallpaperColor: ""
    property string scrollBars: "auto"

    readonly property string uiFont: ${JSON.stringify(t.font.uiAlias)}
    readonly property string monoFont: ${JSON.stringify(t.font.mono[0])}

    // The icon theme's names that are drawn on a whole tile, margin and all
    // (design/icons.ts): the Dock shows these larger than a plain icon.
    readonly property var tileIcons: ${JSON.stringify(tileIconNames())}
    readonly property var accentNames: ${JSON.stringify(Object.keys(t.accent.options))}

    readonly property QtObject color: dark ? darkColors : lightColors
    readonly property QtObject accent: accentNames.includes(accentName) ? color.accents[accentName] : color.accents[${JSON.stringify(t.accent.default)}]
    readonly property color textHighlight: (highlightName !== "auto" && accentNames.includes(highlightName))
        ? color.accents[highlightName].highlight : accent.highlight
    readonly property QtObject windowControls: color.windowControls

    // Cached once at Theme startup so trackingFor() never calls Qt.locale() per Label.
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft

    // Cursive Arabic script must never receive non-zero Latin tracking (Round AFB/AFL).
    function hasArabicScript(text) {
        return typeof text === "string" && /[\\u0600-\\u06FF\\u0750-\\u077F\\u08A0-\\u08FF\\uFB50-\\uFDFF\\uFE70-\\uFEFF]/.test(text);
    }

    // Optical-size tracking in logical px: for 12-18 pt, variable font opsz
    // supplies Apple's exact optical tracking. At <= 11 pt, SFNS.ttf's opsz
    // clamps at 17 and FreeType native advances run ~0.022 pt/glyph narrower
    // than macOS 27.3 CoreText on multi-word captions, so add +0.022 pt.
    function trackingFor(size, text) {
        if (text !== undefined ? hasArabicScript(text) : isRtl)
            return 0;
        const s = Number(size) > 0 ? Number(size) : 13;
        if (s <= 11) return 0.022;
        if (s <= 18) return 0;
        return (-0.0223 + 0.185 * Math.exp(-0.1745 * s)) * s;
    }

    // Variable font axes: optical size + per-mode grade. Regular (weight <= 400)
    // uses GRAD=560 in Dark and GRAD=465 in Light to match macOS CoreText stem
    // density with 0 px advance change; Medium/Bold (weight >= 500) uses a
    // gentler grade (450 Dark / 400 Light) so medium labels don't double-boost.
    function axesFor(size, darkOverride, weight) {
        const isDark = darkOverride !== undefined ? Boolean(darkOverride) : dark;
        const o = Math.max(8, Math.round(Number(size) > 0 ? Number(size) : 13));
        const w = weight !== undefined ? Number(weight) : 400;
        const grad = w >= 500 ? (isDark ? 450 : 400) : (isDark ? 560 : 465);
        return ({ "opsz": o, "GRAD": grad });
    }

    // Resolves a wallpaper setting to a #rrggbb tint color: solid "#rrggbb"
    // passes through directly, an image-derived cachedColor from C++ passes
    // through when valid, and unreadable/uncomputed images return "" so
    // tintGround() stays on the exact neutral ground.
    function wallpaperColorFor(spec, cachedColor) {
        const s = String(spec || "").trim();
        if (/^#[0-9a-fA-F]{6}$/.test(s)) return s.toLowerCase();
        const c = String(cachedColor || "").trim();
        if (/^#[0-9a-fA-F]{6}$/.test(c)) return c.toLowerCase();
        return "";
    }

    // Subtly tints a neutral Dark window/strip/card ground toward wallpaperColor
    // when "Tint window background with wallpaper color" is on. Returns the exact
    // neutral base unchanged when off, in Light mode, under Reduce Transparency /
    // Increase Contrast, or when wallpaperColor is empty/unreadable.
    function tintGround(base, strength, darkOverride) {
        const isDark = darkOverride !== undefined ? Boolean(darkOverride) : dark;
        const c = Qt.color(base);
        if (!isDark || !wallpaperTint || reduceTransparency || increaseContrast)
            return c;
        const wc = String(wallpaperColor || "").trim();
        if (!/^#[0-9a-fA-F]{6}$/.test(wc))
            return c;
        const k = Math.max(0, Math.min(0.12, strength !== undefined ? Number(strength) : 0.022));
        const w = Qt.color(wc);
        return Qt.rgba(
            c.r + (w.r - c.r) * k,
            c.g + (w.g - c.g) * k,
            c.b + (w.b - c.b) * k,
            c.a
        );
    }

${staticProps}

    readonly property QtObject lightColors: ${object(modeTree(r.modes.light), 1)}

    readonly property QtObject darkColors: ${object(modeTree(r.modes.dark), 1)}
}
`;
}

export const scrollTrackQml = `// ${HEADER}
import QtQuick
import Ambrosia

// Shared macOS 27.3 vertical scrollbar (always-visible 11 pt legacy track +
// capsule thumb when Theme.scrollBars === "always", or 6 pt auto-hiding overlay
// thumb in "auto" / "whenScrolling"). Works with any Flickable or manual position/size.
Item {
    id: bar

    property Flickable flickable: null
    property real position: flickable ? flickable.visibleArea.yPosition : 0
    property real size: flickable ? flickable.visibleArea.heightRatio : 1
    property bool active: flickable ? (flickable.moving || dragArea.containsMouse || dragArea.pressed) : false
    property string surface: "content" // "content" | "sidebar"
    property real topPad: 4
    property real bottomPad: 4
    property real rightPad: 3
    property bool forceVisible: false

    readonly property bool alwaysVisible: Theme.scrollBars === "always"
    readonly property bool scrollable: forceVisible || (size > 0 && size < 0.999)
    readonly property real clampedSize: Math.max(0.05, Math.min(1, size > 0 ? size : 1))
    readonly property real clampedPos: Math.max(0, Math.min(1 - clampedSize, position))
    readonly property color trackColor: surface === "sidebar"
        ? (Theme.dark ? "#3f3937" : "#dfdedd")
        : (Theme.dark ? "#32312f" : "#f5f5f5")
    readonly property color thumbColor: surface === "sidebar"
        ? (Theme.dark ? "#686360" : "#afafae")
        : (Theme.dark ? "#aaa9a9" : "#858585")

    visible: scrollable
    anchors.top: parent ? parent.top : undefined
    anchors.bottom: parent ? parent.bottom : undefined
    anchors.right: parent ? parent.right : undefined
    width: alwaysVisible ? (11 + rightPad * 2) : (6 + rightPad * 2)
    z: 5

    Rectangle {
        id: track
        x: parent.width - width - bar.rightPad
        y: bar.topPad
        width: bar.alwaysVisible ? 11 : 6
        height: Math.max(0, parent.height - bar.topPad - bar.bottomPad)
        radius: width / 2
        color: bar.alwaysVisible ? bar.trackColor : "transparent"

        Rectangle {
            id: thumb
            width: parent.width
            readonly property real minH: bar.alwaysVisible ? 30 : 20
            height: Math.max(minH, Math.min(parent.height, bar.clampedSize * parent.height))
            y: bar.clampedSize >= 0.999 ? 0 : (bar.clampedPos / Math.max(0.0001, 1 - bar.clampedSize)) * (parent.height - height)
            radius: width / 2
            color: bar.alwaysVisible ? bar.thumbColor : (Theme.dark ? "#73ffffff" : "#59000000")
            opacity: bar.alwaysVisible ? 1 : (bar.active ? 1 : 0)
            Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
        }
    }

    MouseArea {
        id: dragArea
        anchors.fill: track
        hoverEnabled: true
        enabled: bar.flickable !== null && bar.scrollable
        property real pressY: 0
        property real pressContentY: 0
        onPressed: (mouse) => {
            if (!bar.flickable) return;
            if (mouse.y < thumb.y || mouse.y > thumb.y + thumb.height) {
                const avail = Math.max(1, track.height - thumb.height);
                const frac = Math.max(0, Math.min(1, (mouse.y - thumb.height / 2) / avail));
                bar.flickable.contentY = frac * Math.max(0, bar.flickable.contentHeight - bar.flickable.height);
            }
            pressY = mouse.y;
            pressContentY = bar.flickable.contentY;
        }
        onPositionChanged: (mouse) => {
            if (!pressed || !bar.flickable) return;
            const avail = Math.max(1, track.height - thumb.height);
            const maxY = Math.max(0, bar.flickable.contentHeight - bar.flickable.height);
            bar.flickable.contentY = Math.max(0, Math.min(maxY, pressContentY + ((mouse.y - pressY) / avail) * maxY));
        }
    }
}
`;

export const qmldir = "module Ambrosia\nsingleton Theme 1.0 Theme.qml\nScrollTrack 1.0 ScrollTrack.qml\nPopupButton 1.0 PopupButton.qml\nFocusTrap 1.0 FocusTrap.qml\nScrollKeeper 1.0 ScrollKeeper.qml\n";
