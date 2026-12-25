import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 210
    implicitHeight: 95
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string statusText: "Signing in…"
    property bool spinning: false
    property int phase: 0

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#f5f5f5" : "#0d0d0d"
    readonly property var darkSpokes: ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
    readonly property var lightSpokes: ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]

    onDarkChanged: spinnerCanvas.requestPaint()
    onPhaseChanged: spinnerCanvas.requestPaint()

    Timer {
        interval: 90
        repeat: true
        running: root.spinning
        onTriggered: root.phase = (root.phase + 1) % 8
    }

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // 32x32 8-spoke progress spinner (x: 41, y: 32)
    Canvas {
        id: spinnerCanvas
        x: 41
        y: 32
        width: 32
        height: 32
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 16.0
            var cy = 16.0
            var colors = root.dark ? root.darkSpokes : root.lightSpokes
            ctx.lineWidth = 3.5
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = -Math.PI / 2 + i * Math.PI / 4
                ctx.strokeStyle = colors[(i - root.phase + 8) % 8]
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 8.25, cy + Math.sin(a) * 8.25)
                ctx.lineTo(cx + Math.cos(a) * 14.25, cy + Math.sin(a) * 14.25)
                ctx.stroke()
            }
        }
        Connections { target: Theme; function onDarkChanged() { spinnerCanvas.requestPaint() } }
    }

    Text {
        x: 81.5
        y: 38.5
        height: 17
        verticalAlignment: Text.AlignVCenter
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.letterSpacing: Theme.trackingFor(13)
        font.weight: Font.Medium
        color: root.labelInk
    }
}
