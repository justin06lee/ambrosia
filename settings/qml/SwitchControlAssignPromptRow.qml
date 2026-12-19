import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 386
    implicitHeight: 57
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string promptText: "Press your switch now..."
    property bool spinning: false
    property int phase: 0

    onDkChanged: spinnerCanvas.requestPaint()
    onPhaseChanged: spinnerCanvas.requestPaint()

    Timer {
        interval: 90
        running: root.spinning
        repeat: true
        onTriggered: root.phase = (root.phase + 1) % 8
    }

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 108
        y: 20
        text: root.promptText
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.QtRendering
    }

    Canvas {
        id: spinnerCanvas
        x: 265.5
        y: 20
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var dkColors = [
                "#5c5c5c", "#252525", "#2d2d2d", "#353535",
                "#3d3d3d", "#454545", "#4d4d4d", "#545454"
            ]
            var ltColors = [
                "#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd",
                "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"
            ]
            var palette = root.dk ? dkColors : ltColors
            ctx.lineCap = "round"
            ctx.lineWidth = 1.9
            var cx = 7.75
            var cy = 7.75
            for (var k = 0; k < 8; k++) {
                var ang = (k * 45 - 90) * Math.PI / 180
                var ci = (k - root.phase + 8) % 8
                ctx.strokeStyle = palette[ci]
                ctx.beginPath()
                ctx.moveTo(cx + 3.6 * Math.cos(ang), cy + 3.6 * Math.sin(ang))
                ctx.lineTo(cx + 6.7 * Math.cos(ang), cy + 6.7 * Math.sin(ang))
                ctx.stroke()
            }
        }
    }
}
