import QtQuick
import Ambrosia

// Contacts Sync Account Credentials sheet, pixel-matched to macOS 27.3
// AddressBook.framework ABSyncConfigCredentials.nib (452×143 pt).
Rectangle {
    id: root

    implicitWidth: 452
    implicitHeight: 143
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string accountId: ""
    onAccountIdChanged: if (acctInput.text !== accountId) acctInput.text = accountId
    property string passwordText: ""
    onPasswordTextChanged: if (pwdInput.text !== passwordText) pwdInput.text = passwordText

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"

    Text {
        x: 19.5; y: 24; width: 72.5; height: 16
        text: "Account ID:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 98; y: 19; width: 335; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            id: acctInput
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.accountId; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.accountId = text
        }
    }

    Text {
        x: 28; y: 56; width: 64; height: 16
        text: "Password:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 98; y: 51; width: 335; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            id: pwdInput
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.passwordText; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.passwordText = text
            onAccepted: root.okClicked()
            Keys.onEscapePressed: root.cancelClicked()
        }
    }

    Rectangle {
        x: 252; y: 100; width: 84; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 348; y: 100; width: 84; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
