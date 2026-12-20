// KeychainUnlockPassphraseSheet — Unlock Keychain passphrase sheet (macOS 27.3 Golden Gate KeychainPassphraseUnlock-win-439x154).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 439
    implicitHeight: 154
    width: 439
    height: 154
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string password: ""

    signal helpRequested()
    signal cancelled()
    signal accepted(string pwd)

    readonly property color labelInk: dark ? "#e5e5e5" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color controlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color controlInk: dark ? "#e5e5e5" : "#303030"

    // Password:
    Text {
        x: 94
        y: 70
        width: 64
        height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 165
        y: 65
        width: 255
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            echoMode: TextInput.Password
            text: root.password
            onTextChanged: root.password = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Help (?) circular button
    Rectangle {
        x: 20
        y: 110
        width: 24
        height: 24
        radius: 12
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }

    // Cancel button
    Rectangle {
        x: 271
        y: 110
        width: 68
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button
    Rectangle {
        x: 351
        y: 110
        width: 68
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.password)
        }
    }
}
