// macOS 27.3 Golden Gate SecurityAgent change Keychain passphrase sheet (KeychainPassphraseChange-win-439x297).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 439
    implicitHeight: 297

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string currentPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""
    signal helpClicked()
    signal passwordAssistantClicked()
    signal cancelClicked()
    signal okClicked(string currentPassword, string newPassword, string verifyPassword)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 0; y: 96; width: 130
        text: "Current Password:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#e5e5e5" : "#242424"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 138.5; y: 91; width: 250.5; height: 26; radius: 6
        color: root.dark ? "#1a1a1a" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password
            text: root.currentPassword; font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"; clip: true
            onTextEdited: root.currentPassword = text
        }
    }

    Text {
        x: 0; y: 128; width: 130
        text: "Password:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#e5e5e5" : "#242424"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 138.5; y: 123; width: 250.5; height: 26; radius: 6
        color: root.dark ? "#1a1a1a" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password
            text: root.newPassword; font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"; clip: true
            onTextEdited: root.newPassword = text
        }
    }

    Text {
        x: 0; y: 160; width: 130
        text: "Verify:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#e5e5e5" : "#242424"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 138.5; y: 155; width: 250.5; height: 26; radius: 6
        color: root.dark ? "#1a1a1a" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password
            text: root.verifyPassword; font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"; clip: true
            onTextEdited: root.verifyPassword = text
        }
    }

    Canvas {
        id: ppChgKey
        x: 401; y: 127; width: 14; height: 18
        onPaint: {
            var ctx = getContext("2d"); ctx.reset()
            ctx.strokeStyle = root.dark ? "#c8c8c8" : "#555555"
            ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath(); ctx.arc(6.8, 5.2, 3.6, 0, Math.PI * 2); ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(6.8, 8.8); ctx.lineTo(6.8, 16.2)
            ctx.moveTo(6.8, 12.6); ctx.lineTo(9.4, 12.6)
            ctx.moveTo(6.8, 15.2); ctx.lineTo(9.0, 15.2)
            ctx.stroke()
        }
        Connections { target: root; function onDarkChanged() { ppChgKey.requestPaint() } }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.passwordAssistantClicked() }
    }

    Rectangle {
        x: 140; y: 189; width: 247; height: 14; radius: 4
        color: "#000000"
        clip: true
        Rectangle { x: 0; y: 0; width: parent.width; height: 7; radius: 4; color: root.dark ? "#828282" : "#ffffff" }
        Rectangle { x: 0; y: 4; width: parent.width; height: 3; color: root.dark ? "#828282" : "#ffffff" }
        Rectangle { x: 0; y: 7; width: parent.width; height: 6; color: root.dark ? "#1e1e1e" : "#ffffff" }
        Rectangle { x: 0; y: 0; width: parent.width; height: 0.5; color: "#555555" }
        Rectangle { x: 0; y: 0.5; width: parent.width; height: 0.5; color: "#717171" }
        Rectangle { x: 0; y: 13; width: parent.width; height: 1; color: "#000000" }
    }

    Rectangle {
        x: 20; y: 253; width: 24; height: 24; radius: 12
        color: hMa.pressed ? (root.dark ? "#4a4949" : "#dfdfdf") : (root.dark ? "#3b3a3a" : "#efefef")
        Text {
            anchors.centerIn: parent; text: "?"
            font.family: Theme.uiFont; font.pixelSize: 14
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }
        MouseArea { id: hMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 271; y: 253; width: 68; height: 24; radius: 6
        color: cMa.pressed ? (root.dark ? "#4a4949" : "#dfdfdf") : (root.dark ? "#3b3a3a" : "#efefef")
        Text {
            anchors.centerIn: parent; text: "Cancel"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }
        MouseArea { id: cMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 351; y: 253; width: 68; height: 24; radius: 6
        color: okMa.pressed ? (root.dark ? "#4a4949" : "#dfdfdf") : (root.dark ? "#3b3a3a" : "#efefef")
        Text {
            anchors.centerIn: parent; text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }
        MouseArea {
            id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked(root.currentPassword, root.newPassword, root.verifyPassword)
        }
    }
}
