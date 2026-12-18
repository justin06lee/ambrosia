// MailVerifyingServerSheet.qml — Mail server settings verification spinner sheet
// Reference: macOS 26 Mail_PreferencesWindow_NSViewController-dpn-C2-0G0-view-191x80 (opaque 190x80)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 190
    implicitHeight: 80
    width: implicitWidth
    height: implicitHeight

    property string message: "Verifying Server Settings"
    property bool spinning: false
    property int phase: 0

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.textColor
    }

    Canvas {
        id: spinnerCanvas
        x: 87.25
        y: 43.75
        width: 16
        height: 16

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var darkPalette = ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
            var lightPalette = ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            var pal = root.dark ? darkPalette : lightPalette
            var cx = 8.0
            var cy = 8.0
            ctx.lineWidth = 2.0
            ctx.lineCap = "round"
            for (var k = 0; k < 8; ++k) {
                var ang = -Math.PI / 2 + k * Math.PI / 4
                var idx = (k - root.phase % 8 + 8) % 8
                ctx.strokeStyle = pal[idx]
                ctx.beginPath()
                ctx.moveTo(cx + 3.6 * Math.cos(ang), cy + 3.6 * Math.sin(ang))
                ctx.lineTo(cx + 6.9 * Math.cos(ang), cy + 6.9 * Math.sin(ang))
                ctx.stroke()
            }
        }

        Connections {
            target: root
            function onDarkChanged() { spinnerCanvas.requestPaint() }
            function onPhaseChanged() { spinnerCanvas.requestPaint() }
        }
    }

    Timer {
        interval: 90
        running: root.spinning
        repeat: true
        onTriggered: root.phase = (root.phase + 1) % 8
    }
}
