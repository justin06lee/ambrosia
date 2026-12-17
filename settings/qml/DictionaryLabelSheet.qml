import QtQuick
import Ambrosia

// Dictionary Label input sheet (DictionaryWindow-win-266x127, 266x131).
// Pixel-matched against macOS 26 Dictionary.app (DictionaryWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 266
    implicitHeight: 131
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string dictionaryLabel: ""

    signal cancelClicked()
    signal okClicked(string label)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#2b2b2b"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    Text {
        x: 20; y: 20; width: 226
        text: "Type a label for the dictionary"
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 19; y: 43; width: 228; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter
            text: root.dictionaryLabel; onTextChanged: root.dictionaryLabel = text
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true
        }
    }

    Rectangle {
        x: 102; y: 88; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 180; y: 88; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked(root.dictionaryLabel) }
    }
}
