import QtQuick
import Ambrosia

// QuickTime Player Open Image Sequence Preparing Video sheet (MGOpenImageSequenceViewController-view-390x150, 390x150).
// Pixel-matched against macOS 27.3 QuickTime Player.app (MGOpenImageSequenceViewController.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 390
    implicitHeight: 150
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string statusText: "Preparing video..."

    readonly property color labelText: "#ffffff"

    Text {
        x: 133.5; y: 88; width: 123.5
        horizontalAlignment: Text.AlignHCenter
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        color: root.labelText
    }
}
