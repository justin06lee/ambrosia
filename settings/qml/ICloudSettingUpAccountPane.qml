// ICloudSettingUpAccountPane.qml — macOS 27.3 CoreCDP iCloud account setup determination progress view
// Nib: Setup Assistant / iCDPDeterminationView.nib (430x440)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 430
    implicitHeight: 440
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string statusText: "Setting Up Account…"
    property bool spinning: false
    property int phase: 0

    color: dark ? "#242222" : "#ffffff"

    onDarkChanged: spinnerCanvas.requestPaint()
    onPhaseChanged: spinnerCanvas.requestPaint()

    Timer {
        interval: 80
        repeat: true
        running: root.spinning
        onTriggered: root.phase = (root.phase + 1) % 8
    }

    Canvas {
        id: spinnerCanvas
        x: 207
        y: 186
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cols = root.dark
                ? ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
                : ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            var cx = 8.0
            var cy = 8.0
            ctx.lineWidth = 1.8
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = ((i + root.phase) % 8) * Math.PI / 4 - Math.PI / 2
                ctx.strokeStyle = cols[i]
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 4.4, cy + Math.sin(a) * 4.4)
                ctx.lineTo(cx + Math.cos(a) * 7.1, cy + Math.sin(a) * 7.1)
                ctx.stroke()
            }
        }
        Connections { target: Theme; function onDarkChanged() { spinnerCanvas.requestPaint() } }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 212
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.statusText
        color: root.dark ? "#e3e2e2" : "#212121"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }
}
