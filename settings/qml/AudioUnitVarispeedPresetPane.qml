import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    signal menuClicked()

    implicitWidth: 343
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

    // 17pt ellipsis-in-circle + double-chevron AU Varispeed quality menu trigger
    Canvas {
        x: 221; y: 8.5; width: 28; height: 19
        property color ringInk: root.iconInk
        property color arrInk: root.chevInk
        onRingInkChanged: requestPaint()
        onArrInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            // 17pt circle at (9.5, 9.5)
            ctx.strokeStyle = ringInk
            ctx.lineWidth = 1.2
            ctx.beginPath()
            ctx.arc(9.5, 9.5, 7.8, 0, Math.PI * 2)
            ctx.stroke()

            ctx.fillStyle = ringInk
            var dots = [5.8, 9.5, 13.2]
            for (var i = 0; i < dots.length; i++) {
                ctx.beginPath()
                ctx.arc(dots[i], 9.5, 1.0, 0, Math.PI * 2)
                ctx.fill()
            }

            // Double chevron at x=23.0, y=9.5
            ctx.strokeStyle = arrInk
            ctx.lineWidth = 1.25
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(21.0, 7.8); ctx.lineTo(23.0, 5.8); ctx.lineTo(25.0, 7.8)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(21.0, 11.2); ctx.lineTo(23.0, 13.2); ctx.lineTo(25.0, 11.2)
            ctx.stroke()
        }
        MouseArea { anchors.fill: parent; onClicked: root.menuClicked() }
    }
}
