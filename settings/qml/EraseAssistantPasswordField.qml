import QtQuick
import Ambrosia

// Erase Assistant Password Entry row (DUIPasswordEntryViewController, 450x61).
// Pixel-matched against macOS 27.3 Erase Assistant.app (DUIPasswordEntryViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 61
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string password: ""

    signal accepted(string password)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text {
        x: 88
        y: 24
        width: 64
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // NSSecureTextField bezel draws 1pt outside AppKit frame (160, 20, 200x24)
    Rectangle {
        x: 159
        y: 19
        width: 202
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            onTextEdited: root.password = text
            onAccepted: root.accepted(root.password)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }
}
