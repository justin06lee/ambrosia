import QtQuick
import Ambrosia

// macOS 27.3 Activity Monitor — Canceling Diagnostics banner sheet (ActivityMonitor-win-449x57, 449×57)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string statusText: qsTr("Canceling Diagnostics...")

    implicitWidth: 449
    implicitHeight: 57
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#242222" : "#ffffff"

    onDkChanged: cancelSpinCanvas.requestPaint()

    Canvas {
        id: cancelSpinCanvas
        x: 128
        y: 20.5
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cx = 8
            var cy = 8
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI * 2) / 8 - Math.PI / 2
                var alpha = 0.2 + 0.55 * (i / 7)
                ctx.strokeStyle = root.dk
                    ? ("rgba(255,255,255," + (alpha * 0.55).toFixed(2) + ")")
                    : ("rgba(0,0,0," + (alpha * 0.45).toFixed(2) + ")")
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.4, cy + Math.sin(a) * 3.4)
                ctx.lineTo(cx + Math.cos(a) * 6.8, cy + Math.sin(a) * 6.8)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 152
        y: 21
        text: root.statusText
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }
}
