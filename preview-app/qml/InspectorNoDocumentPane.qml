import QtQuick
import Ambrosia

// Preview Inspector No Document empty pane, pixel-matched to macOS 26
// Preview's PVInspectorNoDocument.nib (320×80 pt).
Rectangle {
    id: root

    implicitWidth: 320
    implicitHeight: 80
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 0; y: 0; width: root.width; height: 14
        text: "No document"
        color: Theme.dark ? "#e8e8e8" : "#1c1c1c"
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
