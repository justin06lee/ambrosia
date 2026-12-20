import QtQuick
import Ambrosia

// Screen / Media Finishing Recording sheet, pixel-matched to macOS 27.3
// QuickTime Player.app FinishingRecordingPanel.nib (350×75 pt).
Rectangle {
    id: root

    implicitWidth: 350
    implicitHeight: 75
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property real progress: 0.0
    property string statusText: "Finishing Recording…"

    readonly property color labelInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: Theme.dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: Theme.dark ? "#454444" : "#e5e5e5"

    Text {
        x: 18; y: 11; width: 160; height: 16
        text: root.statusText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 41; width: 310; height: 8; radius: 4
        color: root.trackFill; border.width: 0.5; border.color: root.trackBorder
        clip: true
        Rectangle {
            x: 0; y: 0; width: Math.max(4, parent.width * Math.min(1, Math.max(0, root.progress))); height: 8; radius: 4
            color: root.progress > 0 ? "#0088ff" : "#aaaaaa"
        }
    }
}
