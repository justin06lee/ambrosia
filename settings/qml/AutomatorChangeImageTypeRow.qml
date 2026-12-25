import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 174
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property int typeIndex: 0
    property var typeOptions: ["BMP", "JPEG", "JPEG 2000", "PDF", "PNG", "TIFF"]

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: typeChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 10
        y: 13.5
        text: "To Type:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 65
        y: 10
        width: 98.5
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.typeOptions[root.typeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.popInk
            renderType: Text.NativeRendering
        }

        Canvas {
            id: typeChev
            x: parent.width - 15.5
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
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
            onClicked: root.typeIndex = (root.typeIndex + 1) % root.typeOptions.length
        }
    }
}
