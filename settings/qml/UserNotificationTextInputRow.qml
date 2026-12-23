import QtQuick
import Ambrosia 1.0

// macOS 27.3 UserNotificationCenter.app UNCTextInputView.nib & UNCSecureTextInputView.nib (288x21)
// Inline label + text/password field row for CFUserNotification dialogs.
Item {
    id: root
    implicitWidth: 288
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string labelText: "Label"
    property string text: ""
    property bool secure: false

    signal accepted(string value)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 0
        y: 0
        width: 35
        height: 21
        text: root.labelText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Standard 24pt rounded text field clipped cleanly to the 21pt accessory row
    Rectangle {
        x: 39
        y: -1.5
        width: 250
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: root.secure ? TextInput.Password : TextInput.Normal
            Accessible.passwordEdit: echoMode === TextInput.Password
            text: root.text
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            onTextChanged: root.text = text
            onAccepted: root.accepted(root.text)
        }
    }
}
