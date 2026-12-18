// macOS 26 First Login Optimization centered spinner pane (FirstLoginOptimizationView-view-450x250).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 250
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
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

    // 32x32 macOS 26 8-spoke NSProgressIndicator centered at (225, 125)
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
                ? ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
                : ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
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
