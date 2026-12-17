import QtQuick
import Ambrosia

// VoiceOver Utility Keyboard Shortcut Capture sheet (KeyboardCaptureWindow, 480x120).
// Pixel-matched against macOS 26 VoiceOver Utility.app (KeyboardCaptureWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string promptText: "Press the desired keyboard shortcut now\u2026"
    property bool spinning: true

    signal cancelled()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Text {
        x: 79.5
        y: 32
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // 8-spoke macOS indeterminate spinner (387, 32, 16x16)
    Item {
        x: 387
        y: 32
        width: 16
        height: 16
        visible: root.spinning

        Repeater {
            model: 8
            Rectangle {
                x: 7.2
                y: 0.5
                width: 1.6
                height: 4.5
                radius: 0.8
                color: root.dark ? "#7a7a7a" : "#808080"
                opacity: 0.35 + (index / 8.0) * 0.65
                transform: Rotation {
                    origin.x: 0.8
                    origin.y: 7.5
                    angle: index * 45
                }
            }
        }
    }

    // Cancel (Esc) button (189.5, 72, 101x24)
    Rectangle {
        x: 189.5
        y: 72
        width: 101
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel (Esc)"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }
}
