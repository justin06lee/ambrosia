import QtQuick
import Ambrosia

// Directory Utility loading progress sheet (MainWindow, 302x106).
// Pixel-matched against macOS 27.3 Directory Utility.app (MainWindow.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 302
    implicitHeight: 105
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string message: "Loading directory information..."
    property real progress: 0.01

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: dark ? "#454444" : "#e5e5e5"

    Text {
        x: 50.5
        y: 20.5
        width: 206
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelText
        renderType: Text.NativeRendering
    }

    // Horizontal progress indicator (48, 62, 206x8)
    Rectangle {
        id: track
        x: 48
        y: 61
        width: 206
        height: 8
        radius: 4
        color: root.trackFill
        border.width: 0.5
        border.color: root.trackBorder
        clip: true

        Rectangle {
            x: root.progress > 0.02 ? 0 : -4
            y: 0
            width: root.progress > 0.02 ? Math.max(8, Math.min(track.width, track.width * root.progress)) : 8
            height: 8
            radius: 4
            color: root.progress > 0.02 ? Theme.accent.bg : (root.dark ? "#767575" : "#a8a8a8")
        }
    }
}
