// KeychainNewPassphraseSheet — New Keychain passphrase sheet (macOS 26 KeychainPassphraseNew-win-439x235).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 439
    implicitHeight: 241
    width: 439
    height: 241
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string password: ""
    property string verifyPassword: ""

    signal helpRequested()
    signal cancelled()
    signal accepted(string pwd)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color controlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color controlInk: Theme.dark ? "#dfdfdf" : "#232323"

    // Password:
    Text {
        x: 94
        y: 71
        width: 64
        height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 165
        y: 65
        width: 224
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

    // Verify:
    Text {
        x: 94
        y: 104
        width: 64
        height: 16
        text: "Verify:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 165
        y: 99
        width: 224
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
            text: root.verifyPassword
            onTextChanged: root.verifyPassword = text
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
        y: 197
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
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }

    // Cancel button
    Rectangle {
        x: 271
        y: 197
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
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button
    Rectangle {
        x: 351
        y: 197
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
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.password)
        }
    }
}
