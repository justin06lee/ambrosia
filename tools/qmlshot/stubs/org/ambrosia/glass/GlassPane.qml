import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Ambrosia

// Stand-in for org.ambrosia.glass's GlassPane (glass/qml) inside qmlshot:
// when a sheet provides a screen shotBackdrop, simulates KWin's onscreen.frag
// regular/regular_dark Liquid Glass optical law per channel (additive light lift
// preserving yellow hue in Light; neutral amber in Dark; vertical-only specular
// top/bottom glint and side-weighted dark outer hairline, zero white side outline).
// When no shotBackdrop exists, leaves whole=false so Glass.qml's readable
// non-compositor fallback tint is exercised directly.
Item {
    id: pane

    property string material: "regular"
    property real radius: 0
    readonly property Item backdrop: typeof QsWindow !== "undefined" ? (QsWindow.window?.screen?.shotBackdrop ?? null) : null
    readonly property bool isRegular: material === "regular" || material === "regular_dark"
    readonly property bool isDark: material === "regular_dark" || (material === "regular" && Theme.dark)
    readonly property bool available: backdrop !== null && isRegular
    readonly property bool whole: backdrop !== null && isRegular
    readonly property real corner: Math.max(0, Math.min(pane.radius, width / 2, height / 2))

    function rectPath(x, y, w, h, r) {
        const cr = Math.max(0, Math.min(r, w / 2, h / 2));
        return `M${x + cr} ${y}H${x + w - cr}A${cr} ${cr} 0 0 1 ${x + w} ${y + cr}`
            + `V${y + h - cr}A${cr} ${cr} 0 0 1 ${x + w - cr} ${y + h}`
            + `H${x + cr}A${cr} ${cr} 0 0 1 ${x} ${y + h - cr}`
            + `V${y + cr}A${cr} ${cr} 0 0 1 ${x + cr} ${y}Z`;
    }

    // 1px inset ring for vertical-only specular meniscus (matches onscreen.frag out2.y^2).
    readonly property string innerRingPath: width <= 2 || height <= 2 ? ""
        : rectPath(0, 0, width, height, corner)
            + rectPath(1, 1, width - 2, height - 2, Math.max(0, corner - 1))
    // 0.5pt outer hairline ring (faint on top, crisp darker hairline on vertical sides & bottom).
    readonly property string outerEdgePath: width <= 2 || height <= 2 ? ""
        : rectPath(-0.5, -0.5, width + 1, height + 1, corner + 0.5)
            + rectPath(0, 0, width, height, corner)

    // Sample the screen backdrop directly behind this pane and apply the
    // macOS 27.3 regular Liquid Glass optical transform.
    property rect sampleRect: Qt.rect(0, 0, width, height)
    function updateSample() {
        if (!whole || !backdrop || width <= 0 || height <= 0) return;
        const pt = pane.mapToItem(backdrop, 0, 0);
        sampleRect = Qt.rect(pt.x, pt.y, width, height);
    }
    onXChanged: updateSample()
    onYChanged: updateSample()
    onWidthChanged: updateSample()
    onHeightChanged: updateSample()
    onVisibleChanged: if (visible) updateSample()
    Component.onCompleted: updateSample()
    Timer {
        interval: 60
        running: pane.whole && pane.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: pane.updateSample()
    }

    ShaderEffectSource {
        id: behind
        anchors.fill: parent
        visible: false
        sourceItem: pane.whole ? pane.backdrop : null
        sourceRect: pane.sampleRect
    }

    Rectangle {
        id: maskShape
        anchors.fill: parent
        radius: pane.corner
        visible: false
        layer.enabled: true
    }

    // Optical law matching onscreen.frag per channel:
    // - Light regular: additive brightness lift (+0.178), gentle contrast (-0.08),
    //   minimal saturation (+0.02) -> nectar-day matches Mac's #ffe896 yellow per channel.
    // - Dark regular: subtle contrast (+0.04) & saturation (+0.06), neutral brightness (+0.005)
    //   -> nectar-night matches Mac's #c67824 warm amber per channel without oversaturating.
    MultiEffect {
        anchors.fill: parent
        visible: pane.whole && pane.width > 0 && pane.height > 0
        source: behind
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1.0
        blurMax: 52
        brightness: pane.isDark ? 0.012 : 0.178
        contrast: pane.isDark ? 0.015 : -0.08
        saturation: pane.isDark ? 0.025 : 0.02
        maskEnabled: true
        maskSource: maskShape
    }

    // Vertical-only specular meniscus (matches onscreen.frag out2.y^2):
    // crisp top glint, gentle bottom glint, strictly transparent on vertical sides.
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        visible: pane.whole && pane.width > 2 && pane.height > 2

        ShapePath {
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            fillGradient: LinearGradient {
                x1: 0; y1: 0
                x2: 0; y2: pane.height
                GradientStop { position: 0.0; color: pane.isDark ? Qt.rgba(1, 1, 1, 0.24) : Qt.rgba(1, 1, 1, 0.34) }
                GradientStop { position: 0.08; color: "transparent" }
                GradientStop { position: 0.92; color: "transparent" }
                GradientStop { position: 1.0; color: pane.isDark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.20) }
            }
            PathSvg { path: pane.innerRingPath }
        }
    }

    // Outer darker hairline matching macOS 27.3 NSMenu & Spotlight edges:
    // faint along top edge so top specular glint stays clean, crisp darker hairline along sides/bottom.
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        visible: pane.whole && pane.width > 2 && pane.height > 2

        ShapePath {
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            fillGradient: LinearGradient {
                x1: 0; y1: 0
                x2: 0; y2: pane.height
                GradientStop { position: 0.0; color: pane.isDark ? Qt.rgba(0, 0, 0, 0.12) : Qt.rgba(0, 0, 0, 0.10) }
                GradientStop { position: 0.08; color: pane.isDark ? Qt.rgba(0, 0, 0, 0.46) : Qt.rgba(0, 0, 0, 0.34) }
                GradientStop { position: 0.92; color: pane.isDark ? Qt.rgba(0, 0, 0, 0.46) : Qt.rgba(0, 0, 0, 0.34) }
                GradientStop { position: 1.0; color: pane.isDark ? Qt.rgba(0, 0, 0, 0.40) : Qt.rgba(0, 0, 0, 0.28) }
            }
            PathSvg { path: pane.outerEdgePath }
        }
    }
}
