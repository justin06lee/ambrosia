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
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"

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
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var darkPalette = ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
            var lightPalette = ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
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
