import QtQuick
import Ambrosia

// Safari Reading List Empty Placeholder pane (ReadingListPlaceholderView, 364x158).
// Pixel-matched against macOS 26 Safari.framework (ReadingListPlaceholderView.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 364
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark

    readonly property color mutedText: dark ? "#808080" : "#878787"

    Text {
        x: 103.5
        y: 20
        width: 157.5
        horizontalAlignment: Text.AlignHCenter
        text: "No Reading List Items"
        font.family: Theme.uiFont
        font.pixelSize: 15
        color: root.mutedText
    }

    Text {
        x: 77.5
        y: 55
        width: 209
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: "Reading List helps you save\nwebpages and links for you to read\nlater, even when you are not\nconnected to the internet."
        font.family: Theme.uiFont
        font.pixelSize: 12
        color: root.mutedText
    }
}
