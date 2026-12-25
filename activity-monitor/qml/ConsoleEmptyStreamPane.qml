import QtQuick
import Ambrosia

// Console Pre-Run / Empty Stream view, pixel-matched to macOS 27.3
// Console.app PreRunViewController.nib (480×272 pt).
Rectangle {
    id: root

    implicitWidth: 480
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark

    signal startStreamingClicked()

    readonly property color headingInk: dark ? "#d8d7d7" : "#404040"
    readonly property color bodyInk: dark ? "#e0dfdf" : "#303030"

    Text {
        x: 140; y: 125.5; width: 200; height: 21
        text: "No Messages"
        color: root.headingInk
        font.family: Theme.uiFont; font.pixelSize: 18; font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 18 })
    }

    Text {
        x: 80; y: 154.5; width: 320; height: 14
        text: "Streaming log messages will impact system performance."
        color: root.bodyInk
        font.family: Theme.uiFont; font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    Item {
        x: 186; y: 188.5; width: 112; height: 16
        Canvas {
            id: playIcon
            x: 0; y: 1; width: 14; height: 14
            property color ink: root.dark ? "#9e9e9e" : "#737373"
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = ink; ctx.lineWidth = 1.1
                ctx.beginPath()
                ctx.arc(7, 7, 5.2, 0, Math.PI * 2)
                ctx.stroke()
                ctx.fillStyle = ink
                ctx.beginPath()
                ctx.moveTo(5.7, 4.7); ctx.lineTo(9.7, 7.0); ctx.lineTo(5.7, 9.3)
                ctx.closePath(); ctx.fill()
            }
        }
        Text {
            x: 18; y: 1; height: 15
            text: "Start streaming"
            color: root.bodyInk
            font.family: Theme.uiFont; font.pixelSize: 12
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 12 })
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.startStreamingClicked() }
    }
}
