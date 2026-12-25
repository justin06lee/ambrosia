// macOS 27.3 Golden Gate Console.app ArchiveViewController.nib Analyzing archive status bar (140x55).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 140
    implicitHeight: 55
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string statusText: "Analyzing archive"
    property bool active: true
    property int frame: 0

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 27
        y: 21
        text: root.statusText
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }

    // 8-spoke small activity spinner (128..140, y=21.5..33.5 -> center 134, 27.5)
    Canvas {
        id: spinCanvas
        x: 126
        y: 19.5
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cx = 8, cy = 8
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI / 4) - Math.PI / 2
                var idx = (i - root.frame + 8) % 8
                var alpha = 0.14 + 0.32 * (1.0 - idx / 7.0)
                ctx.strokeStyle = root.dk
                    ? ("rgba(255,255,255," + alpha.toFixed(2) + ")")
                    : ("rgba(0,0,0," + alpha.toFixed(2) + ")")
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 2.7, cy + Math.sin(a) * 2.7)
                ctx.lineTo(cx + Math.cos(a) * 5.4, cy + Math.sin(a) * 5.4)
                ctx.stroke()
            }
        }
    }

    onDkChanged: spinCanvas.requestPaint()
    onFrameChanged: spinCanvas.requestPaint()
}
