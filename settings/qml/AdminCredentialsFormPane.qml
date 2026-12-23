// AdminCredentialsFormPane.qml — Two-row administrator Name & Password authentication form
// Reference: macOS 27.3 Golden Gate DKAdminAuthorizationWindowController-view-394x68 (394x68)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 394
    implicitHeight: 68
    width: implicitWidth
    height: implicitHeight

    property string userName: ""
    property string password: ""
    signal submitted(string userName, string password)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 9
        width: 115
        horizontalAlignment: Text.AlignRight
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        x: 123
        y: 4
        width: 267
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.userName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
            onTextEdited: root.userName = text
            onAccepted: passInput.forceActiveFocus()
        }
    }

    Text {
        x: 0
        y: 43
        width: 115
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        x: 123
        y: 38
        width: 267
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: passInput
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
            onTextEdited: root.password = text
            onAccepted: root.submitted(root.userName, root.password)
        }
    }
}
