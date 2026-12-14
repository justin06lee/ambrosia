import QtQuick
import QtQuick.Shapes
import Ambrosia
import Music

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
              act: () => lights.window.visibility === Window.FullScreen ? lights.window.showNormal() : lights.window.showFullScreen() },
        ]
        Rectangle {
            id: light
            required property var modelData
            width: Look.lightSize
            height: width
            radius: width / 2
            readonly property bool lit: lights.active || hover.hovered
            color: lit ? modelData.color : (Look.dark ? "#555551" : "#d9d9d9")
            border.width: lit ? 0.5 : 0
            border.color: lit ? modelData.rim : "transparent"

            Shape {
                anchors.fill: parent
                visible: hover.hovered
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
