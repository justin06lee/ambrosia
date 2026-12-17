import QtQuick
import Ambrosia

// Reminders progress spinner sheet, pixel-matched to macOS 26 Reminders'
// TTRMSpinnerActivityViewController.storyboardc (340×92 pt).
Rectangle {
    id: root

    implicitWidth: 340
    implicitHeight: 92
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string messageText: "DO NOT LOCALIZE"
    property bool spinning: true

    readonly property color titleInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color spokeInk: Theme.dark ? "#969696" : "#6a6a6a"

    Text {
        x: 20; y: 20; width: root.width - 40; height: 17
        text: root.messageText
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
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
