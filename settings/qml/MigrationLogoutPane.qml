import QtQuick
import Ambrosia

// Migration Assistant Fast User Switching logout pane, pixel-matched to macOS 27.3 Golden Gate
// Migration Assistant.app FUS Logout Pane.nib (242×186 pt).
Rectangle {
    id: root

    implicitWidth: 242
    implicitHeight: 186
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string statusText: "Waiting for users to log out..."

    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3a3a3a" : "#e9e9e9"
    readonly property color labelInk: dark ? "#e5e5e5" : "#242424"

    // Active users list box (0,5 242×135)
    Rectangle {
        x: 0; y: 5; width: 242; height: 135
        color: root.boxBg; border.width: 1; border.color: root.boxBorder
    }

    // 8-spoke progress spinner (0,150 16×16)
    Canvas {
        id: fusSpinner
        x: 0; y: 150; width: 16; height: 16
        Connections { target: root; function onDarkChanged() { fusSpinner.requestPaint() } }
        onPaint: {
            var ctx = getContext("2d"); ctx.reset()
            var darkPalette = ["#6d6c6c", "#2f2d2d", "#363434", "#3d3b3b", "#454444", "#4d4b4b", "#565454", "#656464"]
            var lightPalette = ["#c5c5c5", "#f5f5f5", "#f0f0f0", "#eaeaea", "#e3e3e3", "#dcdcdc", "#d5d5d5", "#cdcdcd"]
            var pal = root.dark ? darkPalette : lightPalette
            ctx.lineWidth = 1.8; ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = -Math.PI / 2 + i * Math.PI / 4
                ctx.strokeStyle = pal[i]
                ctx.beginPath()
                ctx.moveTo(8.0 + 4.4 * Math.cos(a), 8.0 + 4.4 * Math.sin(a))
                ctx.lineTo(8.0 + 7.1 * Math.cos(a), 8.0 + 7.1 * Math.sin(a))
                ctx.stroke()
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
