// PasswordAutoFillConfirmDialog.qml — macOS 27.3 Passwords AutoFill save password confirmation dialog
// Nib: PasswordManagerUI.framework/PMAutoFillUsernameConfirmationDialog.nib (261x300)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 261
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string titleText: matchNib ? "This is the title text." : "Save Password?"
    property string detailText: matchNib ? "This is the detail text." : "Confirm your user name to save this password."
    property string userName: ""
    property string passwordText: ""

    signal notNowClicked()
    signal savePasswordClicked(string user, string pass)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderColor: dark ? "#9a9a9a" : "#8c8c8c"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    color: bgColor

    component FieldBox: Canvas {
        id: fb
        width: 233; height: 26
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldFill
            ctx.strokeStyle = root.fieldBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, 232.0, 25.0, 6.5, 6.5)
            ctx.fill()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { fb.requestPaint() }
        }
    }

    Text {
        x: 18; y: 100; width: 221
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 18; y: 152; width: 221
        text: root.detailText
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    FieldBox {
        x: 14; y: 183
        Text {
            visible: root.userName.length === 0
            x: 7; y: 5
            text: "User Name"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderColor
        }
        TextInput {
            x: 7; y: 5; width: 219; height: 16
            text: root.userName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
            onTextChanged: root.userName = text
        }
    }

    FieldBox {
        x: 14; y: 217
        TextInput {
            x: 7; y: 5; width: 219; height: 16
            text: root.passwordText
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
            onTextChanged: root.passwordText = text
        }
    }

    // Pill-shaped 28pt action buttons (r=14)
    Rectangle {
        x: 16; y: 256; width: 102; height: 28; radius: 14
        color: notNowMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Not Now"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: notNowMa
            anchors.fill: parent
            onClicked: root.notNowClicked()
        }
    }

    Rectangle {
        x: 126; y: 256; width: 119; height: 28; radius: 14
        color: saveMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Save Password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: saveMa
            anchors.fill: parent
            onClicked: root.savePasswordClicked(root.userName, root.passwordText)
        }
    }
}
