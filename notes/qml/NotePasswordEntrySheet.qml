import QtQuick
import Ambrosia

// macOS 27.3 NotesUI.framework ICMPasswordEntrySheetViewController.nib (480x185):
// Locked note password entry prompt with metallic gear emblem, password field, Reset Password..., Cancel, and OK.
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 185

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: "Password protect this note?"
    property string subtitleText: "Enter your Notes password"
    property string passwordText: ""
    property string hintLine: matchNib ? "Do not localize" : ""

    signal resetPasswordClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 brushed metallic 10-tooth gear emblem (x=24, y=16)
    Canvas {
        x: 24
        y: 16
        width: 64
        height: 64
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()

            var cx = 32, cy = 32
            var teeth = 10
            var rOuter = 28.5
            var rRoot = 22.0
            var rHole = 12.2

            var grad = ctx.createLinearGradient(cx, cy - rOuter, cx, cy + rOuter)
            grad.addColorStop(0.0, "#dcdcdc")
            grad.addColorStop(0.5, "#adadad")
            grad.addColorStop(1.0, "#868686")

            ctx.beginPath()
            for (var i = 0; i < teeth; i++) {
                var a0 = (i / teeth) * Math.PI * 2
                var step = (Math.PI * 2) / teeth
                var a1 = a0 + step * 0.16
                var a2 = a0 + step * 0.34
                var a3 = a0 + step * 0.66
                var a4 = a0 + step * 0.84
                if (i === 0) ctx.moveTo(cx + Math.cos(a0) * rRoot, cy + Math.sin(a0) * rRoot)
                else ctx.lineTo(cx + Math.cos(a0) * rRoot, cy + Math.sin(a0) * rRoot)
                ctx.lineTo(cx + Math.cos(a1) * rOuter, cy + Math.sin(a1) * rOuter)
                ctx.lineTo(cx + Math.cos(a2) * rOuter, cy + Math.sin(a2) * rOuter)
                ctx.lineTo(cx + Math.cos(a3) * rRoot, cy + Math.sin(a3) * rRoot)
                ctx.lineTo(cx + Math.cos(a4) * rRoot, cy + Math.sin(a4) * rRoot)
            }
            ctx.closePath()
            ctx.fillStyle = grad
            ctx.fill()
            ctx.lineWidth = 1.0
            ctx.strokeStyle = isDark ? "#5c5c5c" : "#707070"
            ctx.stroke()

            // Inner recessed hub ring
            ctx.beginPath()
            ctx.arc(cx, cy, 16.5, 0, Math.PI * 2)
            ctx.lineWidth = 1.5
            ctx.strokeStyle = "rgba(0,0,0,0.22)"
            ctx.stroke()

            // Punch out center axle hole with window background
            ctx.beginPath()
            ctx.arc(cx, cy, rHole, 0, Math.PI * 2)
            ctx.fillStyle = isDark ? "#242222" : "#ffffff"
            ctx.fill()
            ctx.lineWidth = 1.2
            ctx.strokeStyle = isDark ? "#4a4a4a" : "#808080"
            ctx.stroke()

            ctx.restore()
        }
    }

    Text {
        x: 106
        y: 17
        width: 350
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Text {
        x: 111
        y: 39
        width: 344
        text: root.subtitleText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.letterSpacing: -0.15
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Text {
        x: 104
        y: 85
        width: 64
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.letterSpacing: -0.15
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Rectangle {
        x: 176
        y: 81
        width: 284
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
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passwordText
            onTextEdited: root.passwordText = text
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    Text {
        visible: root.hintLine.length > 0
        x: 181
        y: 116
        width: 278
        text: root.hintLine
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Reset Password… button
    Rectangle {
        x: 20
        y: 141
        width: 130.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Reset Password\u2026"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            font.letterSpacing: -0.15
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.resetPasswordClicked()
        }
    }

    // Cancel button
    Rectangle {
        x: 317
        y: 141
        width: 66
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // OK button
    Rectangle {
        x: 394
        y: 141
        width: 66
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
