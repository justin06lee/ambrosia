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

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property var darkSpokes: ["#6d6c6c", "#2d2c2c", "#373636", "#414040", "#4b4949", "#545454", "#5c5c5c", "#656464"]
    readonly property var lightSpokes: ["#c5c5c5", "#f9f9f9", "#f1f1f1", "#eaeaea", "#e3e3e3", "#dbdbdb", "#d4d4d4", "#cdcdcd"]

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
        y: 39
        height: 17
        verticalAlignment: Text.AlignVCenter
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        renderType: Text.QtRendering
    }
}
