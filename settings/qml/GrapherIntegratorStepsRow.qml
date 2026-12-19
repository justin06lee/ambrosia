import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 244
    implicitHeight: 43
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string stepsText: "20"

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color fieldFill: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 169.5 - implicitWidth
        y: 7.5
        text: "Number of Steps:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 178
        y: 3
        width: 47
        height: 21
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.stepsText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelInk
            clip: true
            selectByMouse: true
            renderType: Text.QtRendering
            onTextEdited: root.stepsText = text
        }
    }
}
