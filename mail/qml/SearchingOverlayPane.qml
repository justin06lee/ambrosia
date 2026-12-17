import QtQuick
import Ambrosia

// Mail Message List Searching overlay pane, pixel-matched to macOS 26
// Mail's MessageListSectionViews.nib (400×105 pt).
Rectangle {
    id: root

    implicitWidth: 400
    implicitHeight: 105
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: "Searching..."

    Text {
        x: 0; y: 44.5; width: root.width; height: 16
        text: root.message
        color: Theme.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
