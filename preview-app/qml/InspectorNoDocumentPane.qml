import QtQuick
import Ambrosia

// Preview Inspector No Document empty pane, pixel-matched to macOS 27.3
// Preview's PVInspectorNoDocument.nib (320×80 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark

    implicitWidth: 320
    implicitHeight: 80
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 0; y: 0; width: root.width; height: 14
        text: "No document"
        color: root.dark ? "#e5e5e5" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
