import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    implicitWidth: 450
    implicitHeight: 385
    width: implicitWidth
    height: implicitHeight

    readonly property color hudGround: root.dark ? "#282828" : "#f0f0f0"
    readonly property color emblemInk: root.dark ? "#5d5d5d" : "#b2b2b2"

    Rectangle {
        anchors.fill: parent
        color: root.hudGround
    }

    // Original Ambrosia circular user silhouette emblem (71x71 at x=189.5, y=100.5)
    Canvas {
        x: 189.5; y: 100.5; width: 71; height: 71
        property color ink: root.emblemInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cx = 35.5, cy = 35.5, r = 33.0
            ctx.save()
            // Outer ring
            ctx.strokeStyle = ink
            ctx.lineWidth = 5.0
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, Math.PI * 2)
            ctx.stroke()

            // Clip inner disc for shoulders + head
            ctx.beginPath()
            ctx.arc(cx, cy, r - 1.5, 0, Math.PI * 2)
            ctx.clip()

            ctx.fillStyle = ink
            // Head
            ctx.beginPath()
            ctx.arc(cx, 25.5, 11.2, 0, Math.PI * 2)
            ctx.fill()
            // Shoulders arc
            ctx.beginPath()
            ctx.arc(cx, 69.0, 27.5, Math.PI * 1.08, Math.PI * 1.92)
            ctx.closePath()
            ctx.fill()
            ctx.restore()
        }
    }
}
