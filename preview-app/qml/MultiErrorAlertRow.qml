import QtQuick
import Ambrosia

// Preview Multi-Error Alert Row (PVMultiErrorAlertCellView.nib, 440x119).
// Pixel-matched against macOS 27.3 Golden Gate Preview.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 440
    implicitHeight: 119
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string heading: "Multiline Label"
    property string detail: "Multiline Label"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder emblem with alias badge (64x64 at x=17, y=16)
    Canvas {
        id: folderBadgeEmblem
        x: 17
        y: 16
        width: 64
        height: 64
        property bool dark: root.dk
        onDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()

            // Back tab
            var tabGrad = ctx.createLinearGradient(0, 8, 0, 26)
            tabGrad.addColorStop(0, "#63c8fa")
            tabGrad.addColorStop(1, "#3ba7eb")
            ctx.fillStyle = tabGrad
            ctx.beginPath()
            ctx.moveTo(6, 14)
            ctx.quadraticCurveTo(6, 9, 11, 9)
            ctx.lineTo(22, 9)
            ctx.quadraticCurveTo(25, 9, 27, 12)
            ctx.lineTo(29, 14)
            ctx.lineTo(54, 14)
            ctx.quadraticCurveTo(59, 14, 59, 19)
            ctx.lineTo(59, 24)
            ctx.lineTo(6, 24)
            ctx.closePath()
            ctx.fill()

            // Front folder body
            var bodyGrad = ctx.createLinearGradient(0, 17, 0, 56)
            bodyGrad.addColorStop(0, "#6fd2ff")
            bodyGrad.addColorStop(0.5, "#50bdf4")
            bodyGrad.addColorStop(1, "#39a4e6")
            ctx.fillStyle = bodyGrad
            ctx.beginPath()
            ctx.roundedRect(5, 17, 54, 38, 6, 6)
            ctx.fill()

            // Top sheen
            ctx.strokeStyle = "rgba(255,255,255,0.45)"
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.moveTo(9, 18)
            ctx.lineTo(55, 18)
            ctx.stroke()

            // Bottom-left circular alias arrow badge
            ctx.fillStyle = "#e6e6e6"
            ctx.beginPath()
            ctx.arc(13, 52, 9, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = "#b0b0b0"
            ctx.lineWidth = 0.8
            ctx.stroke()

            // Curved alias arrow
            ctx.strokeStyle = "#1c1c1c"
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(9.5, 56.5)
            ctx.quadraticCurveTo(9.5, 49.5, 15.8, 49.5)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(13.0, 47.0)
            ctx.lineTo(16.2, 49.5)
            ctx.lineTo(13.0, 52.2)
            ctx.stroke()
            ctx.restore()
        }
    }

    Text {
        x: 87
        y: 17
        width: 334
        height: 38
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
    }

    Text {
        x: 87
        y: 61
        width: 334
        height: 38
        text: root.detail
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
    }
}
