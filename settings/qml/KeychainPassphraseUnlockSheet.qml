// macOS 27.3 Golden Gate SecurityAgent Keychain passphrase unlock sheet (KeychainPassphraseUnlock-win-439x154).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 439
    implicitHeight: 154

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string password: ""
    signal helpClicked()
    signal cancelClicked()
    signal okClicked(string password)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 0
        y: 70
        width: 158
        text: "Password:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 165
        y: 65
        width: 255
        height: 26
        radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#fbfbfb" : "#050505"
            clip: true
            onTextEdited: root.password = text
        }
    }

    Rectangle {
        x: 20; y: 110; width: 24; height: 24; radius: 12
        color: hMa.pressed ? (root.dark ? "#444242" : "#dadada") : (root.dark ? "#353333" : "#ebebeb")
        Text {
            anchors.centerIn: parent; text: "?"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }
        MouseArea { id: hMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 271; y: 110; width: 68; height: 24; radius: 6
        color: cMa.pressed ? (root.dark ? "#444242" : "#dadada") : (root.dark ? "#353333" : "#ebebeb")
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }
        MouseArea { id: cMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 351; y: 110; width: 68; height: 24; radius: 6
        color: okMa.pressed ? (root.dark ? "#444242" : "#dadada") : (root.dark ? "#353333" : "#ebebeb")
        Text {
            anchors.centerIn: parent; text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }
        MouseArea { id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked(root.password) }
    }
}
