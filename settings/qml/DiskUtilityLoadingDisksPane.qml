// macOS 27.3 Disk Utility ▸ Loading Disks empty workspace view.
// Pixel-matched against macOS 27.3 SUEmptyWorkspaceViewController-view-632x381 (632×381 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 632
    implicitHeight: 381
    width: implicitWidth
    height: implicitHeight

    property string statusText: "Loading disks"
    property bool spinning: false

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Centered 8-spoke spinner (x:308 y:182.5 w:16 h:16)
    Canvas {
        id: spinCanvas
        x: 308
        y: 182.5
        width: 16
        height: 16
        property int phase: 0

        Timer {
            running: root.spinning
            interval: 85
            repeat: true
            onTriggered: {
                spinCanvas.phase = (spinCanvas.phase + 1) % 8
                spinCanvas.requestPaint()
            }
        }

        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 8, cy = 8
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI) / 4 - Math.PI / 2
                var idx = (i - phase + 8) % 8
                var alpha = 0.20 + (idx / 7.0) * 0.45
                ctx.strokeStyle = root.dark
                    ? "rgba(210,210,210," + alpha.toFixed(2) + ")"
                    : "rgba(60,60,60," + alpha.toFixed(2) + ")"
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.8, cy + Math.sin(a) * 3.8)
                ctx.lineTo(cx + Math.cos(a) * 7.2, cy + Math.sin(a) * 7.2)
                ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { spinCanvas.requestPaint() }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 207
        text: root.statusText
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }
}
