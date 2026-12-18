// macOS 26 System Settings Users & Groups Reset Account Password sheet (SystemAdministration).
// Pixel-matched against macOS 26 ADMChangePasswordController-win-448x304 (448×320 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 448
    implicitHeight: 320
    width: implicitWidth
    height: implicitHeight

    property string newPassword: ""
    property string verifyPassword: ""
    property string passwordHint: "Hint"

    signal cancelled()
    signal changePasswordRequested(string newPassword, string verifyPassword, string passwordHint)

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        text: "Resetting the account password doesn’t reset the password\nfor the user’s “login” keychain."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 20
        y: 61
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: "To reset the password for the “login” keychain, use Keychain Access,\nlocated in the Utilities folder."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    // New Password row
    Text {
        x: 20
        y: 118
        width: 132
        horizontalAlignment: Text.AlignRight
        text: "New Password:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 163
        y: 112
        width: 237
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.newPassword
            onTextEdited: root.newPassword = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Verify row
    Text {
        x: 20
        y: 165
        width: 132
        horizontalAlignment: Text.AlignRight
        text: "Verify:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 163
        y: 159
        width: 266
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.verifyPassword
            onTextEdited: root.verifyPassword = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Password Hint row
    Text {
        x: 20
        y: 209
        width: 132
        horizontalAlignment: Text.AlignRight
        text: "Password Hint:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 20
        y: 227
        width: 132
        horizontalAlignment: Text.AlignRight
        text: "(Recommended)"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    Rectangle {
        x: 163
        y: 203
        width: 266
        height: 44
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            wrapMode: TextEdit.WordWrap
            text: root.passwordHint
            onTextChanged: if (root.passwordHint !== text) root.passwordHint = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Cancel button (x:217.5 y:276 w:66 h:24)
    Rectangle {
        x: 217.5
        y: 276
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text { anchors.centerIn: parent; text: "Cancel"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: cancelArea; anchors.fill: parent; onClicked: root.cancelled() }
    }

    // Change Password button (x:295.5 y:276 w:132.5 h:24)
    Rectangle {
        x: 295.5
        y: 276
        width: 132.5
        height: 24
        radius: 6
        color: okArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text { anchors.centerIn: parent; text: "Change Password"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: okArea; anchors.fill: parent; onClicked: root.changePasswordRequested(root.newPassword, root.verifyPassword, root.passwordHint) }
    }
}
