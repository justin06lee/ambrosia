import QtQuick
import Ambrosia

// Network Share Change Password sheet (NetAuthAgent ChangePassword, 391x212).
// Pixel-matched against macOS 26 NetAuthAgent.app (ChangePassword.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 391
    implicitHeight: 212
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string promptText: ""
    property string oldPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""

    signal cancelled()
    signal changePasswordClicked(string oldPw, string newPw)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 18
        y: 20
        width: 355
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Text {
        x: 34
        y: 60
        width: 91
        horizontalAlignment: Text.AlignRight
        text: "Old Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 130
        y: 55
        width: 242
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.oldPassword
            onTextEdited: root.oldPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 28.5
        y: 94
        width: 96.5
        horizontalAlignment: Text.AlignRight
        text: "New Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 130
        y: 89
        width: 212
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.newPassword
            onTextEdited: root.newPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 82
        y: 128
        width: 43
        horizontalAlignment: Text.AlignRight
        text: "Verify:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 130
        y: 123
        width: 242
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.verifyPassword
            onTextEdited: root.verifyPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 160.5
        y: 168
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 238.5
        y: 168
        width: 132.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Change Password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.changePasswordClicked(root.oldPassword, root.newPassword) }
    }
}
