import QtQuick
import Ambrosia

// Mail Focus Filter status bar, pixel-matched to macOS 27.3 Mail's
// FocusBarViewController.nib (525×56 pt).
Rectangle {
    id: root

    implicitWidth: 525
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property string labelText: "Label"
    property string buttonLabel: "Button"

    signal actionClicked()

    readonly property color iconFill: Theme.dark ? "#a8a8a8" : "#919191"
    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color btnFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: Theme.dark ? "#e5e5e5" : "#303030"

    // Focus crescent-in-circle glyph (x=13, y=21.5, 13×13)
    Canvas {
        x: 13; y: 21.5; width: 13; height: 13
        property color fg: root.iconFill
        property color bg: root.color
        onFgChanged: requestPaint()
        onBgChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.arc(6.5, 6.5, 6.5, 0, Math.PI * 2)
            ctx.fill()
            // Crescent cutout
            ctx.fillStyle = bg
            ctx.beginPath()
            ctx.arc(6.5, 6.5, 3.6, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.arc(8.1, 5.2, 3.2, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    Text {
        x: 33; y: 21; width: root.width - 120; height: 14
        text: root.labelText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Action button (x=width-76.5, y=16, w=64.5, h=24, r=6)
    Rectangle {
        x: root.width - 76.5; y: 16; width: 64.5; height: 24; radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.actionClicked()
        }
    }
}
