import QtQuick
import Ambrosia

// ImageKit 3×3 Effects Filter Grid panel, pixel-matched to macOS 27.3
// ImageKit.framework IKImageEffectsView.nib (320×346 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 320
    implicitHeight: 346
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property var labels: ["#1", "#2", "#3", "#4", "#5", "#6", "#7", "#8", "#9"]

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"

    Repeater {
        model: root.labels
        Text {
            x: 15 + (index % 3) * 98
            y: 98 + Math.floor(index / 3) * 115
            width: 94; height: 14
            text: modelData; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
    }
}
