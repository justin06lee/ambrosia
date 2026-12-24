import QtQuick
import Ambrosia

// Finder Decrypt Disk Password Sheet (Finder.app/DecryptionPasswordSheet.nib, 430x157).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 430
    implicitHeight: 157
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string headingText: "A password is required to turn off encryption."
    property string promptText: "Please enter the password for “^0”."
    property string passwordText: ""

    signal helpClicked()
    signal cancelClicked()
    signal turnOffClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color fieldRim: dk ? "#383636" : "#d9d9d9"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 sky-blue folder+alias emblem (20, 20, 64x64)
    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var bg = ctx.createLinearGradient(0, 8, 0, 56)
            bg.addColorStop(0.0, "#5cc5f6")
            bg.addColorStop(1.0, "#2da5e4")
            ctx.fillStyle = bg
            ctx.beginPath()
            ctx.moveTo(6, 12); ctx.quadraticCurveTo(6, 8, 10, 8)
            ctx.lineTo(22, 8); ctx.quadraticCurveTo(25, 8, 27, 11)
            ctx.lineTo(29, 13); ctx.lineTo(54, 13)
            ctx.quadraticCurveTo(58, 13, 58, 17); ctx.lineTo(58, 52)
            ctx.quadraticCurveTo(58, 56, 54, 56); ctx.lineTo(10, 56)
            ctx.quadraticCurveTo(6, 56, 6, 52); ctx.closePath()
            ctx.fill()

            var fg = ctx.createLinearGradient(0, 17, 0, 56)
            fg.addColorStop(0.0, "#6fd2fb")
            fg.addColorStop(1.0, "#3cb6f0")
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.roundedRect(6, 17, 52, 39, 4, 4)
            ctx.fill()

            ctx.fillStyle = "#e8e8e8"
            ctx.beginPath()
            ctx.arc(11, 52, 7.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = "#222222"
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(9, 55); ctx.quadraticCurveTo(9, 50, 14, 50)
            ctx.moveTo(11.5, 48); ctx.lineTo(14.5, 50); ctx.lineTo(11.5, 52.5)
            ctx.stroke()
        }
    }

    Text {
        x: 103
        y: 20
        width: 309
        height: 16
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 103
        y: 44
        width: 309
        height: 14
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text {
        x: 103
        y: 77
        width: 66
        height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 171
        y: 72
        width: 240
        height: 26
        radius: 6
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 5
            color: root.fieldFill

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                text: root.passwordText
                onTextEdited: root.passwordText = text
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ "opsz": 13 })
                color: root.textPrimary
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                renderType: Text.NativeRendering
            }
        }
    }

    // Circular ? help button (20, 113, 24x24)
    Rectangle {
        x: 20
        y: 113
        width: 24
        height: 24
        radius: 12
        color: helpMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 14 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpClicked()
        }
    }

    // Cancel (189, 113, 66x24)
    Rectangle {
        x: 189
        y: 113
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelClicked()
        }
    }

    // Turn Off Encryption (267, 113, 143x24)
    Rectangle {
        x: 267
        y: 113
        width: 143
        height: 24
        radius: 6
        color: offMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Turn Off Encryption"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: offMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.turnOffClicked()
        }
    }
}
