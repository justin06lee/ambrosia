// macOS 27.3 VoiceOver Utility Braille Bluetooth Loading pane (VoiceOver Utility_Main_BrailleLoading-view-450x300).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#282828" : "#f0f0f0"

    property bool dark: Theme.dark
    property string statusText: "Loading Bluetooth device..."
    property bool spinning: false
    property int phase: 0

    Timer {
        interval: 85
        repeat: true
        running: root.spinning
        onTriggered: {
            root.phase = (root.phase + 1) % 8
            spinnerCanvas.requestPaint()
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 108
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fdfdfd" : "#161616"
        renderType: Text.NativeRendering
    }

    // 16x16 8-spoke NSProgressIndicator centered at (225, 150)
    Canvas {
        id: spinnerCanvas
        x: 216
        y: 141
        width: 18
        height: 18
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var darkPalette = [
                "#464646", "#080808", "#111111", "#1a1a1a",
                "#232323", "#2c2c2c", "#353535", "#3d3d3d"
            ]
            var lightPalette = [
                "#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5",
                "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"
            ]
            var pal = root.dark ? darkPalette : lightPalette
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
}
