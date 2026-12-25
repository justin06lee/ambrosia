// macOS 27.3 Golden Gate ColorSync Utility MFT Output Curves tab pane — pixel-matched to
// MftTag-OutCurves_t0i3-588x384 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 588
    implicitHeight: 384
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var channels: ["channel", "Red", "Green", "Blue"]
    property int currentIndex: 0

    signal channelSelected(int index, string label)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 171
        y: 11
        text: "Graph output curves of:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 323
        y: 6
        width: 95
        height: 24
        radius: 6
        color: ma.pressed
            ? (root.dk ? "#434141" : "#dbdbdb")
            : (root.dk ? "#363636" : "#efefef")

        Text {
            x: 12
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            text: root.channels[root.currentIndex] || "channel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dk ? "#e4e4e4" : "#303030"
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chev
            x: parent.width - 19
            y: 6.5
            width: 11
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e4e4e4" : "#303030"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.2)
                ctx.lineTo(5.5, 1.1)
                ctx.lineTo(8.6, 4.2)
                ctx.moveTo(2.4, 6.8)
                ctx.lineTo(5.5, 9.9)
                ctx.lineTo(8.6, 6.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDkChanged() { chev.requestPaint() }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.channels.length
                root.channelSelected(root.currentIndex, root.channels[root.currentIndex])
            }
        }
    }
}
