import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 386
    implicitHeight: 57
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string promptText: "Press your switch now..."
    property bool spinning: false
    property int phase: 0

    onDarkChanged: spinnerCanvas.requestPaint()
    onPhaseChanged: spinnerCanvas.requestPaint()

    Timer {
        interval: 90
        running: root.spinning
        repeat: true
        onTriggered: root.phase = (root.phase + 1) % 8
    }

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 108
        y: 20
        text: root.promptText
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Canvas {
        id: spinnerCanvas
        x: 265.5
        y: 20
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var dkColors = [
                "#605f5f", "#2b2929", "#333131", "#3b3939",
                "#434141", "#4b4949", "#525050", "#595757"
            ]
            var ltColors = [
                "#b9b9b9", "#f0f0f0", "#e7e7e7", "#dfdfdf",
                "#d6d6d6", "#cecece", "#c6c6c6", "#bfbfbf"
            ]
            var palette = root.dark ? dkColors : ltColors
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
