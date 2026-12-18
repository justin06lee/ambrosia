// macOS 26 Safari Show Features for Web Developers toggle row (EnableDevelopMenuButtonServiceViewController-view-247x36).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 247
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool checked: true
    signal toggled(bool checked)

    // 16x16 checkbox at x=6..22, y=10..26, r=4
    Rectangle {
        id: cbBox
        x: 6
        y: 10
        width: 16
        height: 16
        radius: 4
        color: root.checked
            ? (root.dark ? "#3e3e3e" : "#d4d4d4")
            : (root.dark ? "#343434" : "#dedede")

        Canvas {
            id: chkCanvas
            anchors.fill: parent
            visible: root.checked
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e1e1e1" : "#202020"
                ctx.lineWidth = 1.75
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.4)
                ctx.lineTo(6.8, 11.4)
                ctx.lineTo(12.2, 4.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chkCanvas.requestPaint() }
                function onCheckedChanged() { chkCanvas.requestPaint() }
            }
        }
    }

    Text {
        x: 28
        y: 10
        text: "Show features for web developers"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#dddddd" : "#262626"
        renderType: Text.QtRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.checked = !root.checked
            root.toggled(root.checked)
        }
    }
}
