import QtQuick
import Ambrosia

// Directory Utility loading progress sheet (MainWindow, 302x106).
// Pixel-matched against macOS 26 Directory Utility.app (MainWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 302
    implicitHeight: 106
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string message: "Loading directory information\u2026"
    property real progress: 0.01

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color trackFill: dark ? "#303030" : "#e8e8e8"
    readonly property color trackBorder: dark ? "#383838" : "#d8d8d8"

    Text {
        x: 48
        y: 20
        width: 206
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // Horizontal progress indicator (48, 62, 206x8)
    Rectangle {
        id: track
        x: 48
        y: 62
        width: 206
        height: 8
        radius: 4
        color: root.trackFill
        border.width: 0.5
        border.color: root.trackBorder
        clip: true

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4, Math.min(track.width, track.width * root.progress))
            height: 8
            radius: 4
            color: "#aaaaaa"
        }
    }
}
