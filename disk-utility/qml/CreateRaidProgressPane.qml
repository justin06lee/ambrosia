import QtQuick
import Ambrosia

// Disk Utility RAID Assistant creation progress pane, pixel-matched to
// macOS 27.3's SUCreateRAIDProgressController.nib (485×321 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property real progress: 0.0   // 0..1
    property string statusText: ""

    width: 485
    height: 321
    color: dark ? "#272727" : "#ffffff"

    Rectangle {
        x: 20
        y: 156.5
        width: 445
        height: 8
        radius: 4
        color: root.dark ? "#474747" : "#e5e5e5"
        clip: true

        Rectangle {
            x: 0.5
            y: 0.5
            width: parent.width - 1
            height: parent.height - 1
            radius: 3.5
            color: root.dark ? "#3e3e3e" : "#f3f3f3"
        }

        Item {
            x: 0
            y: 0
            width: Math.max(4, Math.min(parent.width, Math.round(parent.width * root.progress)))
            height: parent.height
            clip: true
            Rectangle {
                width: Math.max(8, parent.width)
                height: parent.height
                radius: 4
                color: root.progress > 0 ? (Theme.accentName === "blue" ? (root.dark ? "#0a84ff" : "#007aff") : Theme.accent.bg) : "#aaaaaa"
            }
        }
    }

    Text {
        visible: root.statusText.length > 0
        x: 20
        y: 178.5
        width: 445
        text: root.statusText
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }
}
