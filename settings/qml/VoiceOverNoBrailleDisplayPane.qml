import QtQuick
import Ambrosia

// macOS 26 VoiceOver Utility — Braille > Displays empty state (296×265)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property string headingText: qsTr("No display detected.")
    property string messageText: qsTr("Attach a USB braille display or click Add\n(+) to set up a Bluetooth braille display.")

    implicitWidth: 296
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#ffffff"

    Text {
        x: 0
        y: 95
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.headingText
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 119
        width: parent.width - 40
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: root.messageText
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }
}
