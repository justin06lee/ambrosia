import QtQuick
import Ambrosia

// Reminders progress spinner sheet, pixel-matched to macOS 27.3 Reminders'
// TTRMSpinnerActivityViewController.storyboardc (340×92 pt).
Rectangle {
    id: root

    implicitWidth: 340
    implicitHeight: 92
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string messageText: "DO NOT LOCALIZE"
    property bool spinning: true

    readonly property color titleInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color spokeInk: root.dark ? "#a0a0a0" : "#a6a6a6"

    Text {
        x: 20; y: 20; width: root.width - 40; height: 17
        text: root.messageText
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // 16×16 8-spoke spinner at (162, 56)
    Canvas {
        visible: root.spinning
        x: Math.round((root.width - 16) / 2); y: 56; width: 16; height: 16
        property color ink: root.spokeInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.translate(8, 8)
            ctx.lineCap = "round"
            ctx.lineWidth = 1.8
            for (var i = 0; i < 8; i++) {
                ctx.save()
                ctx.rotate(i * Math.PI / 4)
                ctx.globalAlpha = 0.25 + 0.75 * (i / 7.0)
                ctx.strokeStyle = ink
                ctx.beginPath()
                ctx.moveTo(0, -3.5)
                ctx.lineTo(0, -7.0)
                ctx.stroke()
                ctx.restore()
            }
        }
    }
}
