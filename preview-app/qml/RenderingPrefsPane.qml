import QtQuick
import Ambrosia

// Preview Settings 3D/Rendering preference pane, pixel-matched to macOS 27.3
// Preview's PVPreferences.nib Rendering tab (502×134 pt).
Rectangle {
    id: root

    implicitWidth: 502
    implicitHeight: 134
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string renderer: "RealityKit"
    property bool renderDoubleSided: false
    property real stereoComfort: 1.0

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color cbInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: dark ? "#4c4b4b" : "#e2e2e2"
    readonly property color checkOnTick: dark ? "#e5e5e5" : "#262626"
    readonly property color trackFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color trackActive: dark ? "#616060" : "#d0d0d0"
    readonly property color tickColor: dark ? "#616060" : "#bdbdbd"

    // Default Renderer row
    Text {
        x: 115.5; y: 24.5; width: 110.5; height: 16
        text: "Default Renderer:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 234.5; y: 20; width: 147.5; height: 24; radius: 7
        color: root.ctrlFill

        Text {
            x: 12; y: 0; width: parent.width - 30; height: 24
            text: root.renderer
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.75
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5); ctx.lineTo(6.0, 2.5); ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5); ctx.lineTo(6.0, 12.5); ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }
    }

    // Render Double-sided checkbox
    Item {
        x: 234.5; y: 52; width: 160; height: 16

        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.renderDoubleSided ? root.checkOnFill : root.checkOffFill

            Canvas {
                visible: root.renderDoubleSided
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22; y: 0.5; height: 16
            text: "Render Double-sided"
            color: root.cbInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.renderDoubleSided = !root.renderDoubleSided }
    }

    // Dynamic Stereo Comfort slider
    Text {
        x: 69.5; y: 76.5; width: 157; height: 16
        text: "Dynamic Stereo Comfort:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 234.5; y: 74; width: 247.5; height: 22

        Rectangle {
            x: 0; y: 7; width: parent.width; height: 6; radius: 3
            color: root.trackFill

            Rectangle {
                x: 0; y: 0
                width: Math.max(6, root.stereoComfort * parent.width)
                height: 6; radius: 3
                color: root.trackActive
            }
        }

        Repeater {
            model: 8
            Rectangle {
                x: 9 + index * 28.43
                y: 16
                width: 2; height: 2; radius: 1
                color: root.tickColor
            }
        }

        Rectangle {
            x: root.stereoComfort * (parent.width - width)
            y: 1; width: 22; height: 18; radius: 9
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: root.dark ? "transparent" : "#ececec"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setAt(mx) {
                var v = Math.max(0, Math.min(1, (mx - 11) / (parent.width - 22)))
                root.stereoComfort = Math.round(v * 8) / 8
            }
            onPressed: function(e) { setAt(e.x) }
            onPositionChanged: function(e) { if (pressed) setAt(e.x) }
        }
    }

    Text { x: 234.5; y: 100; width: 24; height: 14; text: "Off"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    Text { x: 261.5; y: 100; width: 28; height: 14; text: "Low"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    Text { x: 457.5; y: 100; width: 30; height: 14; text: "High"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
}
