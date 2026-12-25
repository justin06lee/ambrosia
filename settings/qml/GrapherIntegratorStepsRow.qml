import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 244
    implicitHeight: 43
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string stepsText: "20"

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 78
        y: 6.5
        text: "Number of Steps:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 178
        y: 3
        width: 47
        height: 21
        radius: 5.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.stepsText
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.variableAxes: ({ opsz: 12 })
            color: root.labelInk
            clip: true
            selectByMouse: true
            renderType: Text.NativeRendering
            onTextEdited: root.stepsText = text
        }
    }
}
