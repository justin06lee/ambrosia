import QtQuick
import Ambrosia

// macOS 27.3 Optical Disc Name Row — pixel-matched to AskDialogBlankOptical-view-407x31 (407x31pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Name:"
    property string discName: ""
    signal discNameEdited(string value)

    width: 407
    height: 31
    implicitWidth: 407
    implicitHeight: 31
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 107.5
        y: 7.5
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#e5e5e5" : "#242424"
    }

    Rectangle {
        x: 164
        y: 3
        width: 151
        height: 24
        radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.discName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"
            selectByMouse: true
            clip: true
            onTextEdited: {
                root.discName = text
                root.discNameEdited(text)
            }
        }
    }
}
