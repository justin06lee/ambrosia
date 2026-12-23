// TotpSetupKeySheet.qml — macOS 27.3 Passwords/Safari Set Up Verification Code (TOTP) setup key sheet
// Nib: Safari.framework/AccountDetailTOTPSecretEntryViewController.nib (408x143)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 408
    implicitHeight: 143
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string setupKey: ""
    property string captionText: matchNib
                                 ? "<< explanatory text; do not localize>>"
                                 : "Enter the setup key provided by the website or app."

    signal cancelled()
    signal accepted(string key)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color secondaryColor: dark ? "#d2d2d2" : "#404040"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    color: bgColor

    Text {
        x: 18; y: 20
        text: "Set Up Verification Code"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.labelColor
    }

    Text {
        x: 52.5; y: 48; width: 69.5
        horizontalAlignment: Text.AlignRight
        text: "Setup Key:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.secondaryColor
    }

    Canvas {
        id: keyField
        x: 127; y: 43; width: 262; height: 26
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldFill
            ctx.strokeStyle = root.fieldBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, 261.0, 25.0, 6.5, 6.5)
            ctx.fill()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { keyField.requestPaint() }
        }

        TextInput {
            x: 6; y: 5; width: 250; height: 16
            text: root.setupKey
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
            onTextChanged: root.setupKey = text
        }
    }

    Text {
        x: 126; y: 76; width: 264
        text: root.captionText
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.secondaryColor
    }

    Rectangle {
        x: 244; y: 99; width: 66; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 322; y: 99; width: 66; height: 24; radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted(root.setupKey)
        }
    }
}
