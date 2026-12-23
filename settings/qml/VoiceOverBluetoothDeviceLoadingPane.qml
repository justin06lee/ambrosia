import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string statusText: "Loading Bluetooth device…"

    readonly property color groundColor: dark ? "#282828" : "#f0f0f0"
    readonly property color primaryInk: dark ? "#fbfbfb" : "#050505"

    implicitWidth: 450
    implicitHeight: 300

    Rectangle { anchors.fill: parent; color: root.groundColor }

    Text {
        x: 141; y: 107; width: 168; height: 16
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.primaryInk
    }

    // 8-spoke macOS 27.3 small progress spinner (217, 142, 16x16)
    Canvas {
        x: 217; y: 142; width: 16; height: 16
        property bool isDark: root.dark; onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
            ctx.lineWidth = 1.6; ctx.lineCap = "round"
            var cx = 8.0, cy = 8.0
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI) / 4.0 - Math.PI / 2.0
                var alpha = 0.14 + 0.50 * ((7 - i) / 7.0)
                ctx.strokeStyle = root.dark
                    ? ("rgba(220,220,220," + (alpha * 0.45).toFixed(2) + ")")
                    : ("rgba(40,40,40," + (alpha * 0.60).toFixed(2) + ")")
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.4, cy + Math.sin(a) * 3.4)
                ctx.lineTo(cx + Math.cos(a) * 6.8, cy + Math.sin(a) * 6.8)
                ctx.stroke()
            }
        }
    }
}
