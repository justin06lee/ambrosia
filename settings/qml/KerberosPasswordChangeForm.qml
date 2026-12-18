// macOS 26 Kerberos change password form — pixel-matched to
// KerberosPasswordChangeViewController-view-230x82 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 230
    implicitHeight: 82
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string oldPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color inputText: dark ? "#fafafa" : "#060606"
    readonly property color placeholderColor: dark ? "#9e9e9e" : "#767676"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Old Password
    Rectangle {
        x: -1
        y: -1
        width: 232
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            y: 5
            width: 218
            height: 14
            text: "Old Password"
            visible: oldInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: oldInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            text: root.oldPassword
            echoMode: TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.oldPassword = text
        }
    }

    // New Password
    Rectangle {
        x: -1
        y: 29
        width: 232
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            y: 5
            width: 218
            height: 14
            text: "New Password"
            visible: newInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: newInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            text: root.newPassword
            echoMode: TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.newPassword = text
        }
    }

    // Verify Password
    Rectangle {
        x: -1
        y: 59
        width: 232
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            y: 5
            width: 218
            height: 14
            text: "Verify Password"
            visible: verifyInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: verifyInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            text: root.verifyPassword
            echoMode: TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.verifyPassword = text
        }
    }
}
