import QtQuick
import Ambrosia

// Activity Monitor GPU / Processing Unit History pane (⌘4), pixel-matched
// to macOS 27.3's ProcessingUnitHistory.nib (300×250 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property var units: []  // optional array of { name: string, samples: [0..1] }

    width: 300
    height: 250
    color: dark ? "#282828" : "#f0f0f0"

    Column {
        x: 6
        y: 6
        width: root.width - 12
        height: root.height - 12
        spacing: 6

        Repeater {
            model: root.units
            Rectangle {
                width: parent.width
                height: (parent.height - Math.max(0, root.units.length - 1) * 6) / Math.max(1, root.units.length)
                radius: 4
                color: root.dark ? "#1b1b1b" : "#ffffff"
                border.width: 1
                border.color: root.dark ? "#353535" : "#d8d8d8"

                Text {
                    x: 8
                    y: 6
                    text: modelData.name || ""
                    color: root.dark ? "#e0e0e0" : "#222222"
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    renderType: Text.NativeRendering
                }
            }
        }
    }
}
