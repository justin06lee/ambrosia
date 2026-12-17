import QtQuick
import Ambrosia

// Disk Utility RAID Assistant creation progress pane, pixel-matched to
// macOS 26's SUCreateRAIDProgressController.nib (485×321 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property real progress: 0.0   // 0..1
    property string statusText: ""

    width: 485
    height: 321
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Rectangle {
        x: 20
        y: 156.5
        width: 445
        height: 8
        radius: 4
        color: root.dark ? "#303030" : "#e8e8e8"
        clip: true

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4, Math.min(parent.width, parent.width * root.progress))
            height: parent.height
            radius: 4
            color: root.progress > 0 ? (root.dark ? "#0a84ff" : "#007aff") : "#aaaaaa"
        }
    }

    Text {
        visible: root.statusText.length > 0
        x: 20
        y: 178.5
        width: 445
        text: root.statusText
        color: root.dark ? "#e0e0e0" : "#222222"
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }
}
