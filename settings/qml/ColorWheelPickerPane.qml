import QtQuick
import Ambrosia

// AppKit Color Wheel Picker Pane (AppKit.framework/NSColorPickerWheel.nib, 236x232).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 236
    implicitHeight: 232
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color wheelRim: dk ? "#302f2f" : "#d8d8d8"
    readonly property color crosshairColor: "#7b7b7b"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Color wheel disc (28, 10, 180x180)
    Rectangle {
        x: 28
        y: 10
        width: 180
        height: 180
        radius: 90
        color: "#000000"
        border.width: 1
        border.color: root.wheelRim

        Canvas {
            anchors.centerIn: parent
            width: 16
            height: 16
            property color ink: root.crosshairColor
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.arc(8, 8, 5, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(0.5, 8)
                ctx.lineTo(15.5, 8)
                ctx.moveTo(8, 0.5)
                ctx.lineTo(8, 15.5)
                ctx.stroke()
            }
        }
    }

    // Brightness / alpha checkerboard capsule slider (0, 210, 236x22)
    Canvas {
        x: 0
        y: 210
        width: 236
        height: 22
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1, height - 1, 10.5, 10.5)
            ctx.clip()

            var lightSq = isDark ? "#ffffff" : "#e5e5e5"
            var darkSq = isDark ? "#333333" : "#ffffff"
            var tile = 7.5
            for (var r = 0; r < 4; r++) {
                for (var c = 0; c < 33; c++) {
                    ctx.fillStyle = ((r + c) % 2 === 0) ? lightSq : darkSq
                    ctx.fillRect(c * tile, r * tile, tile + 0.2, tile + 0.2)
                }
            }
            ctx.restore()

            ctx.strokeStyle = isDark ? "rgba(255,255,255,0.12)" : "rgba(0,0,0,0.12)"
            ctx.lineWidth = 0.8
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1, height - 1, 10.5, 10.5)
            ctx.stroke()

            // Circular ring knob centered at (118, 11)
            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 2.4
            ctx.beginPath()
            ctx.arc(118, 11, 8.6, 0, Math.PI * 2)
            ctx.stroke()

            ctx.strokeStyle = isDark ? "rgba(0,0,0,0.35)" : "rgba(0,0,0,0.22)"
            ctx.lineWidth = 0.7
            ctx.beginPath()
            ctx.arc(118, 11, 9.9, 0, Math.PI * 2)
            ctx.stroke()
        }
    }
}
