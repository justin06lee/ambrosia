import QtQuick
import Ambrosia

// Mail Verifying Server Settings sheet, pixel-matched to macOS 27.3
// Mail's PreferencesWindow.storyboardc NSViewController-dpn-C2-0G0 (191×80 pt).
Rectangle {
    id: root

    implicitWidth: 191
    implicitHeight: 80
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string statusText: "Verifying Server Settings"

    Text {
        x: 0; y: 20; width: root.width; height: 16
        text: root.statusText
        color: root.dark ? "#ffffff" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Canvas {
        x: 87.5; y: 44; width: 16; height: 16
        property bool dark: root.dark
        onDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            var cx = 8, cy = 8
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI) / 4 - Math.PI / 2
                var alpha = 0.16 + 0.44 * ((8 - i) / 8)
                ctx.strokeStyle = dark
                    ? "rgba(255,255,255," + alpha.toFixed(2) + ")"
                    : "rgba(0,0,0," + alpha.toFixed(2) + ")"
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.2, cy + Math.sin(a) * 3.2)
                ctx.lineTo(cx + Math.cos(a) * 6.8, cy + Math.sin(a) * 6.8)
                ctx.stroke()
            }
        }
    }
}
