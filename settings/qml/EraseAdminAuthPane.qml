// EraseAdminAuthPane.qml — macOS 27.3 Erase Assistant administrator credentials pane
// Nib: DeauthorizationKit.framework/AdminAuthorizationView-view-394x68 (394x68)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 394
    implicitHeight: 68
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string adminName: ""
    property string adminPassword: ""

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color labelText: dark ? "#fafafa" : "#060606"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 74.5; y: 9; width: 41.5; height: 16
        horizontalAlignment: Text.AlignRight
        text: "Name:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 123; y: 4; width: 267; height: 26; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.adminName
            onTextEdited: root.adminName = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText; clip: true
        }
    }

    Text {
        x: 52; y: 43; width: 64; height: 16
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 123; y: 38; width: 267; height: 26; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.adminPassword
            onTextEdited: root.adminPassword = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelText; clip: true
        }
    }
}
