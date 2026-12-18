// macOS 26 SecurityAgent new Keychain passphrase sheet (KeychainPassphraseNew-win-439x235).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 439
    implicitHeight: 241

    property bool isDark: Theme.dark
    property string password: ""
    property string verifyPassword: ""
    signal helpClicked()
    signal cancelClicked()
    signal okClicked(string password, string verifyPassword)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0; y: 70; width: 157
        text: "Password:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 165; y: 65; width: 224; height: 26; radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password
            text: root.password; font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"; clip: true
            onTextEdited: root.password = text
        }
    }

    Text {
        x: 0; y: 104; width: 157
        text: "Verify:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 165; y: 99; width: 224; height: 26; radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password
            text: root.verifyPassword; font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"; clip: true
            onTextEdited: root.verifyPassword = text
        }
    }

    Rectangle {
        x: 20; y: 197; width: 24; height: 24; radius: 12
        color: hMa.pressed ? (root.isDark ? "#3c3c3c" : "#d6d6d6") : (root.isDark ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent; text: "?"
            font.family: Theme.uiFont; font.pixelSize: 14
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea { id: hMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 271; y: 197; width: 68; height: 24; radius: 6
        color: cMa.pressed ? (root.isDark ? "#3c3c3c" : "#d6d6d6") : (root.isDark ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea { id: cMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 351; y: 197; width: 68; height: 24; radius: 6
        color: okMa.pressed ? (root.isDark ? "#3c3c3c" : "#d6d6d6") : (root.isDark ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent; text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea {
            id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked(root.password, root.verifyPassword)
        }
    }
}
