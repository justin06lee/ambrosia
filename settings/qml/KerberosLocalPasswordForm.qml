// macOS 27.3 Golden Gate Kerberos Active Directory + local Mac password sync form — pixel-matched to
// KerberosLocalPasswordView-view-230x52 (AppSSOKerberos) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 230
    implicitHeight: 52
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string directoryPassword: ""
    property string localPassword: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color inputText: dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderColor: dark ? "#a6a5a5" : "#828282"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Active Directory password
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
            text: "Active Directory password"
            visible: adInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: adInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            text: root.directoryPassword
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.directoryPassword = text
        }
    }

    // Mac password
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
            text: "Mac password"
            visible: macInput.text.length === 0
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.placeholderColor
            verticalAlignment: Text.AlignVCenter
        }

        TextInput {
            id: macInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            text: root.localPassword
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.inputText
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.localPassword = text
        }
    }
}
