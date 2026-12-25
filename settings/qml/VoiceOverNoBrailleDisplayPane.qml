import QtQuick
import Ambrosia

// macOS 27.3 VoiceOver Utility — Braille > Displays empty state (296×265)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string headingText: qsTr("No display detected.")
    property string messageText: qsTr("Attach a USB braille display or click Add\n(+) to set up a Bluetooth braille display.")

    implicitWidth: 296
    implicitHeight: 265
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    Text {
        x: 0
        y: 95
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.headingText
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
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
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 11 })
        renderType: Text.NativeRendering
    }
}
