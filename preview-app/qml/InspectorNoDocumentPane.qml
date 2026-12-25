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
        x: -0.5; y: 0; width: root.width; height: 14
        text: "No document"
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
