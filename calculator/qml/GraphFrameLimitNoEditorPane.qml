import QtQuick
import Ambrosia

// macOS 27.3 Grapher.app Frame Limits -> No Editor placeholder bar
// (FrameLimits.nib, 385x37).
Item {
    id: root
    implicitWidth: 385
    implicitHeight: 37

    property bool dark: Theme.dark
    property string message: "No Editor"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textMuted: dark ? "#828282" : "#8c8c8c"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0; y: 10; width: parent.width; height: 17
        text: root.message
        color: root.textMuted
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
