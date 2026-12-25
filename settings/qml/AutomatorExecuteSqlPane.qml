import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 439
    implicitHeight: 108
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string sqlCommands: ""
    property int outputIndex: 0
    property var outputOptions: ["Plain Text", "CSV", "HTML", "XML"]

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: outChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 97.5 - implicitWidth
        y: 13.5
        text: "SQL Commands:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 104.5
        y: 9
        width: 325.5
        height: 63
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            text: root.sqlCommands
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelInk
            wrapMode: TextEdit.Wrap
            selectByMouse: true
            clip: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            onTextChanged: root.sqlCommands = text
        }
    }

    Text {
        x: 96.5 - implicitWidth
        y: 82.5
        text: "Output:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 105.5
        y: 79
        width: 124
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.outputOptions[root.outputIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: outChev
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
            onClicked: root.outputIndex = (root.outputIndex + 1) % root.outputOptions.length
        }
    }
}
