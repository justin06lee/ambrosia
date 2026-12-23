import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string captionText: "Label"

    implicitWidth: 301
    implicitHeight: 301
    width: implicitWidth
    height: implicitHeight

    readonly property color hudFill: "#5d5d5d"
    readonly property color glyphInk: "#f6f6f6"
    readonly property color textInk: "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.hudFill
    }

    // Original Ambrosia universal-access figure emblem (138.5x138.5 centered at 150.5, 136)
    Canvas {
        x: 75; y: 60; width: 151; height: 152
        property color ink: root.glyphInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cx = 75.5, cy = 76.0

            // Outer ring
            ctx.strokeStyle = ink
            ctx.lineWidth = 6.0
            ctx.beginPath()
            ctx.arc(cx, cy, 66.2, 0, Math.PI * 2)
            ctx.stroke()

            ctx.fillStyle = ink
            // Head
            ctx.beginPath()
            ctx.arc(cx, cy - 38.0, 9.6, 0, Math.PI * 2)
            ctx.fill()

            // Outstretched arms + torso + legs (original smooth vector silhouette)
            ctx.beginPath()
            ctx.moveTo(cx - 33.5, cy - 23.0)
            ctx.quadraticCurveTo(cx - 36.8, cy - 22.8, cx - 36.2, cy - 19.4)
            ctx.quadraticCurveTo(cx - 35.6, cy - 16.4, cx - 32.2, cy - 15.6)
            ctx.lineTo(cx - 11.2, cy - 10.2)
            ctx.quadraticCurveTo(cx - 8.8, cy - 9.2, cx - 9.2, cy - 6.0)
            ctx.lineTo(cx - 16.0, cy + 36.0)
            ctx.quadraticCurveTo(cx - 16.5, cy + 40.2, cx - 12.6, cy + 40.8)
            ctx.quadraticCurveTo(cx - 9.2, cy + 41.2, cx - 7.8, cy + 37.2)
            ctx.lineTo(cx - 1.2, cy + 13.5)
            ctx.quadraticCurveTo(cx, cy + 10.6, cx + 1.2, cy + 13.5)
            ctx.lineTo(cx + 7.8, cy + 37.2)
            ctx.quadraticCurveTo(cx + 9.2, cy + 41.2, cx + 12.6, cy + 40.8)
            ctx.quadraticCurveTo(cx + 16.5, cy + 40.2, cx + 16.0, cy + 36.0)
            ctx.lineTo(cx + 9.2, cy - 6.0)
            ctx.quadraticCurveTo(cx + 8.8, cy - 9.2, cx + 11.2, cy - 10.2)
            ctx.lineTo(cx + 32.2, cy - 15.6)
            ctx.quadraticCurveTo(cx + 35.6, cy - 16.4, cx + 36.2, cy - 19.4)
            ctx.quadraticCurveTo(cx + 36.8, cy - 22.8, cx + 33.5, cy - 23.0)
            ctx.quadraticCurveTo(cx, cy - 19.5, cx - 33.5, cy - 23.0)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 100; y: 257; width: 101; height: 24
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.captionText
        color: root.textInk
        font.family: Theme.uiFont
        font.pixelSize: 20
        renderType: Text.NativeRendering
    }
}
