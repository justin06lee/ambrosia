// DeviceBackupChangePasswordSheet.qml — macOS 27.3 Finder Change Device Backup Password sheet
// Nib: AMPDevices.framework/DeviceBackupChangePasswordViewController.nib (450×244 pt)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 450
    implicitHeight: 244
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string oldPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""
    property bool rememberInKeychain: true
    signal cancelClicked()
    signal setPasswordClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"

    Text {
        x: 0; y: 21; width: 450; height: 16
        text: "Enter a password to protect your device"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 20; y: 56; width: 119; height: 16
        text: "Old Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 151; y: 55; width: 280; height: 18; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.oldPassword
            onTextChanged: root.oldPassword = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    Text {
        x: 20; y: 90.5; width: 119; height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 151; y: 86; width: 280; height: 25; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.newPassword
            onTextChanged: root.newPassword = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    Text {
        x: 20; y: 129; width: 119; height: 16
        text: "Verify Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 151; y: 124; width: 280; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.verifyPassword
            onTextChanged: root.verifyPassword = text
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Checkbox: Remember this password in my keychain
    Rectangle {
        x: 91.5; y: 164; width: 16; height: 16; radius: 4.5
        color: root.rememberInKeychain ? root.cbOnFill : root.cbOffFill

        Canvas {
            id: keychainCheck
            anchors.fill: parent
            visible: root.rememberInKeychain
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.checkInk
                ctx.lineWidth = 1.85
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2)
                ctx.lineTo(6.8, 11.4)
                ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { keychainCheck.requestPaint() }
            }
        }
    }
    Text {
        x: 114.5; y: 164; height: 16
        text: "Remember this password in my keychain"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.ctrlInk
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        x: 91; y: 162; width: 270; height: 20
        onClicked: {
            root.rememberInKeychain = !root.rememberInKeychain
            keychainCheck.requestPaint()
        }
    }

    Rectangle {
        x: 203; y: 200; width: 106; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 324; y: 200; width: 106; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Set Password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.setPasswordClicked() }
    }
}
