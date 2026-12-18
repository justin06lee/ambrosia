// ShortcutCaptureSheet.qml — Keyboard shortcut capture listening sheet
// Nib: VoiceOver Utility.app/KeyboardCaptureWindow-win-480x120 (480x120)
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

    readonly property color windowBg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color spinInk: dark ? "#5c5c5c" : "#b2b2b2"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 79.5; y: 32
        text: "Press the desired keyboard shortcut now\u2026"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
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
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel (Esc)"
            font.family: Theme.uiFont; font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }
}
