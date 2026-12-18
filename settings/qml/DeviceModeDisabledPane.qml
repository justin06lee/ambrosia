import QtQuick
import Ambrosia

// macOS 26 Device Mode Disabled Pane — pixel-matched to DeviceModeDisabledViewController-view-480x272 (480x272pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string message: "This device is open in another window."

    width: 480
    height: 272
    implicitWidth: 480
    implicitHeight: 272
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 129
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#ffffff" : "#000000"
    }
}
