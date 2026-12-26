import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia
import org.ambrosia.glass
import "icons.js" as Icons

// A glass surface, the recipe of preview/glass.css: the material's tint over
// what the compositor shows through it (a GlassPane tells Ambrosia's KWin
// effect where it is and of which material; under KWin's own blur the window
// lists this item as a blur region instead), light
// caught along its top edge, a specular ring lit from the top left, a
// hairline edge outside, and an elevation's shadow cast around it but not
// under it, so the glass is only as dark as its tint.
Item {
    id: glass

    // One of the design's materials by name (thin, regular, thick, clear):
    // its tint here, and how the compositor blurs and saturates behind it.
    property string material: "regular"
    property color tint: Theme.color.material[material].tint
    property real radius: Theme.radius.popover
    // One of Theme.color.shadow's elevations, or null for none.
    property QtObject shadow: null
    // A lit rim all the way round (the Dock's) instead of along the top.
    property bool ring: false
    // True for KWin-internal windows (like ⌘Tab) whose BlurBehind tells
    // Ambrosia's glass effect to draw the material whole without a Wayland GlassPane.
    property bool compositorWhole: false

    readonly property bool reducedTransparency: Theme.reduceTransparency
    readonly property bool highContrast: Theme.increaseContrast
    readonly property bool showBorders: Theme.showBorders
    readonly property real glassTintFactor: Math.max(0, Math.min(1, Theme.glassTint))
    readonly property bool nativeGlass: !reducedTransparency && (pane.whole || compositorWhole) && Theme.material[glass.material].whole

    readonly property int shadowRoom: 64
    readonly property real corner: Math.max(0, Math.min(radius, width / 2, height / 2))
    property color rimColor: Theme.color.glass.rim
    property color edgeColor: Theme.color.glass.edge
    readonly property color rim: rimColor

    // The outline, and the same inset by a pixel: between them, a 1px ring.
    readonly property string ringPath: width <= 2 || height <= 2 ? ""
        : Icons.rect(0, 0, width, height, corner) + Icons.rect(1, 1, width - 2, height - 2, Math.max(0, corner - 1))
    // 0.5pt outer hairline ring for side-weighted dark edge separation.
    readonly property string outerEdgePath: width <= 2 || height <= 2 ? ""
        : Icons.rect(-0.5, -0.5, width + 1, height + 1, corner + 0.5)
            + Icons.rect(0, 0, width, height, corner)
    // The outline's top, less the same shifted down a pixel: light along the
    // top edge that thins away round the corners (CSS inset 0 1px 0).
    readonly property string topPath: {
        const w = width, r = corner;
        if (w <= 2 * r) return "";
        return `M0 ${r}A${r} ${r} 0 0 1 ${r} 0L${w - r} 0A${r} ${r} 0 0 1 ${w} ${r}` +
            `L${w} ${r + 1}A${r} ${r} 0 0 0 ${w - r} 1L${r} 1A${r} ${r} 0 0 0 0 ${r + 1}Z`;
    }

    Item {
        id: shadows
        visible: glass.shadow !== null
        anchors.fill: parent
        anchors.margins: -glass.shadowRoom
        layer.enabled: visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskInverted: true
            maskSource: hole
            maskThresholdMin: 0.45
            maskSpreadAtMin: 0.25
        }

        Repeater {
            model: glass.shadow?.layers ?? []

            RectangularShadow {
                required property var modelData
                x: glass.shadowRoom + modelData.x
                y: glass.shadowRoom + modelData.y
                width: glass.width
                height: glass.height
                radius: glass.corner
                blur: modelData.blur
                spread: modelData.spread
                color: Qt.alpha(glass.shadow.color, modelData.opacity)
            }
        }
    }

    // The glass's outline, cut out of its shadow.
    Item {
        id: hole
        anchors.fill: shadows
        visible: false
        layer.enabled: true

        Rectangle {
            x: glass.shadowRoom - 0.5
            y: glass.shadowRoom - 0.5
            width: glass.width + 1
            height: glass.height + 1
            radius: glass.corner
        }
    }

    // A material with a law (regular, clear) is the compositor's whole
    // where its effect is new enough: by its dark name in Dark, and no tint
    // laid over it, so a strong color behind keeps its strength. An older
    // effect in a compositor still running knows regular's dark name only
    // and leaves the tint to us.
    GlassPane {
        id: pane

        anchors.fill: parent
        visible: !glass.reducedTransparency
        material: Theme.dark && Theme.material[glass.material].whole && (whole || glass.material === "regular")
            ? glass.material + "_dark" : glass.material
        radius: glass.corner
    }

    Rectangle {
        anchors.fill: parent
        radius: glass.corner
        color: {
            if (glass.reducedTransparency)
                return Theme.dark ? "#2c2b2a" : "#ececec";
            if (glass.glassTintFactor < 0.49) {
                const scale = 1 - (0.5 - glass.glassTintFactor) * 0.7;
                return Qt.alpha(glass.tint, Math.max(0.02, glass.tint.a * scale));
            }
            return glass.tint;
        }
        visible: !glass.nativeGlass
    }

    // macOS 27.3 Liquid Glass "Tinted" frost veil when Appearance ▸ Liquid Glass
    // slider is moved above default 0.5 toward Tinted (0.5..1.0); zero pixels at default 0.5.
    Rectangle {
        anchors.fill: parent
        radius: glass.corner
        visible: !glass.reducedTransparency && glass.glassTintFactor > 0.51
        readonly property real extraFrost: (glass.glassTintFactor - 0.5) * 0.56
        color: Theme.dark
            ? Qt.rgba(0.14, 0.14, 0.15, extraFrost)
            : Qt.rgba(0.96, 0.96, 0.98, extraFrost)
    }

    // Fallback rim when Ambrosia's native Liquid Glass compositor shader isn't
    // drawing the directional specular bevel itself (web, stock blur, no-blur fallback).
    // Matches macOS 27.3's vertical-only specular meniscus: subtle top/bottom glint
    // tapering cleanly to zero along the vertical sides (no white side outline).
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        visible: !glass.nativeGlass && !glass.reducedTransparency

        ShapePath {
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            fillGradient: LinearGradient {
                x1: 0; y1: 0
                x2: 0; y2: glass.height
                GradientStop { position: 0.0; color: Qt.alpha(glass.rim, Math.min(1, glass.rim.a * (Theme.dark ? 0.85 : 0.72))) }
                GradientStop { position: 0.12; color: "transparent" }
                GradientStop { position: 0.88; color: "transparent" }
                GradientStop { position: 1.0; color: glass.ring ? Qt.alpha(glass.rim, Math.min(1, glass.rim.a * (Theme.dark ? 0.65 : 0.55))) : "transparent" }
            }
            PathSvg { path: glass.ring ? glass.ringPath : glass.topPath }
        }
    }

    // Side-weighted darker outer hairline for non-compositor fallback: faint on
    // top/bottom so the specular glint stays crisp (matching Mac Dock & menus),
    // full edgeColor along vertical sides.
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        visible: !glass.nativeGlass && !glass.highContrast && !glass.showBorders && glass.width > 2 && glass.height > 2

        ShapePath {
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            fillGradient: LinearGradient {
                x1: 0; y1: 0
                x2: 0; y2: glass.height
                GradientStop { position: 0.0; color: Qt.alpha(glass.edgeColor, glass.edgeColor.a * (glass.ring ? 0.10 : 0.25)) }
                GradientStop { position: 0.14; color: glass.edgeColor }
                GradientStop { position: 0.86; color: glass.edgeColor }
                GradientStop { position: 1.0; color: Qt.alpha(glass.edgeColor, glass.edgeColor.a * (glass.ring ? 0.15 : 0.85)) }
            }
            PathSvg { path: glass.outerEdgePath }
        }
    }

    // Crisp all-around border when Accessibility ▸ Increase Contrast or Show Borders is enabled.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        radius: glass.corner + 1
        color: "transparent"
        border.width: 1
        border.color: glass.highContrast
            ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
            : (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
        visible: glass.highContrast || glass.showBorders
    }
}
