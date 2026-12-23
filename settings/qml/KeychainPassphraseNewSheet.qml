// macOS 27.3 Golden Gate SecurityAgent new Keychain passphrase sheet (KeychainPassphraseNew-win-439x241).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 439
    implicitHeight: 241

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string password: ""
    property string verifyPassword: ""
    signal helpClicked()
    signal passwordAssistantClicked()
    signal cancelClicked()
    signal okClicked(string password, string verifyPassword)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 0; y: 71; width: 158
        text: "Password:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 165; y: 65; width: 224; height: 26; radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password; Accessible.passwordEdit: true
            text: root.password; font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#fbfbfb" : "#050505"; clip: true
            onTextEdited: root.password = text
        }
    }

    // Password Assistant key icon button (SFPasswordAssistantButton)
    Canvas {
        id: ppNewKey
        x: 401; y: 69; width: 14; height: 18
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.strokeStyle = root.dark ? "#c8c8c8" : "#555555"
            ctx.lineWidth = 1.25; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath(); ctx.arc(6.8, 5.2, 3.6, 0, Math.PI * 2); ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(6.8, 8.8); ctx.lineTo(6.8, 16.2)
            ctx.moveTo(6.8, 12.6); ctx.lineTo(9.4, 12.6)
            ctx.moveTo(6.8, 15.2); ctx.lineTo(9.0, 15.2)
            ctx.stroke()
        }
        Connections { target: root; function onDarkChanged() { ppNewKey.requestPaint() } }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.passwordAssistantClicked() }
    }

    Text {
        x: 0; y: 104; width: 158
        text: "Verify:"
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 165; y: 99; width: 224; height: 26; radius: 6
        color: root.dark ? "#171717" : "#ffffff"
        border.width: 1; border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password; Accessible.passwordEdit: true
            text: root.verifyPassword; font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#fbfbfb" : "#050505"; clip: true
            onTextEdited: root.verifyPassword = text
        }
    }

    // Password strength entropy bar (SFEntropyBarView, x: 166.5, y: 132.5, 221x15)
    Rectangle {
        x: 166.5; y: 132.5; width: 221; height: 15; radius: 4.5
        color: root.dark ? "#1a1919" : "#bbbbbb"
        clip: true
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: 14; radius: 4
            color: "#4b4b4b"
            clip: true
            Rectangle {
                x: 0.5; y: 0.5; width: parent.width - 1; height: 13; radius: 3.5
                color: "#666666"
                clip: true
                Rectangle { x: 0.5; y: 0.5; width: parent.width - 1; height: 6; radius: 3; color: root.dark ? "#787878" : "#ffffff" }
                Rectangle { x: 0.5; y: 3.5; width: parent.width - 1; height: 3; color: root.dark ? "#787878" : "#ffffff" }
                Rectangle { x: 0.5; y: 6.5; width: parent.width - 1; height: 6; color: root.dark ? "#1e1e1e" : "#ffffff" }
            }
            Rectangle { x: 0.5; y: 13; width: parent.width - 1; height: 1; color: "#000000" }
        }
    }

    Rectangle {
        x: 20; y: 197; width: 24; height: 24; radius: 12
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
        x: 271; y: 197; width: 68; height: 24; radius: 6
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
        x: 351; y: 197; width: 68; height: 24; radius: 6
        color: okMa.pressed ? (root.dark ? "#444242" : "#dadada") : (root.dark ? "#353333" : "#ebebeb")
        Text {
            anchors.centerIn: parent; text: "OK"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }
        MouseArea {
            id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked(root.password, root.verifyPassword)
        }
    }
}
