// macOS 26 Printer Queue Creation Progress bar (PKQueueCreation-view-415x55).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 415
    implicitHeight: 55
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string statusText: "Progress"
    property bool spinning: false
    property int phase: 0
    signal cancelClicked()

    Timer {
        interval: 85
        repeat: true
        running: root.spinning
        onTriggered: {
            root.phase = (root.phase + 1) % 8
            spinnerCanvas.requestPaint()
        }
    }

    // 16x16 8-spoke NSProgressIndicator at x=20..36, y=20..36
    Canvas {
        id: spinnerCanvas
        x: 19
        y: 19
        width: 18
        height: 18
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var darkPal = ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
            var lightPal = ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            var pal = root.dark ? darkPal : lightPal
            ctx.lineWidth = 2.0
            ctx.lineCap = "round"
            var cx = 9.0
            var cy = 9.0
            for (var k = 0; k < 8; k++) {
                var ang = -Math.PI / 2 + k * Math.PI / 4
                var idx = (k - root.phase + 8) % 8
                ctx.strokeStyle = pal[idx]
                ctx.beginPath()
                ctx.moveTo(cx + 4.0 * Math.cos(ang), cy + 4.0 * Math.sin(ang))
                ctx.lineTo(cx + 7.0 * Math.cos(ang), cy + 7.0 * Math.sin(ang))
                ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { spinnerCanvas.requestPaint() }
        }
    }

    Text {
        x: 44
        y: 20
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Circular stop button at x=379.5..391.5, y=21.5..33.5 (12x12)
    Canvas {
        id: stopCanvas
        x: 378
        y: 20
        width: 15
        height: 15
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cx = 7.5
            var cy = 7.5
            ctx.fillStyle = stopMa.pressed
                ? (root.dark ? "#b4b4b4" : "#5e5e5e")
                : (root.dark ? "#9a9a9a" : "#7b7b7b")
            ctx.beginPath()
            ctx.arc(cx, cy, 6.0, 0, Math.PI * 2)
            ctx.fill()

            ctx.strokeStyle = root.dark ? "#1e1e1e" : "#f6f6f6"
            ctx.lineWidth = 1.5
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(cx - 2.3, cy - 2.3)
            ctx.lineTo(cx + 2.3, cy + 2.3)
            ctx.moveTo(cx + 2.3, cy - 2.3)
            ctx.lineTo(cx - 2.3, cy + 2.3)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { stopCanvas.requestPaint() }
        }
        MouseArea {
            id: stopMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressedChanged: stopCanvas.requestPaint()
            onClicked: root.cancelClicked()
        }
    }
}
