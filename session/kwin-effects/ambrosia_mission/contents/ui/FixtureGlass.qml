import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import org.kde.kwin as KWin
import org.ambrosia.glass.kwin as Glass
import Ambrosia

// Glass behind a window Mission Control draws as a picture (the menu bar,
// the Dock, a banner). The compositor's glass is drawn behind windows, not
// behind pictures of them, so here each of the window's panes shows the
// wallpaper once more, blurred and saturated as the pane's material asks
// (resolving *_dark material names to their real blur, saturation, tint,
// specular rim, and outer cut-glass edge so Mission Control matches the
// live desktop in both Light and Dark).
Item {
    id: glass

    // The window whose picture lies over this, the screen's windows (the
    // wallpaper is found among them) and the screen's view.
    required property QtObject window
    required property var windows
    required property Item view

    // A material's blur in MultiEffect's terms. Its blurMax is no plain
    // multiple of the Gaussian it gives, so this is a table, measured in the
    // test VM against one hard edge (tools/blur.py), a strip a setting: the
    // Gaussian, then the blurMax that gave it. Past 128 it gives no more.
    readonly property var measured: [[0, 0], [11.6, 40], [15.0, 48], [17.9, 56], [20.7, 64], [24.5, 72], [26.2, 80], [27.4, 96], [31.7, 112], [32.5, 128]]
    function reach(gaussian) {
        for (let i = 1; i < measured.length; i++) {
            const [low, from] = measured[i - 1];
            const [high, to] = measured[i];
            if (gaussian <= high)
                return Math.round(from + (to - from) * (gaussian - low) / (high - low));
        }
        return measured[measured.length - 1][1];
    }

    function rectPath(x, y, w, h, r) {
        const cr = Math.max(0, Math.min(r, w / 2, h / 2));
        if (cr <= 0)
            return `M${x} ${y}H${x + w}V${y + h}H${x}Z`;
        return `M${x + cr} ${y}H${x + w - cr}A${cr} ${cr} 0 0 1 ${x + w} ${y + cr}`
            + `V${y + h - cr}A${cr} ${cr} 0 0 1 ${x + w - cr} ${y + h}`
            + `H${x + cr}A${cr} ${cr} 0 0 1 ${x} ${y + h - cr}`
            + `V${y + cr}A${cr} ${cr} 0 0 1 ${x + cr} ${y}Z`;
    }

    property int revision: 0
    readonly property var panes: {
        revision;
        return Glass.Panes.panesOf(window);
    }

    Connections {
        target: Glass.Panes
        function onPanesChanged() {
            glass.revision++;
        }
    }

    Repeater {
        model: glass.panes

        delegate: Item {
            id: pane

            required property var modelData
            readonly property string rawMaterial: String(modelData.material || "regular")
            readonly property bool darkMaterial: rawMaterial.endsWith("_dark")
            readonly property string baseName: darkMaterial ? rawMaterial.slice(0, -5) : rawMaterial
            readonly property QtObject material: Theme.material[baseName] ?? Theme.material.regular
            readonly property color baseTint: (Theme.color.material[baseName] ?? Theme.color.material.regular).tint
            readonly property bool whole: modelData.whole !== undefined ? Boolean(modelData.whole) : true
            readonly property real satValue: {
                const raw = (typeof modelData.saturation === "number" && Number.isFinite(modelData.saturation))
                    ? modelData.saturation
                    : (darkMaterial ? 1.38 : material.saturate);
                return Math.max(-1, Math.min(1, raw - 1));
            }
            readonly property real corner: Math.max(0, Math.min(modelData.radius, width / 2, height / 2))
            readonly property bool isRing: corner >= 8
            readonly property bool reducedTransparency: Theme.reduceTransparency
            readonly property bool highContrast: Theme.increaseContrast
            readonly property bool showBorders: Theme.showBorders
            readonly property real glassTintFactor: Math.max(0, Math.min(1, Theme.glassTint))
            readonly property color rim: Theme.color.glass.rim
            readonly property color edgeColor: Theme.color.glass.edge

            readonly property string ringPath: width <= 2 || height <= 2 ? ""
                : glass.rectPath(0, 0, width, height, corner) + glass.rectPath(1, 1, width - 2, height - 2, Math.max(0, corner - 1))
            readonly property string outerEdgePath: width <= 2 || height <= 2 ? ""
                : glass.rectPath(-0.5, -0.5, width + 1, height + 1, corner + 0.5)
                    + glass.rectPath(0, 0, width, height, corner)
            readonly property string topPath: {
                const w = width, r = corner;
                if (w <= 2 * r) return "";
                return `M0 ${r}A${r} ${r} 0 0 1 ${r} 0L${w - r} 0A${r} ${r} 0 0 1 ${w} ${r}` +
                    `L${w} ${r + 1}A${r} ${r} 0 0 0 ${w - r} 1L${r} 1A${r} ${r} 0 0 0 0 ${r + 1}Z`;
            }

            x: modelData.x
            y: modelData.y
            width: modelData.width
            height: modelData.height
            opacity: modelData.opacity

            // Masked backdrop blur + optical material veil (matches Glass.qml).
            Item {
                anchors.fill: parent
                layer.enabled: true
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: outline
                }

                Item {
                    anchors.fill: parent
                    clip: true
                    visible: !pane.reducedTransparency

                    Repeater {
                        model: glass.windows

                        delegate: Loader {
                            required property QtObject window

                            // From the pane's corner to the wallpaper's.
                            x: window.x - glass.window.x - pane.x
                            y: window.y - glass.window.y - pane.y
                            active: false
                            Component.onCompleted: active = glass.view.isBackdrop(window)
                            sourceComponent: KWin.WindowThumbnail {
                                wId: window.internalId
                                width: window.width
                                height: window.height
                                layer.enabled: true
                                layer.effect: MultiEffect {
                                    blurEnabled: true
                                    blur: 1
                                    blurMax: glass.reach(pane.material.blur)
                                    // No room round the picture for the blur
                                    // to fade into: at the screen's edge it
                                    // would let the bare wallpaper through.
                                    autoPaddingEnabled: false
                                    saturation: pane.satValue
                                }
                            }
                        }
                    }
                }

                // Optical material tint / Reduce Transparency solid backing.
                // When shell/Glass.qml uses nativeGlass (whole == true), it hides
                // its own QML tint Rectangle, relying on onscreen.frag; Mission
                // Control reproduces that tint law here over the blurred backdrop.
                Rectangle {
                    anchors.fill: parent
                    visible: pane.reducedTransparency || pane.whole
                    color: {
                        if (pane.reducedTransparency)
                            return Theme.dark ? "#2c2b2a" : "#ececec";
                        if (pane.glassTintFactor < 0.49) {
                            const scale = 1 - (0.5 - pane.glassTintFactor) * 0.7;
                            return Qt.alpha(pane.baseTint, Math.max(0.02, pane.baseTint.a * scale));
                        }
                        return pane.baseTint;
                    }
                }

                // Extra Liquid Glass "Tinted" frost veil when glassTint > 0.5.
                Rectangle {
                    anchors.fill: parent
                    visible: !pane.reducedTransparency && pane.whole && pane.glassTintFactor > 0.51
                    readonly property real extraFrost: (pane.glassTintFactor - 0.5) * 0.56
                    color: Theme.dark
                        ? Qt.rgba(0.14, 0.14, 0.15, extraFrost)
                        : Qt.rgba(0.96, 0.96, 0.98, extraFrost)
                }
            }

            Rectangle {
                id: outline
                anchors.fill: parent
                radius: pane.corner
                visible: false
                layer.enabled: true
            }

            // Vertical Liquid Glass specular rim (reproduces onscreen.frag's
            // top/bottom meniscus which Glass.qml hides under nativeGlass).
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                visible: pane.whole && !pane.reducedTransparency && pane.width > 2 && pane.height > 2

                ShapePath {
                    strokeColor: "transparent"
                    fillRule: ShapePath.OddEvenFill
                    fillGradient: LinearGradient {
                        x1: 0; y1: 0
                        x2: 0; y2: pane.height
                        GradientStop { position: 0.0; color: Qt.alpha(pane.rim, Math.min(1, pane.rim.a * (Theme.dark ? 0.85 : 0.72))) }
                        GradientStop { position: 0.12; color: "transparent" }
                        GradientStop { position: 0.88; color: "transparent" }
                        GradientStop { position: 1.0; color: pane.isRing ? Qt.alpha(pane.rim, Math.min(1, pane.rim.a * (Theme.dark ? 0.65 : 0.55))) : "transparent" }
                    }
                    PathSvg { path: pane.isRing ? pane.ringPath : pane.topPath }
                }
            }

            // Side-weighted 0.5pt outer cut-glass hairline edge (Dock & banners).
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                visible: pane.whole && !pane.reducedTransparency && !pane.highContrast && !pane.showBorders && pane.corner > 0 && pane.width > 2 && pane.height > 2

                ShapePath {
                    strokeColor: "transparent"
                    fillRule: ShapePath.OddEvenFill
                    fillGradient: LinearGradient {
                        x1: 0; y1: 0
                        x2: 0; y2: pane.height
                        GradientStop { position: 0.0; color: Qt.alpha(pane.edgeColor, pane.edgeColor.a * (pane.isRing ? 0.10 : 0.25)) }
                        GradientStop { position: 0.14; color: pane.edgeColor }
                        GradientStop { position: 0.86; color: pane.edgeColor }
                        GradientStop { position: 1.0; color: Qt.alpha(pane.edgeColor, pane.edgeColor.a * (pane.isRing ? 0.15 : 0.85)) }
                    }
                    PathSvg { path: pane.outerEdgePath }
                }
            }

            // Accessibility Increase Contrast / Show Borders 1px crisp border.
            Rectangle {
                anchors.fill: parent
                anchors.margins: -1
                radius: pane.corner + 1
                color: "transparent"
                border.width: 1
                border.color: pane.highContrast
                    ? (Theme.dark ? "#8e8d8b" : "#5c5b5a")
                    : (Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(0, 0, 0, 0.28))
                visible: pane.highContrast || pane.showBorders
            }
        }
    }
}
