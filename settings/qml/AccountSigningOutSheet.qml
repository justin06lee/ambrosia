import QtQuick
import Ambrosia

// macOS 27.3 Account Signing Out Sheet — pixel-matched to Castle-view-210x95 (210x95pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string message: "Signing out..."
    property bool spinning: false
    property int phase: 0

    width: 210
    height: 95
    implicitWidth: 210
    implicitHeight: 95
    color: dark ? "#242222" : "#ffffff"

    Timer {
        interval: 90
        running: root.spinning
        repeat: true
        onTriggered: {
            root.phase = (root.phase + 1) % 8
            spinnerCanvas.requestPaint()
        }
    }

    Canvas {
        id: spinnerCanvas
        x: 41
        y: 32
        width: 32
        height: 32
        property bool isDark: root.dark
        property int curPhase: root.phase
        onIsDarkChanged: requestPaint()
        onCurPhaseChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cols = isDark
                ? ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
                : ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            ctx.lineCap = "round"
            ctx.lineWidth = 3.4
            for (var i = 0; i < 8; i++) {
                var idx = (i - curPhase + 8) % 8
                var ang = -Math.PI / 2 + i * (Math.PI / 4)
                ctx.strokeStyle = cols[idx]
                ctx.beginPath()
                ctx.moveTo(16 + Math.cos(ang) * 7.5, 16 + Math.sin(ang) * 7.5)
                ctx.lineTo(16 + Math.cos(ang) * 14.0, 16 + Math.sin(ang) * 14.0)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 81
        y: 39.5
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }
}
