import QtQuick
import Ambrosia 1.0

// Keyboard Setup Assistant right-Shift adjacent key diagram matched to macOS 27.3
// KeyboardSetupAssistant.app/RightShiftImage.nib (293x272).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    implicitWidth: 293
    implicitHeight: 272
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
                ctx.fillStyle = root.keySide
                ctx.strokeStyle = root.keyStroke
                ctx.lineWidth = 1.4
                ctx.beginPath()
                ctx.roundedRect(x, y + 6, w, h - 6, 9, 9)
                ctx.fill()
                ctx.stroke()

                ctx.fillStyle = root.keyFace
                ctx.strokeStyle = root.keyStroke
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.roundedRect(x + 1, y, w - 2, h - 7, 8, 8)
                ctx.fill()
                ctx.stroke()
            }

            // Target keycap on left + Right Shift keycap on right
            drawKey(20.0, 102.5, 77.5, 67.5)
            drawKey(108.0, 102.5, 165.0, 67.5)

            // Upward Shift outline glyph on bottom-right of Right Shift key
            ctx.strokeStyle = root.glyphColor
            ctx.lineWidth = 1.5
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(252.5, 136.0)
            ctx.lineTo(260.0, 143.5)
            ctx.lineTo(255.8, 143.5)
            ctx.lineTo(255.8, 148.8)
            ctx.lineTo(249.2, 148.8)
            ctx.lineTo(249.2, 143.5)
            ctx.lineTo(245.0, 143.5)
            ctx.closePath()
            ctx.stroke()

            // Downward indicator arrow pointing at key left of Right Shift
            ctx.fillStyle = root.arrowColor
            var cx = 58.0
            ctx.beginPath()
            ctx.roundedRect(cx - 9.5, 46.0, 19.0, 44.0, 2.5, 2.5)
            ctx.fill()
            ctx.beginPath()
            ctx.moveTo(cx - 21.5, 86.0)
            ctx.lineTo(cx + 21.5, 86.0)
            ctx.quadraticCurveTo(cx + 23.5, 86.0, cx + 21.8, 88.8)
            ctx.lineTo(cx + 2.2, 115.2)
            ctx.quadraticCurveTo(cx, 118.0, cx - 2.2, 115.2)
            ctx.lineTo(cx - 21.8, 88.8)
            ctx.quadraticCurveTo(cx - 23.5, 86.0, cx - 21.5, 86.0)
            ctx.closePath()
            ctx.fill()
        }
    }
}
