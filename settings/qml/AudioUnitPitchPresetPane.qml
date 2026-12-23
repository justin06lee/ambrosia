import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    signal menuClicked()

    implicitWidth: 347
    implicitHeight: 122
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color iconInk: root.dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color chevInk: root.dark ? "#c2c1c1" : "#474747"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Compact ellipsis-in-circle + double-chevron AU quality menu trigger
    Canvas {
        x: 303; y: 14; width: 20; height: 12
        property color ringInk: root.iconInk
        property color arrInk: root.chevInk
        onRingInkChanged: requestPaint()
        onArrInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            // 9pt circle at (5.5, 6.0)
            ctx.strokeStyle = ringInk
            ctx.lineWidth = 0.8
            ctx.beginPath()
            ctx.arc(5.5, 6.0, 4.1, 0, Math.PI * 2)
            ctx.stroke()

            ctx.fillStyle = ringInk
            var dots = [3.5, 5.5, 7.5]
            for (var i = 0; i < dots.length; i++) {
                ctx.beginPath()
                ctx.arc(dots[i], 6.0, 0.55, 0, Math.PI * 2)
                ctx.fill()
            }

            // Double chevron at x=15.5
            ctx.strokeStyle = arrInk
            ctx.lineWidth = 1.25
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(13.5, 4.3); ctx.lineTo(15.5, 2.3); ctx.lineTo(17.5, 4.3)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(13.5, 7.7); ctx.lineTo(15.5, 9.7); ctx.lineTo(17.5, 7.7)
            ctx.stroke()
        }
        MouseArea { anchors.fill: parent; onClicked: root.menuClicked() }
    }
}
