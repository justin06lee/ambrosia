// LoginAppleAccountResetPopover.qml — Login screen Apple Account password reset popover
// Reference: macOS 26 LUIAppleIDPopoverPortrait-view-260x286 (opaque 260x274)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 260
    implicitHeight: 274
    width: implicitWidth
    height: implicitHeight

    property string appleAccount: ""
    property string password: ""

    signal resetRequested(string appleAccount, string password)
    signal cancelled()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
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
        property bool secret: false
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
        text: "You can reset your account password using your Apple Account credentials."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.textColor
    }

    Text {
        x: 16
        y: 90
        text: "Apple Account:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.textColor
    }
    InputBox {
        y: 107
        text: root.appleAccount
        onTextChanged: root.appleAccount = text
    }

    Text {
        x: 16
        y: 140
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.textColor
    }
    InputBox {
        y: 157
        secret: true
        text: root.password
        onTextChanged: root.password = text
    }

    Rectangle {
        x: 16
        y: 198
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
            onClicked: root.resetRequested(root.appleAccount, root.password)
        }
    }

    Rectangle {
        x: 16
        y: 230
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
