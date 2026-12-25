// ShortcutCaptureSheet.qml — Keyboard shortcut capture listening sheet
// Nib: macOS 27.3 VoiceOver Utility.app/KeyboardCaptureWindow (480x120)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool listening: true

    signal cancelClicked()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedFill: dark ? "#4c4b4b" : "#dedede"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color spinInk: dark ? "#605f5f" : "#b9b9b9"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 79.5; y: 32
        text: "Press the desired keyboard shortcut now\u2026"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelText
        renderType: Text.NativeRendering
    }

    Canvas {
        id: capSpin
        x: 387; y: 32; width: 16; height: 16
        visible: root.listening
        Connections {
            target: root
            function onDarkChanged() { capSpin.requestPaint() }
        }
        onPaint: {
            const ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.save()
            ctx.translate(8, 8)
            ctx.strokeStyle = root.spinInk
            ctx.lineWidth = 1.6
            ctx.lineCap = "round"
            for (let i = 0; i < 8; i++) {
                ctx.save()
                ctx.rotate(i * Math.PI / 4)
                ctx.beginPath()
                ctx.moveTo(0, -3.5)
                ctx.lineTo(0, -6.8)
                ctx.stroke()
                ctx.restore()
            }
            ctx.restore()
        }
    }

    Rectangle {
        x: 189.5; y: 72; width: 101; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressedFill : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel (Esc)"
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            color: root.btnText
            renderType: Text.NativeRendering
        }
        MouseArea { id: cancelMa; anchors.fill: parent; onClicked: root.cancelClicked() }
    }
}
