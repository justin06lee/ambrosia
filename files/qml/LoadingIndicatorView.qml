import QtQuick
import Ambrosia

// Finder Loading indicator pill, pixel-matched to macOS 27.3
// Finder's LoadingView.nib (103×36 pt).
Rectangle {
    id: root

    implicitWidth: 103
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#282828" : "#f0f0f0"

    property bool dark: Theme.dark
    property string message: "Loading..."

    Canvas {
        x: 10; y: 10; width: 16; height: 16
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            var cx = 8, cy = 8
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI) / 4 - Math.PI / 2
                var t = ((i + 7) % 8) / 7.0
                var alpha = 0.04 + 0.34 * t
                ctx.strokeStyle = darkMode
                    ? "rgba(255,255,255," + alpha.toFixed(2) + ")"
                    : "rgba(0,0,0," + alpha.toFixed(2) + ")"
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.2, cy + Math.sin(a) * 3.2)
                ctx.lineTo(cx + Math.cos(a) * 6.8, cy + Math.sin(a) * 6.8)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 34; y: 9.5; width: 65; height: 16
        text: root.message
        color: root.dark ? "#9c9b9b" : "#6c6c6c"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }
}
