// NetworkNewConfigSheet.qml — macOS 26 Network new configuration naming sheet
// Nib: Network.appex/ANPConfigurationNamingSheets-win-431x129 (431x133)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 431
    implicitHeight: 133
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property alias configurationName: nameInput.text
    signal cancelClicked()
    signal createClicked(string name)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color btnInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Text {
        x: 20; y: 20; width: 390; height: 16
        text: "Enter the name of the new configuration."
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 32; y: 50; width: 41.5; height: 16
        text: "Name:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 76.5; y: 45; width: 332.5; height: 26; radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1
        TextInput {
            id: nameInput
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            clip: true
            onAccepted: root.createClicked(text)
        }
    }

    Rectangle {
        x: 256; y: 90; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 338; y: 90; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text { anchors.centerIn: parent; text: "Create"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnInk }
        MouseArea { anchors.fill: parent; onClicked: root.createClicked(root.configurationName) }
    }
}
