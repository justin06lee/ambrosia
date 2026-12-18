import QtQuick
import Ambrosia

// macOS 26 Admin Credential Fields Pane — pixel-matched to DKMultipleUsersWarningWindowController-view-394x62 (394x68pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string adminName: ""
    property string adminPassword: ""
    signal submitted(string name, string password)

    width: 394
    height: 68
    implicitWidth: 394
    implicitHeight: 68
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 77
        y: 9.5
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 123
        y: 4
        width: 267
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.adminName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            selectByMouse: true
            clip: true
            onTextEdited: root.adminName = text
        }
    }

    Text {
        x: 54.5
        y: 43.5
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 123
        y: 38
        width: 267
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.adminPassword
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#ffffff" : "#000000"
            selectByMouse: true
            clip: true
            onTextEdited: root.adminPassword = text
            onAccepted: root.submitted(root.adminName, root.adminPassword)
        }
    }
}
