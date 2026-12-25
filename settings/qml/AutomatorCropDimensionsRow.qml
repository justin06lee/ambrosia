import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 441
    implicitHeight: 58
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string cropWidth: "100"
    property string cropHeight: "100"
    property var presets: ["100", "240", "320", "480", "640", "800", "1024"]

    onDarkChanged: {
        widthChev.requestPaint()
        heightChev.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 11
        text: "Width:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 52.5
        y: 8
        width: 59
        height: 20
        radius: 5
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.cropWidth
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: widthChev
            x: 43.5
            y: 4.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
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
        y: 39
        text: "Height:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 52.5
        y: 36
        width: 59
        height: 20
        radius: 5
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.cropHeight
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: heightChev
            x: 43.5
            y: 4.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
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
