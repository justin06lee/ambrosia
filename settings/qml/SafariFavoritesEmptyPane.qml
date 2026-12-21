import QtQuick
import Ambrosia

// Safari Start Page Empty Favorites Folder pane (StartPageEmptyFolderItem, 480x158).
// Pixel-matched against macOS 27.3 Safari.framework (StartPageEmptyFolderItem.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 158
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string message: "No Favorites"

    readonly property color mutedText: dark ? "#828282" : "#8c8c8c"

    Text {
        x: 182.5
        y: 68.5
        width: 115.5
        horizontalAlignment: Text.AlignHCenter
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 18
        font.weight: Font.Bold
        color: root.mutedText
    }
}
