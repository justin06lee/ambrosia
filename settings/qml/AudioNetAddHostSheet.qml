// macOS 27 Audio Network Receive Add Host sheet — pixel-matched to AURecvAddHostSheet-win-327x229
// (CoreAudioAUUI.bundle) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 327
    implicitHeight: 229
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string displayName: ""
    property string hostAndPort: ""
    property string password: ""

    signal cancelled()
    signal accepted(string displayName, string hostAndPort, string password)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Display Name:
    Text {
        x: 20
        y: 20
        width: 80
        height: 14
        text: "Display Name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 19
        y: 41
        width: 289
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: displayInput
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.displayName
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.displayName = text
        }
    }

    // Host Name and Port:
    Text {
        x: 20
        y: 72
        width: 114
        height: 14
        text: "Host Name and Port:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 19
        y: 93
        width: 289
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: hostInput
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.hostAndPort
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.hostAndPort = text
        }
    }

    // Password:
    Text {
        x: 20
        y: 124
        width: 60
        height: 14
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 19
        y: 145
        width: 289
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: passwordInput
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.password
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.password = text
        }
    }

    // Cancel button
    Rectangle {
        x: 183
        y: 189
        width: 56
        height: 20
        radius: 5
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button
    Rectangle {
        x: 251
        y: 189
        width: 56
        height: 20
        radius: 5
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.displayName, root.hostAndPort, root.password)
        }
    }
}
