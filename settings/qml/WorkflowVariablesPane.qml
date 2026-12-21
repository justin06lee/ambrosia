import QtQuick
import Ambrosia

// Automator Workflow Variables table pane, pixel-matched to macOS 27.3
// Automator.app AMVariables.nib (486×278 pt).
Rectangle {
    id: root

    implicitWidth: 486
    implicitHeight: 278
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#1e1e1e" : "#ffffff"

    property var variables: []

    readonly property color headerInk: dark ? "#fafafa" : "#5c5c5c"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerShadow: dark ? "#323232" : "#e8e8e8"
    readonly property color stripeBg: dark ? "#2c2c2c" : "#f4f5f5"

    // Header bar (0,0 486×28)
    Text {
        x: 20; y: 6; height: 16
        text: "Variable"; color: root.headerInk
        font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle { x: 0; y: 27; width: root.width; height: 1; color: root.headerLine }
    Rectangle { x: 0; y: 28; width: root.width; height: 0.5; color: root.headerShadow }

    // Inset-rounded alternating stripes (y=57, step=38, h=19, radius=6)
    Repeater {
        model: 6
        Rectangle {
            x: 10; y: 57 + index * 38; width: 466; height: 19; radius: 6
            color: root.stripeBg
        }
    }
}
