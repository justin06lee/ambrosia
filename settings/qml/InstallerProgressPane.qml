import QtQuick
import Ambrosia

// Installer.app installation progress pane (Install, 418x330).
// Pixel-matched against macOS 27.3 Golden Gate Installer.app (Install.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 418
    implicitHeight: 330
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property real progress: 0.01
    property string statusText: ""
    property string timeRemainingText: ""

    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color fillAccent: "#aaaaaa"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"

    Text {
        visible: root.statusText.length > 0
        x: 8
        y: 114
        width: 402
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        elide: Text.ElideRight
    }

    // Horizontal NSProgressIndicator track (8, 137.5, 402x8)
    Rectangle {
        id: track
        x: 8
        y: 137.5
        width: 402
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
            color: root.fillAccent
        }
    }

    Text {
        visible: root.timeRemainingText.length > 0
        x: 8
        y: 152
        width: 402
        text: root.timeRemainingText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#9a9a9a" : "#666666"
        elide: Text.ElideRight
    }
}
