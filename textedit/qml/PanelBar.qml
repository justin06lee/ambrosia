import QtQuick
import QtQuick.Shapes
import QtQuick.Window
import Ambrosia
import TextEditor

// A utility panel's own bar, as AppKit draws one in macOS 26: 24 pt, the
// lights 10 across at 8 from the left and the top, 17 apart; the title at
// 11, dim while the panel isn't the key window; a half-point line under
// it. Close is the only light that lights unless `zoomable`. Measured from
// TextEdit's Table and Properties panels, Dark and Light, laid over ours.
Rectangle {
    id: bar

    required property var panel
    required property string title
    property bool dark: Theme.dark
    property bool zoomable: false
    // A panel with an ordinary title bar (Select Line's): 32 tall, the
    // lights and title as a document window's.
    property bool standard: false
    readonly property real lightSize: standard ? Look.lightSize : 10
    // A grab can ask for the key window's look.
    property bool forceActive: false
    readonly property bool key: (panel && panel.active) || forceActive
    // The bar sits a little lighter than the panel's own ground in Dark (standard 32 pt = #312e2d/#393837).
    property color band: dark ? (standard ? "#312e2d" : "#2c2b2a") : "#ffffff"
    property color line: dark ? (standard ? "#393837" : "#363634") : "#e8e8e8"
    // Lit lights are macOS 27.3 spherical glass orbs: crisp outer rim round
    // a vertical gradient fill + subtle top specular highlight; [rim, fill top, fill mid, fill bot].
    readonly property var closeGlass: dark ? ["#d4554c", "#fa6a5f", "#f55a50", "#ef6b63"]
                                           : ["#de463c", "#ff736a", "#fb746e", "#f78b84"]
    readonly property var zoomGlass: dark ? ["#22a732", "#38cf4d", "#27c100", "#2ec92e"]
                                          : ["#25ad36", "#61d84e", "#55cc41", "#71d243"]

    z: 2
    width: parent.width
    height: standard ? 32 : 24
    topLeftRadius: standard ? 16 : 14
    topRightRadius: standard ? 16 : 14
    color: band

    DragHandler {
        target: null
        onActiveChanged: if (active) bar.panel.startSystemMove()
    }

    Row {
        x: bar.standard ? Look.lightsX : 8
        y: bar.standard ? Look.lightsY : 8
        spacing: bar.standard ? Look.lightPitch - Look.lightSize : 7
        HoverHandler { id: hover }
        Repeater {
            model: [
                { label: "Close", glass: bar.closeGlass, glyph: Theme.windowGlyphs.close, glyphColor: Theme.windowControls.closeGlyph, on: true },
                { label: "Minimize", glass: bar.closeGlass, glyph: Theme.windowGlyphs.minimize, glyphColor: Theme.windowControls.minimizeGlyph, on: false },
                { label: "Zoom", glass: bar.zoomGlass, glyph: Theme.windowGlyphs.zoom, glyphColor: Theme.windowControls.zoomGlyph, on: bar.zoomable }
            ]
            Item {
                id: light
                required property var modelData
                required property int index
                readonly property bool lit: modelData.on && (bar.key || hover.hovered)
                width: bar.lightSize
                height: bar.lightSize
                Accessible.role: Accessible.Button
                Accessible.name: modelData.label

                Rectangle {
                    visible: light.lit
                    anchors.fill: parent
                    radius: bar.lightSize / 2
                    color: light.modelData.glass[0]
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0.75
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: light.modelData.glass[1] }
                            GradientStop { position: 0.55; color: light.modelData.glass[2] }
                            GradientStop { position: 1.0; color: light.modelData.glass[3] }
                        }
                    }
                    Rectangle {
                        x: bar.lightSize * 0.18
                        y: bar.lightSize * 0.115
                        width: bar.lightSize * 0.64
                        height: Math.max(1.8, bar.lightSize * 0.2)
                        radius: height / 2
                        color: bar.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(1, 1, 1, 0.16)
                    }
                }
                // Unlit / disabled orb matching macOS 27.3 Settings & utility panels.
                Rectangle {
                    visible: !light.lit
                    anchors.fill: parent
                    radius: bar.lightSize / 2
                    color: bar.dark ? "#575655" : "#f0f0f2"
                    border.width: bar.dark ? 0.5 : 0.75
                    border.color: bar.dark ? "#6b6a69" : "#d4d3d7"
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0.75
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: bar.dark ? "#5c5b5a" : "#f5f5f7" }
                            GradientStop { position: 0.55; color: bar.dark ? "#555453" : "#efeff1" }
                            GradientStop { position: 1.0; color: bar.dark ? "#525150" : "#ebecef" }
                        }
                    }
                }
                Shape {
                    anchors.fill: parent
                    visible: (hover.hovered || (Theme.differentiateWithoutColor && light.lit)) && light.modelData.on
                    scale: light.width / Theme.size.windowControls.diameter
                    transformOrigin: Item.TopLeft
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeWidth: -1
                        fillColor: light.modelData.glyphColor
                        PathSvg { path: light.modelData.glyph }
                    }
                }
                // (Zoom lights on a fixed-size panel as a Mac's does, and
                // does nothing there either.)
                TapHandler { enabled: light.index === 0; onTapped: bar.panel.close() }
            }
        }
    }

    Text {
        x: bar.standard ? 84.5 : Math.round((parent.width - width) / 2)
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: bar.standard ? 0.5 : 0
        text: bar.title
        textFormat: Text.PlainText
        font.family: Theme.uiFont
        font.pixelSize: bar.standard ? 13 : 11
        font.weight: bar.standard ? 700 : 400
        font.variableAxes: ({ "opsz": bar.standard ? 13 : 11 })
        font.letterSpacing: 0
        color: bar.standard ? (bar.key ? (bar.dark ? "#a4a2a2" : "#646464") : Look.titleInactive)
            : bar.key ? (bar.dark ? "#999999" : "#4c4c4c") : (bar.dark ? "#636261" : "#b5b5b5")
        renderType: Text.NativeRendering
    }

    Rectangle {
        y: bar.height
        width: bar.width
        height: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0.5
        color: (Theme.increaseContrast || Theme.showBorders) ? (bar.dark ? "#9a9a9a" : "#444444") : bar.line
    }
}
