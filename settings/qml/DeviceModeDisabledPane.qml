import QtQuick
import Ambrosia

// macOS 27.3 Device Mode Disabled Pane — pixel-matched to DeviceModeDisabledViewController.nib (480×272 pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string message: "This device is open in another window."

    width: 480
    height: 272
    implicitWidth: 480
    implicitHeight: 272
    color: dark ? "#242222" : "#ffffff"

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 128
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#fbfbfb" : "#050505"
    }
}
