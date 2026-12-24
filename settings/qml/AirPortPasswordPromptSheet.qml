import QtQuick
import Ambrosia

// AirPort Utility Single Password Prompt Sheet (SinglePasswordDialog.nib, 426x132).
// Pixel-matched against macOS 27.3 Golden Gate AirPort Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 426
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string promptText: "Multiline Label"
    property string passwordText: ""
    property bool okEnabled: passwordText.length > 0

    signal cancelled()
    signal accepted(string password)

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color textDisabled: dk ? "#6a6969" : "#b8b8b8"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dk ? "#444242" : "#dadada"
    readonly property color btnDisabled: dk ? "#2d2b2b" : "#f5f5f5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 386
        height: 16
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
    }

    Text {
        x: 19
        y: 48
        width: 60.5
        height: 16
        text: "Password"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 83.5
        y: 43
        width: 323.5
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
            Accessible.passwordEdit: true
            text: root.passwordText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.passwordText = text
            onAccepted: if (root.okEnabled) root.accepted(root.passwordText)
        }
    }

    Rectangle {
        x: 262
        y: 89
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 340
        y: 89
        width: 66
        height: 24
        radius: 6
        color: !root.okEnabled ? root.btnDisabled
            : (okMa.pressed ? root.btnPressed : root.btnFill)

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.okEnabled ? root.textControl : root.textDisabled
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            enabled: root.okEnabled
            onClicked: root.accepted(root.passwordText)
        }
    }
}
