import QtQuick
import Ambrosia

// Dictionary Label input sheet (DictionaryWindow.nib, 266×131 pt).
// Pixel-matched against macOS 27.3 Dictionary.app (DictionaryWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 266
    implicitHeight: 131
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string dictionaryLabel: ""

    signal cancelClicked()
    signal okClicked(string label)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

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
