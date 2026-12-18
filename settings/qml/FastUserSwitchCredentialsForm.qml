// FastUserSwitchCredentialsForm.qml — macOS 26 Multiple Users authentication credentials form
// Nib: LoginUIKit / MultipleUsersWarningView-view-394x62 (394x68)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 394
    implicitHeight: 68
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias userName: nameInput.text
    property alias password: passwordInput.text
    signal submitted()

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 77
        y: 10.5
        text: "Name:"
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 123
        y: 4
        width: 267
        height: 26
        radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            id: nameInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            color: root.isDark ? "#fafafa" : "#060606"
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
        color: root.isDark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 123
        y: 38
        width: 267
        height: 26
        radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            id: passwordInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            color: root.isDark ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 13
            selectByMouse: true
            clip: true
            onAccepted: root.submitted()
        }
    }
}
