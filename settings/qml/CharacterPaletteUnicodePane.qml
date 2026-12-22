import QtQuick
import Ambrosia 1.0

// Character Palette Unicode Category split pane — macOS 27.3 Golden Gate
// CharacterPalette.app/UnicodeCategoryView.nib (374x313).
Item {
    id: root
    implicitWidth: 374
    implicitHeight: 313

    property bool dark: Theme.dark
    property bool matchNib: false

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrSep: dark ? "#464646" : "#e1e1e1"
    readonly property color hdrSepRight: dark ? "#424242" : "#e5e5e5"
    readonly property color hdrRule: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrSubRule: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color bodyColRule: dark ? "#393939" : "#e5e5e5"
    readonly property color grabberColor: dark ? "#3a3939" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top Unicode block list surface (0..65)
    Rectangle {
        x: 0
        y: 0
        width: parent.width
        height: 65
        color: root.tableBg

        // Subtle grid behind header ticks (Dark #222222, Light #e5e5e5) + crisp ticks y=6..22
        Rectangle { x: 75;  y: 0; width: 1; height: 27; color: root.dark ? "#222222" : "#ffffff" }
        Rectangle { x: 205; y: 0; width: 1; height: 27; color: root.dark ? "#222222" : "#ffffff" }
        Rectangle { x: 75;  y: 6; width: 1; height: 16; color: root.hdrSep }
        Rectangle { x: 205; y: 6; width: 1; height: 16; color: root.hdrSep }
        Rectangle { x: 350; y: 6; width: 1; height: 16; color: root.hdrSepRight }

        // Header bottom rule (y=27, h=1) + corner rule (x=361..374) + Dark sub-hairline (y=28, h=0.5)
        Rectangle { x: 0;   y: 27; width: 361; height: 1;   color: root.hdrRule }
        Rectangle { x: 361; y: 27; width: 13;  height: 1;   color: root.dark ? "#343434" : "#e5e5e5" }
        Rectangle { x: 0;   y: 28; width: parent.width; height: 0.5; color: root.hdrSubRule }

        // Body vertical column rules (y=28.5..65)
        Rectangle { x: 75;  y: 28.5; width: 1; height: 36.5; color: root.bodyColRule }
        Rectangle { x: 205; y: 28.5; width: 1; height: 36.5; color: root.bodyColRule }
    }

    // Centered split-view grabber dot (6x6 at x=184, y=66.5)
    Rectangle {
        x: 184
        y: 66.5
        width: 6
        height: 6
        radius: 3
        color: root.grabberColor
    }
}
