import QtQuick
import Ambrosia

// Preview USD/3D Hydra Exporter Textures accessory bar, pixel-matched to
// macOS 27.3 Preview.app PVHydraExporterOptionsView.nib (330×40 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property string textureMode: "Uncompressed (Greater Visual Clarity)"
    readonly property var modes: [
        "Uncompressed (Greater Visual Clarity)",
        "Compressed (Smaller File Size)"
    ]

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#d4d4d4" : "#424242"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"

    implicitWidth: 330
    implicitHeight: 40

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    Text {
        x: 6; y: 12; width: 60; height: 16
        text: "Textures:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Rectangle {
        x: 71.5; y: 8; width: 250; height: 24; radius: 6
        color: popMa.pressed ? root.popPressed : root.popFill

        Text {
            x: 10; y: 0; width: parent.width - 30; height: parent.height
            text: root.textureMode
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        Canvas {
            x: parent.width - 19; y: 5; width: 11; height: 14
            property color inkCol: root.ctlInk
            onInkColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = inkCol
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 5.0); ctx.lineTo(5.5, 2.0); ctx.lineTo(8.5, 5.0)
                ctx.moveTo(2.5, 9.0); ctx.lineTo(5.5, 12.0); ctx.lineTo(8.5, 9.0)
                ctx.stroke()
            }
        }
        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.modes.indexOf(root.textureMode)
                root.textureMode = root.modes[(idx + 1) % root.modes.length]
            }
        }
    }
}
