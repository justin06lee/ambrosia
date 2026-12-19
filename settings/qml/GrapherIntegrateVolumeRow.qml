import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 210
    implicitHeight: 61
    clip: true

    property bool dk: Theme.dark
    property string mode: "Volume"
    property var modes: ["Volume", "Surface Area", "Curve Length"]

    onDkChanged: modeChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 23
        text: "Integrate:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 84.5
        y: 18.5
        width: 105.5
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.mode
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        Canvas {
            id: modeChev
            x: 87
            y: 6
            width: 9
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#1e1e1e"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.5)
                ctx.lineTo(4.5, 1.5)
                ctx.lineTo(7.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(1.5, 7.5)
                ctx.lineTo(4.5, 10.5)
                ctx.lineTo(7.5, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.modes.indexOf(root.mode)
                root.mode = root.modes[(idx + 1) % root.modes.length]
            }
        }
    }
}
