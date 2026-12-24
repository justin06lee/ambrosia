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
    // Lit lights are glass: a ring brighter above and below (darker at
    // the sides in Light) round a fill shading top to bottom; [ring top,
    // ring sides, ring bottom, fill top, fill middle, fill bottom].
    readonly property var closeGlass: dark ? ["#f8b8ae", "#ee5a50", "#f8c0b6", "#f8655a", "#f55247", "#ef675f"]
                                           : ["#fbada7", "#e0554d", "#f6b2b0", "#fe7066", "#fa7970", "#f78f8a"]
    readonly property var zoomGlass: dark ? ["#aff58f", "#38c030", "#a5f58c", "#42c510", "#02bc00", "#52c33c"]
                                          : ["#5cc42d", "#2c7a26", "#8fcf76", "#63cf30", "#7dd459", "#9fdf85"]

    z: 2
    width: parent.width
    height: standard ? 32 : 24
    topLeftRadius: 14
    topRightRadius: 14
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
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: light.modelData.glass[0] }
                        GradientStop { position: 0.5; color: light.modelData.glass[1] }
                        GradientStop { position: 1.0; color: light.modelData.glass[2] }
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0.75
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: light.modelData.glass[3] }
                            GradientStop { position: 0.5; color: light.modelData.glass[4] }
                            GradientStop { position: 1.0; color: light.modelData.glass[5] }
                        }
                    }
                }
                // Unlit: grey glass, its ring catching light above and
                // below in Dark and darker at the sides in Light.
                Rectangle {
                    visible: !light.lit
                    anchors.fill: parent
                    radius: bar.lightSize / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: bar.dark ? "#b4b4b4" : "#eaeaee" }
                        GradientStop { position: 0.5; color: bar.dark ? "#545353" : "#c8c8cc" }
                        GradientStop { position: 1.0; color: bar.dark ? "#aeaeae" : "#e7e7eb" }
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 0.75
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: bar.dark ? "#545353" : "#f4f4f8" }
                            GradientStop { position: 0.5; color: bar.dark ? "#4b4b4b" : "#eff0f1" }
                            GradientStop { position: 1.0; color: bar.dark ? "#484747" : "#f6f7f8" }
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
