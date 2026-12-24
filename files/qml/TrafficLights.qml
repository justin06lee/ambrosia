import QtQuick
import QtQuick.Shapes
import Ambrosia
import Files

// Close, minimize and zoom, Finder's size and spacing. Gray while the
// window is inactive; their glyphs show while the pointer is over them.
Row {
    id: lights

    required property var window
    property bool zoomEnabled: true
    readonly property bool active: window.looksActive

    spacing: Finder.lightPitch - Finder.lightSize

    HoverHandler { id: hover }

    Repeater {
        model: [
            { label: "Close", color: Theme.windowControls.close, rim: Theme.windowControls.closeRim, glyph: Theme.windowGlyphs.close, glyphColor: Theme.windowControls.closeGlyph, disabled: false, act: () => lights.window.shut ? lights.window.shut() : lights.window.close() },
            { label: "Minimize", color: Theme.windowControls.minimize, rim: Theme.windowControls.minimizeRim, glyph: Theme.windowGlyphs.minimize, glyphColor: Theme.windowControls.minimizeGlyph, disabled: false, act: () => lights.window.showMinimized() },
            { label: "Zoom", color: Theme.windowControls.zoom, rim: Theme.windowControls.zoomRim, glyph: Theme.windowGlyphs.zoom, glyphColor: Theme.windowControls.zoomGlyph, disabled: !lights.zoomEnabled, isZoom: true,
              // Full screen, as a Mac's green light; with Option, the zoom.
              act: (keys) => (keys & Qt.AltModifier) ? (lights.window.visibility === Window.Maximized ? lights.window.showNormal() : lights.window.showMaximized())
                  : lights.window.visibility === Window.FullScreen ? lights.window.showNormal() : lights.window.showFullScreen() },
        ]

        Rectangle {
            id: light
            required property var modelData
            Accessible.role: Accessible.Button
            Accessible.name: modelData.label
            width: Finder.lightSize
            height: width
            radius: width / 2
            readonly property bool usable: !modelData.disabled
            readonly property bool lit: usable && (lights.active || hover.hovered)
            color: lit ? modelData.color : (usable ? Finder.lightInactive : (Theme.dark ? "#52504d" : "#f1f2f3"))
            border.width: 0.75
            border.color: lit ? modelData.rim : (Theme.dark ? "#62605d" : "#d0d1d2")

            // Liquid Glass lower caustic dome glow + top/bottom specular meniscus (macOS 27).
            Rectangle {
                visible: light.lit
                anchors.fill: parent
                anchors.margins: 0.75
                radius: width / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, Theme.dark ? 0.24 : 0.30) }
                    GradientStop { position: 0.32; color: Qt.rgba(1, 1, 1, 0.0) }
                    GradientStop { position: 0.68; color: Qt.rgba(1, 1, 1, 0.0) }
                    GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, Theme.dark ? 0.14 : 0.34) }
                }
            }

            Shape {
                // The tokens' glyph, filled on the light's own box (the KWin frame draws the same).
                anchors.fill: parent
                visible: light.usable && (hover.hovered || (Theme.differentiateWithoutColor && lights.active))
                scale: light.width / Theme.size.windowControls.diameter
                transformOrigin: Item.TopLeft
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: light.modelData.glyphColor
                    PathSvg { path: light.modelData.glyph }
                }
            }
            HoverHandler {
                id: lightHover
                enabled: light.usable && light.modelData.isZoom === true
                onHoveredChanged: {
                    if (hovered && lights.active) tileLinger.restart();
                    else tileLinger.stop();
                }
            }
            Timer {
                id: tileLinger
                interval: 450
                onTriggered: {
                    if (!lightHover.hovered || tap.pressed || !lights.active) return;
                    const pt = light.mapToItem(null, light.width / 2, light.height + 6);
                    App.offerWindowMenu(Math.round(pt.x), Math.round(pt.y));
                }
            }
            TapHandler {
                id: tap
                enabled: light.usable
                onPressedChanged: if (pressed) tileLinger.stop()
                onTapped: { tileLinger.stop(); light.modelData.act(tap.point.modifiers); }
            }
        }
    }
}
