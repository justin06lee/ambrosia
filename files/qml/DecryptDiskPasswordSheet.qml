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
    property bool activeControls: true

    property string headingText: "A password is required to turn off encryption."
    property string promptText: "Please enter the password for “^0”."
    property string passwordText: ""
    readonly property bool canSubmit: passwordText.length > 0

    signal helpClicked()
    signal cancelClicked()
    signal turnOffClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e5e5e5" : "#262626"
    readonly property color disFill: dk ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dk ? "#6d6d6d" : "#c3c3c3"
    readonly property color fieldRim: dk ? "#3f3e3e" : "#e0e0e0"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color ctrlFill: dk ? "#3b3a3a" : "#efefef"
    readonly property color ctrlPressed: dk ? "#4a4949" : "#dcdcdc"
    readonly property color primaryFill: canSubmit ? (activeControls ? "#007aff" : ctrlFill) : disFill
    readonly property color primaryInk: canSubmit ? (activeControls ? "#ffffff" : textControl) : disInk

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder emblem centered in 64x64 slot (30x24.5 pt at 37, 40)
    Canvas {
        x: 36
        y: 39
        width: 32
        height: 27
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var bg = ctx.createLinearGradient(0, 1, 0, 25)
            bg.addColorStop(0.0, "#66cdf8")
            bg.addColorStop(1.0, "#31a6e6")
            ctx.fillStyle = bg
            ctx.beginPath()
            ctx.moveTo(1, 3.5); ctx.quadraticCurveTo(1, 1, 3.5, 1)
            ctx.lineTo(10.5, 1); ctx.quadraticCurveTo(12.2, 1, 13.4, 2.5)
            ctx.lineTo(14.6, 3.8); ctx.lineTo(28.5, 3.8)
            ctx.quadraticCurveTo(31, 3.8, 31, 6.3); ctx.lineTo(31, 22.8)
            ctx.quadraticCurveTo(31, 25.3, 28.5, 25.3); ctx.lineTo(3.5, 25.3)
            ctx.quadraticCurveTo(1, 25.3, 1, 22.8); ctx.closePath()
            ctx.fill()

            var fg = ctx.createLinearGradient(0, 5.5, 0, 25.3)
            fg.addColorStop(0.0, "#7bd8fc")
            fg.addColorStop(1.0, "#3eb6f0")
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.roundedRect(1, 5.5, 30, 19.8, 2.8, 2.8)
            ctx.fill()
        }
    }

    Text {
        x: 103
        y: 20.5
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
        y: 77.5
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
        radius: 7
        color: root.fieldRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 6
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
            anchors.verticalCenterOffset: 0.5
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 15
            font.weight: Font.Medium
            font.variableAxes: ({ "opsz": 15 })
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
        radius: 7
        color: cancelMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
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
        radius: 7
        color: offMa.pressed && root.canSubmit ? (root.activeControls ? "#0066d6" : root.ctrlPressed) : root.primaryFill

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Turn Off Encryption"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.primaryInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: offMa
            anchors.fill: parent
            enabled: root.canSubmit
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.turnOffClicked()
        }
    }
}
