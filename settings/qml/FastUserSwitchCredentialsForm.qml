// FastUserSwitchCredentialsForm.qml — macOS 27.3 Multiple Users authentication credentials form
// Nib: DeauthorizationKit / MultipleUsersWarningView-view-394x68 (394x68)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 394
    implicitHeight: 68
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property alias userName: nameInput.text
    property alias password: passwordInput.text
    signal submitted()

    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 77
        y: 10.5
        text: "Name:"
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 123
        y: 4
        width: 267
        height: 26
        radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            id: nameInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            color: root.dark ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 13
            selectByMouse: true
            clip: true
            KeyNavigation.tab: passwordInput
            onAccepted: passwordInput.forceActiveFocus()
        }
    }

    Text {
        x: 55
        y: 44
        text: "Password:"
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 123
        y: 38
        width: 267
        height: 26
        radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            id: passwordInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            color: root.dark ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 13
            selectByMouse: true
            clip: true
            onAccepted: root.submitted()
        }
    }
}
