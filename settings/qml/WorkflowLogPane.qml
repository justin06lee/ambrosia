import QtQuick
import Ambrosia

// Automator Workflow Log table pane, pixel-matched to macOS 26
// Automator.app AMLogView.nib (486×278 pt).
Rectangle {
    id: root

    implicitWidth: 486
    implicitHeight: 278
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#ffffff"

    property var entries: []

    readonly property color headerInk: Theme.dark ? "#ffffff" : "#5c5c5c"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color headerShadow: "#2e2e2e"
    readonly property color headerSepFull: Theme.dark ? "#222222" : "#e5e5e5"
    readonly property color headerSepTick: Theme.dark ? "#464646" : "#cbcbcb"
    readonly property color stripeBg: Theme.dark ? "#292929" : "#f4f5f5"
    readonly property color gridEven: Theme.dark ? "#393939" : "#e5e5e5"
    readonly property color gridOdd: Theme.dark ? "#434343" : "#dbdcdc"

    // Header bar (0,0 486×28)
    Text {
        x: 29.5; y: 6; height: 16
        text: "Log"; color: root.headerInk
        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle { x: 371; y: 0; width: 1; height: 27; color: root.headerSepFull }
    Rectangle { x: 371; y: 5.5; width: 1; height: 16; color: root.headerSepTick }
    Text {
        x: 377.5; y: 6; height: 16
        text: "Duration"; color: root.headerInk
        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle { x: 0; y: 27; width: root.width; height: 1; color: root.headerLine }
    Rectangle { visible: Theme.dark; x: 0; y: 28; width: root.width; height: 0.5; color: root.headerShadow }

    // Body vertical column gridline on base rows
    Rectangle { x: 371; y: 28; width: 1; height: root.height - 28; color: root.gridEven }

    // Inset-rounded alternating stripes (y=52, step=38, h=19, radius=6)
    Repeater {
        model: 6
        Rectangle {
            x: 10; y: 52 + index * 38; width: 466; height: 19; radius: 6
            color: root.stripeBg
            Rectangle { x: 361; y: 0; width: 1; height: parent.height; color: root.gridOdd }
        }
    }
}
