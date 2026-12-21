import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 274
    implicitHeight: 37
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string label: "Code:"
    property string codeText: "0000"
    signal codeEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 11
        text: root.label
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 48
        y: 6
        width: 76
        height: 26
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.codeText
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
            clip: true
            onTextEdited: {
                root.codeText = text
                root.codeEdited(text)
            }
        }
    }
}
