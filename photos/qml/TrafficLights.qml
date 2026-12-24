import QtQuick
import QtQuick.Shapes
import Ambrosia
import Photos

// Close, minimize and zoom, as Files draws them (files/qml/TrafficLights.qml).
// Gray while the window is inactive; their glyphs show while the pointer is
// over them. Zoom fills the screen and gives the window's size back, as
// Files' does; a window that can't be resized has it grayed.
Row {
    id: lights

    required property Window window
    readonly property bool active: window.looksActive
    // A window of one size has no zoom; a utility panel has no minimize either.
    property bool minimizable: true
    property bool zoomable: true

    spacing: Look.lightPitch - Look.lightSize

    HoverHandler { id: hover }

    Repeater {
        model: [
            { label: "Close", color: Theme.windowControls.close, rim: Theme.windowControls.closeRim, glyph: Theme.windowGlyphs.close, glyphColor: Theme.windowControls.closeGlyph,
              act: () => lights.window.close() },
            { label: "Minimize", color: Theme.windowControls.minimize, rim: Theme.windowControls.minimizeRim, glyph: Theme.windowGlyphs.minimize, glyphColor: Theme.windowControls.minimizeGlyph,
              off: !lights.minimizable,
              act: () => lights.window.showMinimized() },
            { label: "Zoom", color: Theme.windowControls.zoom, rim: Theme.windowControls.zoomRim, glyph: Theme.windowGlyphs.zoom, glyphColor: Theme.windowControls.zoomGlyph,
              off: !lights.zoomable, isZoom: true, // Full screen, as a Mac's green light; with Option, the zoom.
              act: (keys) => (keys & Qt.AltModifier) ? lights.window.toggleZoom()
                  : lights.window.visibility === Window.FullScreen ? lights.window.showNormal() : lights.window.showFullScreen() },
        ]

        Rectangle {
            id: light
            required property var modelData
            Accessible.role: Accessible.Button
            Accessible.name: modelData.label
            width: Look.lightSize
            height: width
            radius: width / 2
            readonly property bool lit: !modelData.off && (lights.active || hover.hovered)
            color: lit ? modelData.color : (Look.dark ? "#52504e" : "#d9d9d9")
            border.width: lit ? 0.75 : 0.5
            border.color: lit ? modelData.rim : Qt.rgba(0, 0, 0, Look.dark ? 0.28 : 0.14)

            // macOS 26 Liquid Glass lower caustic dome glow + specular meniscus on lit orbs.
            Rectangle {
                visible: light.lit
                anchors.fill: parent
                anchors.margins: 0.5
                radius: width / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Look.dark ? "#28ffffff" : "#32ffffff" }
                    GradientStop { position: 0.28; color: "transparent" }
                    GradientStop { position: 0.68; color: "transparent" }
                    GradientStop { position: 1.0; color: Look.dark ? "#24ffffff" : "#28ffffff" }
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
                onTapped: { tileLinger.stop(); light.modelData.act(tap.point.modifiers); }
            }
        }
    }
}
