// ICloudSignOutPasswordSheet.qml — macOS 26 iCloud Sign Out password entry sheet
// Nib: iCloudAccountSignOut/DUIiCloudSignOutViewController-view-450x120 (450x120)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property alias password: pwdInput.text
    property string errorMessage: ""
    signal submitted(string password)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Text {
        x: -2; y: 24; width: 66; height: 16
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
        color: Theme.dark ? "#ff6961" : "#d70015"
        verticalAlignment: Text.AlignVCenter
    }
}
