import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Inspector -> Not Applicable empty placeholder pane
// (TTInspector.nib, 299x293).
Item {
    id: root
    implicitWidth: 299
    implicitHeight: 293

    property bool dark: Theme.dark
    property string message: "Not Applicable"

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textMuted: dark ? "#828282" : "#8c8c8c"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0; y: 135.5; width: parent.width; height: 21
        text: root.message
        color: root.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 18 })
    }
}
