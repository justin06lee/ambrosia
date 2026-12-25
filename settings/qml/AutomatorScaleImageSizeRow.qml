import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 203
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property int modeIndex: 0
    property var modeOptions: ["To Size (pixels)", "By Percentage"]
    property string sizeText: "480"

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color popFill: dk ? "#353333" : "#ebebeb"
    readonly property color popInk: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"

    onDkChanged: modeChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        x: 10
        y: 10
        width: 119.5
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.modeOptions[root.modeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: modeChev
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
            onClicked: root.modeIndex = (root.modeIndex + 1) % root.modeOptions.length
        }
    }

    Rectangle {
        x: 136.5
        y: 9
        width: 57
        height: 22
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: root.sizeText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelInk
            clip: true
            selectByMouse: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            onTextEdited: root.sizeText = text
        }
    }
}
