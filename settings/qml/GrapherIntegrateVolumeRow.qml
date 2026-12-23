import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 210
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string mode: "Volume"
    property var modes: ["Volume", "Surface Area", "Curve Length"]

    onDarkChanged: modeChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 24
        text: "Integrate:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 84.5
        y: 20
        width: 105.5
        height: 24
        radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.mode
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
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
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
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
