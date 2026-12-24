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
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool matchNib: false
    property real progress: 0.0
    property string statusText: "Finishing Recording…"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: dark ? "#454444" : "#e5e5e5"

    Text {
        x: 20.5; y: 11; width: 160; height: 16
        text: root.matchNib ? "Finishing Recording..." : root.statusText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 20; y: 41; width: 310; height: 8; radius: 4
        color: root.trackBorder
        clip: true
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 3.5
            color: root.trackFill
        }
        Rectangle {
            x: 0; y: 0; width: Math.max(4, parent.width * Math.min(1, Math.max(0, root.progress))); height: 8; radius: 4
            color: root.progress > 0 ? "#0088ff" : "#aaaaaa"
        }
    }
}
