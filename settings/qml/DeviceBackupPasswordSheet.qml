import QtQuick
import Ambrosia

// Finder Encrypted Device Backup Password sheet (DeviceBackupEnterPasswordViewController-view-450x244, 450x253pt).
// Measured against macOS 26 AMPDevices DeviceBackupEnterPasswordViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 450
    implicitHeight: 253
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string userName: ""
    property string password: ""
    property string verifyPassword: ""
    property bool rememberInKeychain: true

    signal cancelRequested()
    signal setPasswordRequested(string password)

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color checkChecked: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkUnchecked: dark ? "#343434" : "#dedede"
    readonly property color checkGlyph: dark ? "#e1e1e1" : "#202020"
    readonly property color checkText: dark ? "#dddddd" : "#262626"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPress: dark ? "#3b3b3b" : "#d6d6d6"
    readonly property color btnText: dark ? "#dfdfdf" : "#1d1d1d"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Enter a password to protect your device"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // Row 1: User Name
    Text {
        x: 18
        y: 56
        width: 122
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "User Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }
    Rectangle {
        x: 151
        y: 55
        width: 280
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
            text: root.userName
            onTextChanged: root.userName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            clip: true
        }
    }

    // Row 2: Password
    Text {
        x: 18
        y: 95
        width: 122
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }
    Rectangle {
        x: 151
        y: 94
        width: 280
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
            text: root.password
            onTextChanged: root.password = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            clip: true
        }
    }

    // Row 3: Verify Password
    Text {
        x: 18
        y: 134
        width: 122
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Verify Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }
    Rectangle {
        x: 151
        y: 133
        width: 280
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
            onTextChanged: root.verifyPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            clip: true
        }
    }

    // Remember in keychain checkbox (91.5, 173, 16x16)
    Rectangle {
        x: 91.5
        y: 173
        width: 16
        height: 16
        radius: 4.5
        color: root.rememberInKeychain ? root.checkChecked : root.checkUnchecked

        Canvas {
            id: bakChk
            anchors.fill: parent
            visible: root.rememberInKeychain
            property color glyphColor: root.checkGlyph
            onGlyphColorChanged: requestPaint()
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = glyphColor;
                ctx.lineWidth = 1.8;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(3.6, 8.2);
                ctx.lineTo(6.6, 11.4);
                ctx.lineTo(12.2, 4.6);
                ctx.stroke();
            }
        }
    }

    Text {
        x: 113.5
        y: 173
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Remember this password in my keychain"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.checkText
    }

    MouseArea {
        x: 91.5; y: 171; width: 270; height: 20
        onClicked: root.rememberInKeychain = !root.rememberInKeychain
    }

    Rectangle {
        x: 203
        y: 209
        width: 106
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelRequested()
        }
    }

    Rectangle {
        x: 324
        y: 209
        width: 106
        height: 24
        radius: 6
        color: setMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Set Password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: setMa
            anchors.fill: parent
            onClicked: root.setPasswordRequested(root.password)
        }
    }
}
