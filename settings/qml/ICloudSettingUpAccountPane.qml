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
            ctx.reset()
            var cols = root.dark
                ? ["#6d6c6c", "#2d2c2c", "#373636", "#414040", "#4b4949", "#545454", "#5c5c5c", "#656464"]
                : ["#c5c5c5", "#f9f9f9", "#f1f1f1", "#eaeaea", "#e3e3e3", "#dbdbdb", "#d4d4d4", "#cdcdcd"]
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
        color: root.dark ? "#e5e5e5" : "#2c2c2c"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }
}
