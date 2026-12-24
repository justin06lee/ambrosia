import QtQuick
import QtQuick.Shapes
import Ambrosia
import Settings

// Close, minimize and zoom, as Files draws them (files/qml/TrafficLights.qml).
// Gray while the window is inactive; their glyphs show while the pointer is
// over them. Settings keeps its width, so zoom fills the screen's height
// (App.zoom) and shows plus, as System Settings' does; `zoomable: false`
// grays it out, `closable: false` close (under a sheet).
Row {
    id: lights

    required property Window window
    readonly property bool active: window.looksActive
    property bool zoomable: true
    property bool closable: true

    spacing: Look.lightPitch - Look.lightSize

    HoverHandler { id: hover }

    Repeater {
        model: [
            { label: "Close", color: Theme.windowControls.close, rim: Theme.windowControls.closeRim, glyph: Theme.windowGlyphs.close, glyphColor: Theme.windowControls.closeGlyph, off: !lights.closable,
              act: () => lights.window.close() },
            { label: "Minimize", color: Theme.windowControls.minimize, rim: Theme.windowControls.minimizeRim, glyph: Theme.windowGlyphs.minimize, glyphColor: Theme.windowControls.minimizeGlyph, act: () => lights.window.showMinimized() },
            { label: "Zoom", color: Theme.windowControls.zoom, rim: Theme.windowControls.zoomRim, glyphColor: Theme.windowControls.zoomGlyph, glyph: Theme.windowGlyphs.plus, off: !lights.zoomable, isZoom: true,
              act: () => App.zoom(lights.window) },
        ]

        Rectangle {
            id: light
            required property var modelData
            width: Look.lightSize
            height: width
            radius: width / 2
            readonly property bool lit: !modelData.off && (lights.active || hover.hovered)
            color: lit ? modelData.color : Look.lightInactive
            border.width: lit ? 0.75 : 0.5
            border.color: lit ? modelData.rim : Qt.rgba(0, 0, 0, Theme.dark ? 0.28 : 0.14)
            Accessible.role: Accessible.Button
            Accessible.name: modelData.label

            // Liquid Glass lower caustic dome glow + top/bottom specular meniscus (macOS 26).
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
                visible: (hover.hovered || (Theme.differentiateWithoutColor && lights.active)) && !light.modelData.off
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
                enabled: !light.modelData.off && light.modelData.isZoom === true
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
                enabled: !light.modelData.off
                onPressedChanged: if (pressed) tileLinger.stop()
                onTapped: { tileLinger.stop(); light.modelData.act(); }
            }
        }
    }
}
