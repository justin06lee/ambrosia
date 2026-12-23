import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: Photos.app IPXCancelableProgressIndicatorViewController.nib (16x16).
// Compact 16pt circular stop/cancel glyph overlaid on an active progress indicator.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false

    signal cancelled()

    implicitWidth: 16
    implicitHeight: 16

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color discColor: dark ? "#9c9b9b" : "#7f7f7f"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Canvas {
        anchors.fill: parent
        property color fillCol: root.discColor
        property color cutCol: root.bg
        onFillColChanged: requestPaint()
        onCutColChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = fillCol
            ctx.beginPath()
            ctx.arc(8, 8, 6.6, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = cutCol
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(5.6, 5.6)
            ctx.lineTo(10.4, 10.4)
            ctx.moveTo(10.4, 5.6)
            ctx.lineTo(5.6, 10.4)
            ctx.stroke()
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.cancelled()
    }
}
