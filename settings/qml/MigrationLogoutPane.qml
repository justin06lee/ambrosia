import QtQuick
import Ambrosia

// Migration Assistant Fast User Switching logout pane, pixel-matched to macOS 26
// Migration Assistant.app FUS Logout Pane.nib (242×186 pt).
Rectangle {
    id: root

    implicitWidth: 242
    implicitHeight: 186
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string statusText: "Waiting for users to log out…"

    readonly property color boxBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"

    // Active users list box (0,5 242×135)
    Rectangle {
        x: 0; y: 5; width: 242; height: 135
        color: root.boxBg; border.width: 1; border.color: root.boxBorder
    }

    // 8-spoke progress spinner (0,150 16×16)
    Canvas {
        x: 0; y: 150; width: 16; height: 16
        onPaint: {
            var ctx = getContext("2d"); ctx.reset()
            ctx.translate(8, 8); ctx.lineWidth = 1.6; ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                ctx.save(); ctx.rotate(i * Math.PI / 4)
                var a = 0.25 + 0.55 * (i / 7.0)
                ctx.strokeStyle = Theme.dark ? ("rgba(220,220,220," + a + ")") : ("rgba(60,60,60," + a + ")")
                ctx.beginPath(); ctx.moveTo(0, -3.5); ctx.lineTo(0, -6.8); ctx.stroke()
                ctx.restore()
            }
        }
    }

    Text {
        x: 22; y: 148; width: 220; height: 16
        text: root.statusText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
}
