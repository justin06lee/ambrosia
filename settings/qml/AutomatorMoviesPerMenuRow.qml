import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 247
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property int countIndex: 0
    property var countOptions: ["1", "2", "3", "4", "5", "6"]

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color popFill: dk ? "#303030" : "#e3e3e3"
    readonly property color popInk: dk ? "#dfdfdf" : "#232323"

    onDkChanged: countChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 10.5
        y: 13.5
        text: "Number of Movies per Menu:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 170
        y: 10
        width: 67
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.countOptions[root.countIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            renderType: Text.QtRendering
        }

        Canvas {
            id: countChev
            x: parent.width - 15.5
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.popInk
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.4)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(7.6, 4.4)
                ctx.moveTo(2.4, 7.6)
                ctx.lineTo(5.0, 10.2)
                ctx.lineTo(7.6, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.countIndex = (root.countIndex + 1) % root.countOptions.length
        }
    }
}
