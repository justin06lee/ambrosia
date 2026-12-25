// macOS 27.3 Golden Gate Safari Show Features for Web Developers toggle row (EnableDevelopMenuButtonServiceViewController, 247x36).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 247
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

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
            ? (root.dark ? "#434141" : "#dbdbdb")
            : (root.dark ? "#393838" : "#e6e6e6")

        Canvas {
            id: chkCanvas
            anchors.fill: parent
            visible: root.checked
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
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
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#dedddd" : "#272727"
        renderType: Text.NativeRendering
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
