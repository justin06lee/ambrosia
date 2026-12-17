import QtQuick
import Ambrosia

// Directory Utility Loading Progress sheet, pixel-matched to macOS 26
// Directory Utility.app MainWindow.nib (302×106 pt).
Rectangle {
    id: root

    implicitWidth: 302
    implicitHeight: 106
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: "Loading directory information\u2026"
    property real progress: 0.0

    Text {
        x: 50; y: 20; width: 206; height: 16
        text: root.message
        color: Theme.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Regular progress bar (48,62 206×8, radius 4)
    Rectangle {
        x: 48; y: 62; width: 206; height: 8; radius: 4
        color: Theme.dark ? "#303030" : "#e8e8e8"
        border.width: 0.5
        border.color: Theme.dark ? "#383838" : "#d8d8d8"
        clip: true
        Rectangle {
            x: 0; y: 0; height: 8; radius: 4
            width: root.progress > 0 ? Math.max(8, Math.min(206, 206 * root.progress)) : 4
            color: root.progress > 0 ? "#0a84ff" : "#aaaaaa"
        }
    }
}
