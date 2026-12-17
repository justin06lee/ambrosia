import QtQuick
import Ambrosia

// Workflow Action Show When Run options bar, pixel-matched to macOS 26
// Automator.framework AMShowWhenRun.nib (440×56 pt).
Rectangle {
    id: root

    implicitWidth: 440
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color disChk: Theme.dark ? "#292929" : "#e9e9e9"
    readonly property color disInk: Theme.dark ? "#6a6a6a" : "#9c9c9c"

    Repeater {
        model: [
            { x: 10, y: 10, label: "Ignore this action's input" },
            { x: 10, y: 32, label: "Show this action when the workflow runs" },
            { x: 254.5, y: 32, label: "Show only the selected items" }
        ]
        Item {
            x: modelData.x; y: modelData.y; width: 240; height: 14
            Rectangle { x: 0; y: 0; width: 14; height: 14; radius: 4; color: root.disChk }
            Text {
                x: 19; y: 0; height: 14
                text: modelData.label; color: root.disInk
                font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
