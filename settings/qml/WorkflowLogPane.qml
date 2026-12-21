import QtQuick
import Ambrosia

// Automator Workflow Log table pane, pixel-matched to macOS 27.3
// Automator.app AMLogView.nib (486×278 pt).
Rectangle {
    id: root

    implicitWidth: 486
    implicitHeight: 278
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#1e1e1e" : "#ffffff"

    property var entries: []

    readonly property color headerInk: dark ? "#fafafa" : "#5c5c5c"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerShadow: dark ? "#323232" : "#e8e8e8"
    readonly property color headerSepFull: dark ? "#232323" : "#fcfcfc"
    readonly property color headerSepTick: dark ? "#494949" : "#e1e1e1"
    readonly property color stripeBg: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color gridEven: dark ? "#404040" : "#e8e8e8"
    readonly property color gridOdd: dark ? "#4a4a4a" : "#dedfdf"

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
    Rectangle { x: 0; y: 28; width: root.width; height: 0.5; color: root.headerShadow }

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
