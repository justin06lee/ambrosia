import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 233
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string portText: ""
    property bool useSsl: true

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color fieldFill: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"
    readonly property color cbOffFill: dk ? "#343434" : "#dedede"
    readonly property color cbOnFill: dk ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbTickInk: dk ? "#e1e1e1" : "#202020"

    onDkChanged: cbTick.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    // Port rounded field (clipped to 22pt row height, x: -1..61, y: -1..23)
    Rectangle {
        x: -1
        y: -1
        width: 62
        height: 24
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.portText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            clip: true
            selectByMouse: true
            renderType: Text.QtRendering
            onTextEdited: root.portText = text
        }
    }

    Rectangle {
        x: 82
        y: 4
        width: 16
        height: 16
        radius: 5
        color: root.useSsl ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: cbTick
            anchors.fill: parent
            visible: root.useSsl
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.cbTickInk
                ctx.lineWidth = 1.75
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2)
                ctx.lineTo(6.8, 11.2)
                ctx.lineTo(12.2, 4.8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.useSsl = !root.useSsl
        }
    }

    Text {
        x: 105
        y: 4.5
        text: "Use SSL"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        renderType: Text.QtRendering
    }
}
