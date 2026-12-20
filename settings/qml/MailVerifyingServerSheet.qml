// MailVerifyingServerSheet.qml — Mail server settings verification spinner sheet
// Reference: macOS 27.3 Golden Gate Mail.app PreferencesWindow.storyboardc NSViewController-dpn-C2-0G0 (191x80)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 191
    implicitHeight: 80
    width: implicitWidth
    height: implicitHeight

    property string message: "Verifying Server Settings"
    property bool spinning: false
    property int phase: 0

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#242424"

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
        x: 87.5
        y: 44
        width: 16
        height: 16

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var darkPalette = ["#6d6c6c", "#2f2d2d", "#363434", "#3d3b3b", "#454444", "#4d4b4b", "#565454", "#656464"]
            var lightPalette = ["#c5c5c5", "#f5f5f5", "#f0f0f0", "#eaeaea", "#e3e3e3", "#dcdcdc", "#d5d5d5", "#cdcdcd"]
            var pal = root.dark ? darkPalette : lightPalette
            var cx = 8.0
            var cy = 8.0
            ctx.lineWidth = 1.8
            ctx.lineCap = "round"
            for (var k = 0; k < 8; ++k) {
                var ang = -Math.PI / 2 + k * Math.PI / 4
                var idx = (k - root.phase % 8 + 8) % 8
                ctx.strokeStyle = pal[idx]
                ctx.beginPath()
                ctx.moveTo(cx + 4.4 * Math.cos(ang), cy + 4.4 * Math.sin(ang))
                ctx.lineTo(cx + 7.1 * Math.cos(ang), cy + 7.1 * Math.sin(ang))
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
