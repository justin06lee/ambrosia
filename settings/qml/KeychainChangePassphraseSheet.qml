// KeychainChangePassphraseSheet — Change Keychain passphrase sheet (macOS 27.3 Golden Gate KeychainPassphraseChange-win-439x297).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 439
    implicitHeight: 297
    width: 439
    height: 297
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string currentPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""

    signal helpRequested()
    signal passwordAssistantRequested()
    signal cancelled()
    signal accepted(string currentPwd, string newPwd)

    readonly property color labelInk: dark ? "#e5e5e5" : "#242424"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color controlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color controlInk: dark ? "#e5e5e5" : "#303030"

    // Current Password:
    Text {
        x: 18
        y: 96
        width: 113.5
        height: 16
        text: "Current Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 138.5
        y: 91
        width: 250.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            echoMode: TextInput.Password
            text: root.currentPassword
            onTextChanged: root.currentPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Password:
    Text {
        x: 18
        y: 128
        width: 113.5
        height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 138.5
        y: 123
        width: 250.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            echoMode: TextInput.Password
            text: root.newPassword
            onTextChanged: root.newPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Verify:
    Text {
        x: 18
        y: 160
        width: 113.5
        height: 16
        text: "Verify:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 138.5
        y: 155
        width: 250.5
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            echoMode: TextInput.Password
            text: root.verifyPassword
            onTextChanged: root.verifyPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Password Assistant key icon button (SFPasswordAssistantButton, x: 402..413, y: 128..144)
    Canvas {
        id: pwAssistKey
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
        Connections { target: root; function onDarkChanged() { pwAssistKey.requestPaint() } }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.passwordAssistantRequested() }
    }

    // Password strength entropy bar (SFEntropyBarView, x: 140..387, y: 189..203)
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

    // Help (?) circular button
    Rectangle {
        x: 20
        y: 253
        width: 24
        height: 24
        radius: 12
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.helpRequested()
        }
    }

    // Cancel button
    Rectangle {
        x: 271
        y: 253
        width: 68
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button
    Rectangle {
        x: 351
        y: 253
        width: 68
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.currentPassword, root.newPassword)
        }
    }
}
