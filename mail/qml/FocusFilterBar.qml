import QtQuick
import Ambrosia

// Mail Focus Filter status bar, pixel-matched to macOS 27.3 Mail's
// FocusBarViewController.nib (525×56 pt).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 525
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string labelText: "Label"
    property string buttonLabel: "Button"

    signal actionClicked()

    readonly property color iconFill: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"

    // Focus crescent-in-circle glyph (x=13, y=21.5, 13×13)
    Canvas {
        anchors.left: parent.left; anchors.leftMargin: 13; y: 21.5; width: 13; height: 13
        property color fg: root.iconFill
        property color bg: root.color
        onFgChanged: requestPaint()
        onBgChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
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
        anchors.left: parent.left; anchors.leftMargin: 33
        anchors.right: parent.right; anchors.rightMargin: 87
        y: 21; height: 14
        text: root.labelText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Action button (x=width-76.5, y=16, w=64.5, h=24, r=7)
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 16; width: 64.5; height: 24; radius: 7
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: root.buttonLabel
            color: root.btnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            objectName: "focusFilterToggleBtn"
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.actionClicked()
        }
    }
}
