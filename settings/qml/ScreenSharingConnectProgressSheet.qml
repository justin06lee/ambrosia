// macOS 26 Screen Sharing Connection Progress bar (SSConnectionProgressViewController-view-423x88).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 423
    implicitHeight: 98
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string statusText: ""
    property real progress: 0.0
    signal cancelled()

    Text {
        visible: root.statusText.length > 0
        x: 76
        y: 26
        width: 305
        elide: Text.ElideRight
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Horizontal progress bar: x=76..381.5 (w=305.5), y=51..59 (h=8), r=4
    Rectangle {
        id: track
        x: 76
        y: 51
        width: 305.5
        height: 8
        radius: 4
        color: root.dark ? "#303030" : "#e8e8e8"
        border.width: 0.5
        border.color: root.dark ? "#383838" : "#d8d8d8"
        clip: true

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4.5, Math.min(parent.width, parent.width * root.progress))
            height: parent.height
            radius: 4
            color: "#aaaaaa"
        }
    }

    // Circular cancel button: x=390.5..402 (11.5x11.5), y=49.5..61
    Rectangle {
        id: cancelBtn
        x: 390.5
        y: 49.5
        width: 11.5
        height: 11.5
        radius: 5.75
        color: cancelMa.pressed
            ? (root.dark ? "#b0b0b0" : "#666666")
            : (root.dark ? "#9a9a9a" : "#7b7b7b")

        Canvas {
            id: xCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#1e1e1e" : "#f6f6f6"
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(3.6, 3.6)
                ctx.lineTo(7.9, 7.9)
                ctx.moveTo(7.9, 3.6)
                ctx.lineTo(3.6, 7.9)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { xCanvas.requestPaint() }
            }
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }
}
