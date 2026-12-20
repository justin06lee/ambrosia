import QtQuick
import Ambrosia

// Grapher 3D Cursor Coordinates readout pane, pixel-matched to macOS 27.3
// Grapher Info.nib (184×300 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 184
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string cartX: "-12345.67890e123"
    property string cartY: "-12345.67890e123"
    property string cartZ: "-12345.67890e123"
    property string cylR: "-12345.67890e123"
    property string cylTheta: "-12345.67890e123"
    property string cylZ: "-12345.67890e123"
    property string sphR: "-12345.67890e123"
    property string sphTheta: "-12345.67890e123"
    property string sphPhi: "-12345.67890e123"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"

    // Cartesian section
    Text { x: 8; y: 8; height: 14; text: "Cartesian:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 27; width: 102; height: 14; text: root.cartX; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 51; width: 102; height: 14; text: root.cartY; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 75; width: 102; height: 14; text: root.cartZ; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 8; y: 101.5; width: 168; height: 1; color: root.sepColor }

    // Cylindrical section
    Text { x: 8; y: 111; height: 14; text: "Cylindrical:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 130; width: 102; height: 14; text: root.cylR; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 154; width: 102; height: 14; text: root.cylTheta; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 178; width: 102; height: 14; text: root.cylZ; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 8; y: 204.5; width: 168; height: 1; color: root.sepColor }

    // Spherical section
    Text { x: 8; y: 214; height: 14; text: "Spherical:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 233; width: 102; height: 14; text: root.sphR; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 257; width: 102; height: 14; text: root.sphTheta; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 75.5; y: 281; width: 102; height: 14; text: root.sphPhi; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
}
