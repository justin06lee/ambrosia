import QtQuick
import Ambrosia

// Mail Message List Searching overlay pane, pixel-matched to macOS 27.3
// Mail's MessageListSectionViews.nib (400×105 pt).
Rectangle {
    id: root

    implicitWidth: 400
    implicitHeight: 105
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string message: "Searching..."

    Text {
        x: 0; y: 44.5; width: root.width; height: 16
        text: root.message
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
