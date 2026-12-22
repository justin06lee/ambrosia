import QtQuick
import QtQuick.Shapes
import Ambrosia
import Messages

Row {
    id: lights
    required property Window window
    readonly property bool active: window.looksActive

    spacing: Look.lightPitch - Look.lightSize
    HoverHandler { id: hover }

    Repeater {
        model: [
            { color: Theme.windowControls.close, rim: Theme.windowControls.closeRim, glyph: Theme.windowGlyphs.close, glyphColor: Theme.windowControls.closeGlyph, act: () => lights.window.close() },
            { color: Theme.windowControls.minimize, rim: Theme.windowControls.minimizeRim, glyph: Theme.windowGlyphs.minimize, glyphColor: Theme.windowControls.minimizeGlyph, act: () => lights.window.showMinimized() },
            { color: Theme.windowControls.zoom, rim: Theme.windowControls.zoomRim, glyph: Theme.windowGlyphs.zoom, glyphColor: Theme.windowControls.zoomGlyph,
              act: () => lights.window.visibility === Window.Maximized ? lights.window.showNormal() : lights.window.showMaximized() },
        ]
        Rectangle {
            id: light
            required property var modelData
            width: Look.lightSize
            height: width
            radius: width / 2
            readonly property bool lit: lights.active || hover.hovered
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
                anchors.fill: parent
                visible: hover.hovered || (Theme.differentiateWithoutColor && lights.active)
                scale: light.width / Theme.size.windowControls.diameter
                transformOrigin: Item.TopLeft
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: light.modelData.glyphColor
                    PathSvg { path: light.modelData.glyph }
                }
            }
            TapHandler { onTapped: light.modelData.act() }
        }
    }
}
