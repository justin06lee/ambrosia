// LoginMasterPasswordResetPopover.qml — Login screen master password reset popover
// Reference: macOS 26 LUIPasswordChangePopoverPortrait-view-260x414 (opaque 260x382)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 260
    implicitHeight: 382
    width: implicitWidth
    height: implicitHeight

    property string masterPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""
    property string passwordHint: ""

    signal resetRequested(string masterPassword, string newPassword, string verifyPassword, string hint)
    signal cancelled()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color recommendedColor: dark ? "#b4b4b4" : "#555555"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color buttonBg: dark ? "#353333" : "#ebebeb"
    readonly property color buttonText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component InputBox: Rectangle {
        property alias text: input.text
        property bool secret: true
        x: 15
        width: 230
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: secret ? TextInput.Password : TextInput.Normal
            Accessible.passwordEdit: echoMode === TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.textColor
            clip: true
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        text: "Reset Password"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.textColor
    }

    Text {
        x: 20
        width: 220
        y: 46
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeight: 1.12
        text: "You can reset your account password using your master password."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textColor
    }

    Text {
        x: 16
        y: 90
        text: "Master password:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.textColor
    }
    InputBox {
        y: 115
        text: root.masterPassword
        onTextChanged: root.masterPassword = text
    }

    Text {
        x: 16
        y: 148
        text: "New password:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.textColor
    }
    InputBox {
        y: 165
        text: root.newPassword
        onTextChanged: root.newPassword = text
    }

    Text {
        x: 16
        y: 198
        text: "Verify password:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.textColor
    }
    InputBox {
        y: 215
        text: root.verifyPassword
        onTextChanged: root.verifyPassword = text
    }

    Text {
        x: 16
        y: 248
        text: "Password hint:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.textColor
    }
    Text {
        x: 16
        width: 227
        y: 248
        horizontalAlignment: Text.AlignRight
        text: "recommended"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.recommendedColor
    }
    InputBox {
        y: 265
        secret: false
        text: root.passwordHint
        onTextChanged: root.passwordHint = text
    }

    // Reset Password button
    Rectangle {
        x: 16
        y: 306
        width: 228
        height: 28
        radius: 14
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Reset Password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.resetRequested(root.masterPassword, root.newPassword, root.verifyPassword, root.passwordHint)
        }
    }

    // Cancel button
    Rectangle {
        x: 16
        y: 338
        width: 228
        height: 28
        radius: 14
        color: root.buttonBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.buttonText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }
}
