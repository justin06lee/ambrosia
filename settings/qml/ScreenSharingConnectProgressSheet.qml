// macOS 27.3 Screen Sharing Connection Progress bar (SSConnectionProgressViewController-view-423x98).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 423
    implicitHeight: 98
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string statusText: "Contacting “%@”..."
    property real progress: 0.0
    signal cancelled()

    Text {
        visible: root.statusText.length > 0
        x: 76
        y: 21
        width: 305
        elide: Text.ElideRight
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    // Horizontal progress bar: x=76..381.5 (w=305.5), y=51..59 (h=8), r=4 with 0.5pt nested rim
    Rectangle {
        id: track
        x: 76
        y: 51
        width: 305.5
        height: 8
        radius: 4
        color: root.dark ? "#3d3b3b" : "#dfdfdf"

        Rectangle {
            x: 0.5
            y: 0.5
            width: parent.width - 1
            height: parent.height - 1
            radius: 3.5
            color: root.dark ? "#353333" : "#f0f0f0"
            clip: true

            Rectangle {
                x: -0.5
                y: -0.5
                width: Math.max(4.5, Math.min(parent.width + 1, (parent.width + 1) * root.progress))
                height: parent.height + 1
                radius: 4
                color: "#aaaaaa"
            }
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
            : (root.dark ? "#9c9b9b" : "#7f7f7f")

        Canvas {
            id: xCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#242222" : "#ffffff"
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
