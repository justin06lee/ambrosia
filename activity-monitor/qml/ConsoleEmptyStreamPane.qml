import QtQuick
import Ambrosia

// Console Pre-Run / Empty Stream view, pixel-matched to macOS 26
// Console.app PreRunViewController.nib (480×272 pt).
Rectangle {
    id: root

    implicitWidth: 480
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal startStreamingClicked()

    readonly property color headingInk: Theme.dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color bodyInk: Theme.dark ? "#d8d8d8" : "#2e2e2e"

    Text {
        x: 140; y: 125.5; width: 200; height: 21
        text: "No Messages"
        color: root.headingInk
        font.family: Theme.uiFont; font.pixelSize: 18; font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 80; y: 154.5; width: 320; height: 14
        text: "Streaming log messages will impact system performance."
        color: root.bodyInk
        font.family: Theme.uiFont; font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 186; y: 188.5; width: 112; height: 16
        Canvas {
            x: 0; y: 0.5; width: 14; height: 14
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                var ink = Theme.dark ? "#a8a8a8" : "#555555"
                ctx.strokeStyle = ink; ctx.lineWidth = 1.15
                ctx.beginPath()
                ctx.arc(7, 7, 5.8, 0, Math.PI * 2)
                ctx.stroke()
                ctx.fillStyle = ink
                ctx.beginPath()
                ctx.moveTo(5.6, 4.4); ctx.lineTo(10.0, 7.0); ctx.lineTo(5.6, 9.6)
                ctx.closePath(); ctx.fill()
            }
        }
        Text {
            x: 16; y: 0; height: 15
            text: "Start streaming"
            color: root.bodyInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.startStreamingClicked() }
    }
}
