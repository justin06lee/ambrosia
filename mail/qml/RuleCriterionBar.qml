import QtQuick
import Ambrosia

// Mail Rule Criterion action bar, pixel-matched to macOS 27.3
// Mail's RuleCriterionView.nib (526×28 pt).
Rectangle {
    id: root

    implicitWidth: 526
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark

    signal removeClicked()
    signal addClicked()

    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        x: 470; y: 6; width: 16; height: 16; radius: 8
        color: root.btnFill
        Canvas {
            anchors.fill: parent
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(4.2, 8); ctx.lineTo(11.8, 8)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeClicked() }
    }

    Rectangle {
        x: 498; y: 6; width: 16; height: 16; radius: 8
        color: root.btnFill
        Canvas {
            anchors.fill: parent
            property color ink: root.btnInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(4.2, 8); ctx.lineTo(11.8, 8)
                ctx.moveTo(8, 4.2); ctx.lineTo(8, 11.8)
                ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addClicked() }
    }
}
