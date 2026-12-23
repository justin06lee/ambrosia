import QtQuick
import Ambrosia 1.0

// Keyboard Setup Assistant left-Shift adjacent key diagram matched to macOS 27.3
// KeyboardSetupAssistant.app/LeftShiftImage.nib (654x448).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    implicitWidth: 654
    implicitHeight: 448
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color keyFace: dark ? "#9c9b9b" : "#ffffff"
    readonly property color keySide: dark ? "#5b5959" : "#e5e5e5"
    readonly property color keyStroke: dark ? "#3b3939" : "#808080"
    readonly property color glyphColor: dark ? "#f0f0f0" : "#808080"
    readonly property color arrowColor: dark ? "#e0e0e0" : "#808080"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Canvas {
        anchors.fill: parent
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)

            function drawKey(x, y, w, h) {
                // 3D lower key skirt
                ctx.fillStyle = root.keySide
                ctx.strokeStyle = root.keyStroke
                ctx.lineWidth = 1.4
                ctx.beginPath()
                ctx.roundedRect(x, y + 6, w, h - 6, 9, 9)
                ctx.fill()
                ctx.stroke()

                // Keycap top face
                ctx.fillStyle = root.keyFace
                ctx.strokeStyle = root.keyStroke
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.roundedRect(x + 1, y, w - 2, h - 7, 8, 8)
                ctx.fill()
                ctx.stroke()
            }

            // Left Shift keycap + adjacent target keycap
            drawKey(200.5, 190.5, 165.0, 66.5)
            drawKey(376.5, 190.5, 77.5, 66.5)

            // Upward Shift outline glyph on Left Shift key
            ctx.strokeStyle = root.glyphColor
            ctx.lineWidth = 1.5
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(221.5, 223.5)
            ctx.lineTo(229.0, 231.0)
            ctx.lineTo(224.8, 231.0)
            ctx.lineTo(224.8, 236.2)
            ctx.lineTo(218.2, 236.2)
            ctx.lineTo(218.2, 231.0)
            ctx.lineTo(214.0, 231.0)
            ctx.closePath()
            ctx.stroke()

            // Downward indicator arrow pointing at key right of Left Shift
            ctx.fillStyle = root.arrowColor
            var cx = 415.5
            ctx.beginPath()
            ctx.roundedRect(cx - 9.5, 134.0, 19.0, 44.0, 2.5, 2.5)
            ctx.fill()
            ctx.beginPath()
            ctx.moveTo(cx - 21.5, 174.0)
            ctx.lineTo(cx + 21.5, 174.0)
            ctx.quadraticCurveTo(cx + 23.5, 174.0, cx + 21.8, 176.8)
            ctx.lineTo(cx + 2.2, 203.2)
            ctx.quadraticCurveTo(cx, 206.0, cx - 2.2, 203.2)
            ctx.lineTo(cx - 21.8, 176.8)
            ctx.quadraticCurveTo(cx - 23.5, 174.0, cx - 21.5, 174.0)
            ctx.closePath()
            ctx.fill()
        }
    }
}
