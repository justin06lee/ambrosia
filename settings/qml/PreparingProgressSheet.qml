import QtQuick
import Ambrosia

// macOS 27.3 Preparing Progress Sheet — pixel-matched to KHProgressWindowController-win-424x83 (424x83pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string statusText: "Preparing..."
    property real progress: 0.0

    width: 424
    height: 83
    implicitWidth: 424
    implicitHeight: 83
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 20.5
        y: 21.5
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
    }

    Rectangle {
        id: track
        x: 20
        y: 50
        width: 362
        height: 8
        radius: 4
        color: root.dark ? "#353333" : "#f0f0f0"
        border.width: 0.5
        border.color: root.dark ? "#3d3b3b" : "#dfdfdf"
        clip: true

        Rectangle {
            x: 0.5
            y: 0.5
            width: Math.max(4, Math.round((track.width - 1) * root.progress))
            height: track.height - 1
            radius: 3.5
            color: root.progress > 0 ? Theme.accent.bg : "#aaaaaa"
        }
    }
}
