// macOS 26 System Settings ▸ Apple Account ▸ iCloud Wait For Approval view.
// Pixel-matched against macOS 26 AKiCDPWaitForApprovalView-view-630x125 (630×125 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 630
    implicitHeight: 125
    width: implicitWidth
    height: implicitHeight

    property string instruction: "Go to one of your other devices signed in to iCloud to approve this Mac."
    property string statusText: "Waiting for approval..."
    property bool spinning: false

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 5
        text: root.instruction
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    // 8-spoke macOS activity indicator (x:238.5 y:69 w:16 h:16)
    Canvas {
        id: spinnerCanvas
        x: 238.5
        y: 69
        width: 16
        height: 16
        property int phase: 0

        Timer {
            running: root.spinning
            interval: 85
            repeat: true
            onTriggered: {
                spinnerCanvas.phase = (spinnerCanvas.phase + 1) % 8
                spinnerCanvas.requestPaint()
            }
        }

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var cx = 8, cy = 8
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI) / 4 - Math.PI / 2
                var idx = (i - phase + 8) % 8
                var alpha = 0.22 + (idx / 7.0) * 0.52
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
            function onDarkChanged() { spinnerCanvas.requestPaint() }
        }
    }

    Text {
        x: 259.5
        y: 69
        text: root.statusText
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
