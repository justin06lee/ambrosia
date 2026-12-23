// KeychainNewPassphraseSheet — New Keychain passphrase sheet (macOS 27.3 Golden Gate KeychainPassphraseNew-win-439x241).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 439
    implicitHeight: 241
    width: 439
    height: 241
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string password: ""
    property string verifyPassword: ""

    signal helpRequested()
    signal passwordAssistantRequested()
    signal cancelled()
    signal accepted(string pwd)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color controlFill: dark ? "#353333" : "#ebebeb"
    readonly property color controlInk: dark ? "#e0e0e0" : "#242424"

    // Password:
    Text {
        x: 94
        y: 71
        width: 64
        height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 165
        y: 65
        width: 224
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
            Accessible.passwordEdit: true
            text: root.password
            onTextChanged: root.password = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Verify:
    Text {
        x: 94
        y: 104
        width: 64
        height: 16
        text: "Verify:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 165
        y: 99
        width: 224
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
            Accessible.passwordEdit: true
            text: root.verifyPassword
            onTextChanged: root.verifyPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Password Assistant key icon button (SFPasswordAssistantButton)
    Canvas {
        id: newPpKey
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
        Connections { target: root; function onDarkChanged() { newPpKey.requestPaint() } }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.passwordAssistantRequested() }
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

    // Help (?) circular button
    Rectangle {
        x: 20
        y: 197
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
        y: 197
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
        y: 197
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
            onClicked: root.accepted(root.password)
        }
    }
}
