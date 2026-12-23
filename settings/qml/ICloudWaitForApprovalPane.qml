// macOS 27.3 System Settings ▸ Apple Account ▸ iCloud Wait For Approval view.
// Pixel-matched against macOS 27.3 AuthKitUI AKiCDPWaitForApprovalView.nib (630×125 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 630
    implicitHeight: 125
    width: implicitWidth
    height: implicitHeight

    property string instruction: "Go to one of your other devices signed in to iCloud to approve this Mac."
    property string statusText: "Waiting for approval…"
    property bool spinning: false

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e3e2e2" : "#212121"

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

    // 8-spoke macOS 27.3 activity indicator (x:238.5 y:69 w:16 h:16)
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
            if (!ctx) return
            ctx.reset()
            var cols = root.dark
                ? ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
                : ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            var cx = 8.0, cy = 8.0
            ctx.lineCap = "round"
            ctx.lineWidth = 1.8
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI) / 4 - Math.PI / 2
                var idx = (i - phase + 8) % 8
                ctx.strokeStyle = cols[idx]
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 4.4, cy + Math.sin(a) * 4.4)
                ctx.lineTo(cx + Math.cos(a) * 7.1, cy + Math.sin(a) * 7.1)
                ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { spinnerCanvas.requestPaint() }
        }
        Connections {
            target: Theme
            function onDarkChanged() { spinnerCanvas.requestPaint() }
        }
    }

    Text {
        x: 259.5
        y: 69
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.statusText
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
