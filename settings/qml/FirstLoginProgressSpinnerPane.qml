// macOS 27.3 First Login Optimization centered spinner pane (FirstLoginOptimizationView.nib, 450×250).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 250
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool running: false
    property int phase: 0

    Timer {
        interval: 90
        running: root.running
        repeat: true
        onTriggered: {
            root.phase = (root.phase + 1) % 8
            spinCanvas.requestPaint()
        }
    }

    // 32x32 macOS 27.3 8-spoke NSProgressIndicator centered at (225, 125)
    Canvas {
        id: spinCanvas
        x: 209
        y: 109
        width: 32
        height: 32
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cols = root.dark
                ? ["#6d6c6c", "#2d2c2c", "#373636", "#414040", "#4b4949", "#545454", "#5c5c5c", "#656464"]
                : ["#c5c5c5", "#f9f9f9", "#f1f1f1", "#eaeaea", "#e3e3e3", "#dbdbdb", "#d4d4d4", "#cdcdcd"]
            ctx.lineWidth = 3.6
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var ang = -Math.PI / 2 + i * (Math.PI / 4)
                var ci = (i - root.phase + 8) % 8
                ctx.strokeStyle = cols[ci]
                ctx.beginPath()
                ctx.moveTo(16 + Math.cos(ang) * 8.0, 16 + Math.sin(ang) * 8.0)
                ctx.lineTo(16 + Math.cos(ang) * 14.0, 16 + Math.sin(ang) * 14.0)
                ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { spinCanvas.requestPaint() }
        }
    }
}
