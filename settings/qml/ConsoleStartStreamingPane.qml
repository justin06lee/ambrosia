// ConsoleStartStreamingPane.qml — Console empty log stream prompt pane
// Nib: macOS 27.3 Console.app/PreRunViewController.nib (480×272 pt)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 272
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark

    signal startStreaming()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color mutedInk: dark ? "#dad9d9" : "#515151"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 125.5
        text: "No Messages"
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.DemiBold
        color: root.mutedInk
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 154.5
        text: "Streaming log messages will impact system performance."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.mutedInk
    }

    Item {
        x: 186; y: 188.5; width: 116; height: 16
        Canvas {
            id: playGlyph
            x: 0; y: 0.5; width: 14; height: 14
            Connections { target: root; function onDarkChanged() { playGlyph.requestPaint() } }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.mutedInk
                ctx.fillStyle = root.mutedInk
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.arc(7, 7, 5.8, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(5.6, 4.4)
                ctx.lineTo(9.8, 7.0)
                ctx.lineTo(5.6, 9.6)
                ctx.closePath()
                ctx.fill()
            }
        }
        Text {
            x: 18; y: 0
            text: "Start streaming"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.mutedInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.startStreaming() }
    }
}
