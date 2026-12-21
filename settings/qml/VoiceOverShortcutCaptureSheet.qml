import QtQuick
import Ambrosia

// VoiceOver Utility Keyboard Shortcut Capture sheet (KeyboardCaptureWindow, 480x120).
// Pixel-matched against macOS 27.3 VoiceOver Utility.app (KeyboardCaptureWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string promptText: "Press the desired keyboard shortcut now\u2026"
    property bool spinning: true

    signal cancelled()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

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
                required property int index
                x: 7.2
                y: 0.5
                width: 1.6
                height: 4.5
                radius: 0.8
                readonly property var dkSpokes: ["#605f5f", "#565555", "#4c4a4a", "#424040", "#393737", "#323030", "#2d2b2b", "#2b2929"]
                readonly property var ltSpokes: ["#b9b9b9", "#c5c5c5", "#d0d0d0", "#dadada", "#e3e3e3", "#ebebeb", "#f2f2f2", "#f7f7f7"]
                color: root.dark ? dkSpokes[index] : ltSpokes[index]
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
