import QtQuick
import Ambrosia

// Grapher 2D Cursor Coordinates readout pane, pixel-matched to macOS 27.3
// Grapher Info.nib (184×145 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 184
    implicitHeight: 145
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string cartX: "-12345.67890e123"
    property string cartY: "-12345.67890e123"
    property string polarR: "-12345.67890e123"
    property string polarTheta: "-12345.67890e123"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"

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
