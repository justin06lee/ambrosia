// FindMySignOutPasswordSheet.qml — macOS 27.3 Find My Mac Sign Out password entry sheet
// Nib: Erase Assistant.app/DUIFindMySignOutViewController.nib (450×120)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property alias password: pwdInput.text
    property string errorMessage: ""
    signal submitted(string password)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text {
        x: -2; y: 24; width: 64; height: 16
        text: "Password:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 69; y: 19; width: 202; height: 26; radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1

        TextInput {
            id: pwdInput
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            clip: true
            onAccepted: root.submitted(text)
        }
    }

    Text {
        x: 0; y: 65; width: 430; height: 16
        visible: root.errorMessage.length > 0
        text: root.errorMessage
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#ff6961" : "#d70015"
        verticalAlignment: Text.AlignVCenter
    }
}
