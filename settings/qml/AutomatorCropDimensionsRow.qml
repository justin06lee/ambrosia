import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 441
    implicitHeight: 54
    clip: true

    property bool dk: Theme.dark
    property string cropWidth: "100"
    property string cropHeight: "100"
    property var presets: ["100", "240", "320", "480", "640", "800", "1024"]

    onDkChanged: {
        widthChev.requestPaint()
        heightChev.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 10
        y: 7
        text: "Width:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 52.5
        y: 4
        width: 59
        height: 20
        radius: 5
        color: root.dk ? "#363636" : "#efefef"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.cropWidth
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        Canvas {
            id: widthChev
            x: 43.5
            y: 4.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#222222"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4)
                ctx.lineTo(4, 1.5)
                ctx.lineTo(6.5, 4)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(1.5, 7)
                ctx.lineTo(4, 9.5)
                ctx.lineTo(6.5, 7)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.presets.indexOf(root.cropWidth)
                root.cropWidth = root.presets[(idx + 1) % root.presets.length]
            }
        }
    }

    Text {
        x: 7
        y: 35
        text: "Height:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 52.5
        y: 32
        width: 59
        height: 20
        radius: 5
        color: root.dk ? "#363636" : "#efefef"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.cropHeight
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e6e6e6" : "#1f1f1f"
            renderType: Text.QtRendering
        }

        Canvas {
            id: heightChev
            x: 43.5
            y: 4.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#222222"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4)
                ctx.lineTo(4, 1.5)
                ctx.lineTo(6.5, 4)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(1.5, 7)
                ctx.lineTo(4, 9.5)
                ctx.lineTo(6.5, 7)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                var idx = root.presets.indexOf(root.cropHeight)
                root.cropHeight = root.presets[(idx + 1) % root.presets.length]
            }
        }
    }
}
