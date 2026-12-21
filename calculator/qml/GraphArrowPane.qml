import QtQuick
import Ambrosia

// Grapher Arrow inspector pane, pixel-matched to macOS 27.3
// Grapher Arrow.nib (198×331 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 198
    implicitHeight: 331
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool activeControls: false
    property real arrowSize: 2.0 / 6.0
    property real arrowWidth: 2.0 / 4.0

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color trackFill: activeControls ? "#0d7eff" : (dark ? "#565454" : "#c5c5c5")
    readonly property color tickInk: dark ? "#666666" : "#c9c9c9"
    readonly property color boxFill: dark ? "#2b2929" : "#f7f7f7"

    // Arrow presets table (10,10 178×112)
    Rectangle {
        x: 10; y: 10; width: 178; height: 112
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder
    }

    // Size row (8,132 label + 49.5,130 small ticked slider)
    Text {
        x: 10; y: 132; width: 38; height: 14
        text: "Size:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Item {
        x: 49.5; y: 130; width: 138.5; height: 18
        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: 48; height: 4; radius: 2; color: root.trackFill }
        Repeater {
            model: [4, 25.5, 47, 68.5, 90, 111.5, 133]
            Rectangle { x: modelData; y: 14.5; width: 1.5; height: 2.5; radius: 0.75; color: root.tickInk }
        }
        Rectangle {
            x: 43; y: 0; width: 10; height: 18; radius: 5; color: "#ffffff"
            border.width: root.dark ? 0 : 0.5; border.color: "#d4d4d4"
        }
    }

    // Width row (8,158 label + 49.5,156 small ticked slider)
    Text {
        x: 10; y: 158; width: 38; height: 14
        text: "Width:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Item {
        x: 49.5; y: 156; width: 138.5; height: 18
        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: 69.5; height: 4; radius: 2; color: root.trackFill }
        Repeater {
            model: [4, 36.25, 68.5, 100.75, 133]
            Rectangle { x: modelData; y: 14.5; width: 1.5; height: 2.5; radius: 0.75; color: root.tickInk }
        }
        Rectangle {
            x: 64.5; y: 0; width: 10; height: 18; radius: 5; color: "#ffffff"
            border.width: root.dark ? 0 : 0.5; border.color: "#d4d4d4"
        }
    }

    // Sample group box (title 17,182 + box 10,196 178×73 radius 10)
    Text {
        x: 19; y: 182; width: 60; height: 16
        text: "Sample"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 10; y: 196; width: 178; height: 73; radius: 10
        color: root.boxFill
    }
}
