// macOS 26 SecurityAgent change Keychain passphrase sheet (KeychainPassphraseChange-win-439x289).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 439
    implicitHeight: 297

    property bool isDark: Theme.dark
    property string currentPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""
    signal helpClicked()
    signal cancelClicked()
    signal okClicked(string currentPassword, string newPassword, string verifyPassword)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0; y: 96; width: 130
        text: "Current Password:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 138.5; y: 91; width: 250.5; height: 26; radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password
            text: root.currentPassword; font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"; clip: true
            onTextEdited: root.currentPassword = text
        }
    }

    Text {
        x: 0; y: 128; width: 130
        text: "Password:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 138.5; y: 123; width: 250.5; height: 26; radius: 6.5
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1; border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password
            text: root.newPassword; font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"; clip: true
            onTextEdited: root.newPassword = text
        }
    }

    Text {
        x: 0; y: 160; width: 130
        text: "Verify:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 138.5; y: 155; width: 250.5; height: 26; radius: 6.5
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
        x: 20; y: 253; width: 24; height: 24; radius: 12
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
        x: 271; y: 253; width: 68; height: 24; radius: 6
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
        x: 351; y: 253; width: 68; height: 24; radius: 6
        color: okMa.pressed ? (root.isDark ? "#3c3c3c" : "#d6d6d6") : (root.isDark ? "#303030" : "#e3e3e3")
        Text {
            anchors.centerIn: parent; text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea {
            id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked(root.currentPassword, root.newPassword, root.verifyPassword)
        }
    }
}
