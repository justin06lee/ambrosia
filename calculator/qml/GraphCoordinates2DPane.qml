import QtQuick
import Ambrosia

// Grapher 2D Cursor Coordinates readout pane, pixel-matched to macOS 26
// Grapher Info.nib (184×145 pt).
Rectangle {
    id: root

    implicitWidth: 184
    implicitHeight: 145
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string cartX: "-12345.67890e123"
    property string cartY: "-12345.67890e123"
    property string polarR: "-12345.67890e123"
    property string polarTheta: "-12345.67890e123"

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color sepColor: Theme.dark ? "#393939" : "#dddddd"

    // Cartesian section
    Text { x: 8; y: 4; height: 14; text: "Cartesian:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 23; width: 102; height: 14; text: root.cartX; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 47; width: 102; height: 14; text: root.cartY; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 8; y: 73.5; width: 168; height: 1; color: root.sepColor }

    // Polar section
    Text { x: 8; y: 83; height: 14; text: "Polar:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 102; width: 102; height: 14; text: root.polarR; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 126; width: 102; height: 14; text: root.polarTheta; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
}
