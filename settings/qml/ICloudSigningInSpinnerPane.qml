import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 210
    implicitHeight: 95
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string statusText: "Signing in..."
    property bool spinning: false
    property int phase: 0

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property var darkSpokes: ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
    readonly property var lightSpokes: ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]

    onDkChanged: spinnerCanvas.requestPaint()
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

    // 32x32 8-spoke progress spinner (center 57.0, 47.75)
    Canvas {
        id: spinnerCanvas
        x: 40
        y: 31
        width: 34
        height: 34
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cx = 17.0
            var cy = 16.75
            var colors = root.dk ? root.darkSpokes : root.lightSpokes
            ctx.lineWidth = 3.5
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = -Math.PI / 2 + i * Math.PI / 4
                ctx.strokeStyle = colors[(i - root.phase + 8) % 8]
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 7.6, cy + Math.sin(a) * 7.6)
                ctx.lineTo(cx + Math.cos(a) * 14.0, cy + Math.sin(a) * 14.0)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 81.5
        y: 39.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        renderType: Text.QtRendering
    }
}
