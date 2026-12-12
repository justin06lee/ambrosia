import QtQuick
import QtQuick.Shapes
import Ambrosia
import ActivityMonitor

// Close, minimize and zoom, as Files draws them (files/qml/TrafficLights.qml).
// Gray while the window is inactive; their glyphs show while the pointer is
// over them. Zoom fills the screen and gives the window's size back, as
// Files' does; a window that can't be resized has it grayed.
Row {
    id: lights

    required property Window window
    readonly property bool active: window.looksActive
    // A window of one size (a process's inspector) has no zoom.
    property bool zoomable: true

    spacing: Look.lightPitch - Look.lightSize

    HoverHandler { id: hover }

    Repeater {
        model: [
            { color: Theme.windowControls.close, rim: Theme.windowControls.closeRim, glyph: Theme.windowGlyphs.close, glyphColor: Theme.windowControls.closeGlyph,
              act: () => lights.window.close() },
            { color: Theme.windowControls.minimize, rim: Theme.windowControls.minimizeRim, glyph: Theme.windowGlyphs.minimize, glyphColor: Theme.windowControls.minimizeGlyph, act: () => lights.window.showMinimized() },
            { color: Theme.windowControls.zoom, rim: Theme.windowControls.zoomRim, glyph: Theme.windowGlyphs.zoom, glyphColor: Theme.windowControls.zoomGlyph,
              off: !lights.zoomable, // Full screen, as a Mac's green light; with Option, the zoom.
              act: (keys) => (keys & Qt.AltModifier) ? lights.window.toggleZoom()
                  : lights.window.visibility === Window.FullScreen ? lights.window.showNormal() : lights.window.showFullScreen() },
        ]

        Rectangle {
            id: light
            required property var modelData
            width: Look.lightSize
            height: width
            radius: width / 2
            readonly property bool lit: !modelData.off && (lights.active || hover.hovered)
            color: lit ? modelData.color : (Look.dark ? "#555551" : "#d9d9d9")
            // Half a point inside the edge: a deeper shade while lit, black when not.
            border.width: 0.5
            border.color: lit ? modelData.rim : Qt.rgba(0, 0, 0, Theme.dark ? 0.25 : 0.12)

            // macOS 27.2.1 Liquid Glass 1 pt top/bottom specular meniscus arc.
            Rectangle {
                visible: light.lit
                anchors.fill: parent
                radius: width / 2
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.64) }
                    GradientStop { position: 0.18; color: Qt.rgba(1, 1, 1, 0.0) }
                    GradientStop { position: 0.82; color: Qt.rgba(1, 1, 1, 0.0) }
                    GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.60) }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1.0
                    radius: width / 2
                    color: light.modelData.color
                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.0) }
                            GradientStop { position: 0.45; color: Qt.rgba(1, 1, 1, 0.0) }
                            GradientStop { position: 0.90; color: Qt.rgba(1, 1, 1, 0.14) }
                            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.08) }
                        }
                    }
                }
            }
            Shape {
                // The tokens' glyph, filled on the light's own box (the KWin frame draws the same).
                anchors.fill: parent
                visible: hover.hovered && !light.modelData.off
                scale: light.width / Theme.size.windowControls.diameter
                transformOrigin: Item.TopLeft
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: light.modelData.glyphColor
                    PathSvg { path: light.modelData.glyph }
                }
            }
            TapHandler { id: tap; enabled: !light.modelData.off; onTapped: light.modelData.act(tap.point.modifiers) }
        }
    }
}
