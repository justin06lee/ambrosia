import QtQuick
import Ambrosia

// Audio MIDI Setup Core Audio Version window, pixel-matched to macOS 27.3
// Audio MIDI Setup.app CAVersionWC.nib (342×320 pt).
Rectangle {
    id: root

    implicitWidth: 342
    implicitHeight: 320
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color hdrBorder: dark ? "#242424" : "#fcfcfc"
    readonly property color botBorder: dark ? "#414040" : "#eaeaea"
    readonly property color hdrInk: dark ? "#ffffff" : "#343434"
    readonly property color hdrLine: dark ? "#393939" : "#e5e5e5"
    readonly property color hdrShadow: dark ? "#343434" : "#eaeaea"
    readonly property color tickCol: dark ? "#414141" : "#e5e5e5"
    readonly property color stripeBg: dark ? "#2d2d2d" : "#f4f5f5"

    // Top Core Audio Bundle table (10,9 322×146.5)
    Rectangle {
        x: 10; y: 9; width: 322; height: 146.5
        color: root.boxBorder
        // macOS 27.3 NSTableHeaderView top & left bezel tint
        Rectangle { x: 0; y: 0; width: parent.width - 1; height: 1; color: root.hdrBorder }
        Rectangle { x: 0; y: 0; width: 1; height: 29; color: root.hdrBorder }
        Item {
            x: 1; y: 1; width: 320; height: 144.5
            clip: true
            Rectangle { anchors.fill: parent; color: root.boxBg }
            Text {
                x: 10; y: 6; height: 16
                text: "Core Audio Bundle"; color: root.hdrInk
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 211; y: 6; height: 16
                text: "Version"; color: root.hdrInk
                font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: 205; y: 6; width: 1; height: 16; color: root.tickCol }
            Rectangle { x: 288; y: 6; width: 1; height: 16; color: root.tickCol }
            Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.hdrLine }
            Rectangle { x: 0; y: 28; width: parent.width; height: 0.5; color: root.hdrShadow }
            Repeater {
                model: 4
                Rectangle {
                    x: 0; y: 44 + index * 32; width: parent.width; height: 16
                    color: root.stripeBg
                }
            }
        }
    }

    // Bottom details text box (10,163.5 322×146.5)
    Rectangle {
        x: 10; y: 163.5; width: 322; height: 146.5
        color: root.boxBg; border.width: 1; border.color: root.botBorder
        // macOS 27.3 NSScrollView vertical scroller gutter (x=318..330.5)
        Rectangle {
            x: parent.width - 14; y: 1; width: 13; height: parent.height - 2
            color: root.color
        }
    }
}
