import QtQuick
import Ambrosia

// Directory Utility loading progress sheet (MainWindow, 302x106).
// Pixel-matched against macOS 27.3 Directory Utility.app (MainWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 302
    implicitHeight: 106
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string message: "Loading directory information..."
    property real progress: 0.01

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"

    Text {
        x: 50.5
        y: 21.5
        width: 206
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        renderType: Text.QtRendering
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
