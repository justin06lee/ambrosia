import QtQuick
import Ambrosia 1.0

// macOS 27.3 AppleScriptKit.framework ASKDisplayDialog.nib (442x143)
// Standard AppleScript "display dialog" alert with optional text input and up to three buttons.
Item {
    id: root
    implicitWidth: 442
    implicitHeight: 143
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string promptText: ""
    property string inputText: ""
    property string leftButtonText: "No"
    property string cancelButtonText: "Cancel"
    property string okButtonText: "OK"

    signal leftClicked(string value)
    signal cancelled()
    signal accepted(string value)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 64x64 sky-blue folder icon with shortcut badge
    Canvas {
        x: 20
        y: 15
        width: 64
        height: 64
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.antialiasing = true

            var backGrad = ctx.createLinearGradient(0, 8, 0, 52)
            backGrad.addColorStop(0, "#4eb4f5")
            backGrad.addColorStop(1, "#359be2")
            ctx.fillStyle = backGrad
            ctx.beginPath()
            ctx.moveTo(6, 12)
            ctx.quadraticCurveTo(6, 8, 10, 8)
            ctx.lineTo(23, 8)
            ctx.quadraticCurveTo(26, 8, 28, 11)
            ctx.lineTo(30, 13)
            ctx.lineTo(54, 13)
            ctx.quadraticCurveTo(58, 13, 58, 17)
            ctx.lineTo(58, 50)
            ctx.quadraticCurveTo(58, 54, 54, 54)
            ctx.lineTo(10, 54)
            ctx.quadraticCurveTo(6, 54, 6, 50)
            ctx.closePath()
            ctx.fill()

            var frontGrad = ctx.createLinearGradient(0, 17, 0, 54)
            frontGrad.addColorStop(0, "#6dc8fb")
            frontGrad.addColorStop(0.55, "#59bbf7")
            frontGrad.addColorStop(1, "#44a8ee")
            ctx.fillStyle = frontGrad
            ctx.beginPath()
            ctx.moveTo(6, 21)
            ctx.quadraticCurveTo(6, 17, 10, 17)
            ctx.lineTo(54, 17)
            ctx.quadraticCurveTo(58, 17, 58, 21)
            ctx.lineTo(58, 50)
            ctx.quadraticCurveTo(58, 54, 54, 54)
            ctx.lineTo(10, 54)
            ctx.quadraticCurveTo(6, 54, 6, 50)
            ctx.closePath()
            ctx.fill()

            ctx.fillStyle = "#e7e7e7"
            ctx.beginPath()
            ctx.arc(13, 53, 8.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = "rgba(0,0,0,0.18)"
            ctx.lineWidth = 0.75
            ctx.stroke()

            ctx.fillStyle = "#161616"
            ctx.beginPath()
            ctx.moveTo(10.2, 56.5)
            ctx.quadraticCurveTo(10.2, 51.8, 14.0, 51.5)
            ctx.lineTo(14.0, 49.4)
            ctx.lineTo(17.5, 52.3)
            ctx.lineTo(14.0, 55.2)
            ctx.lineTo(14.0, 53.3)
            ctx.quadraticCurveTo(11.8, 53.4, 11.4, 56.5)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 102
        y: 15
        width: 322
        height: 36
        text: root.promptText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    // Text input field (outer border x=103..423, y=58..82)
    Rectangle {
        x: 103
        y: 58
        width: 320
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.inputText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            clip: true
            onTextChanged: root.inputText = text
            onAccepted: root.accepted(root.inputText)
        }
    }

    Rectangle {
        x: 104
        y: 99
        width: 78
        height: 24
        radius: 6
        color: leftMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.leftButtonText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: leftMa
            anchors.fill: parent
            onClicked: root.leftClicked(root.inputText)
        }
    }

    Rectangle {
        x: 254
        y: 99
        width: 78
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.cancelButtonText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 344
        y: 99
        width: 78
        height: 24
        radius: 6
        color: okMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.okButtonText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted(root.inputText)
        }
    }
}
