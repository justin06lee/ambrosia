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
            if (!ctx) return
            ctx.reset()
            var cols = root.dark
                ? ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
                : ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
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
