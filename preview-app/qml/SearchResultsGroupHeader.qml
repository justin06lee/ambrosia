import QtQuick
import Ambrosia

// Preview Sidebar Search Results group header cell, pixel-matched to macOS 27.3
// Preview's SearchResultsGroupCellView.nib (113×27 / 372×27 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 372
    implicitHeight: 27
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string title: ""

    Text {
        x: 6; y: 10; width: root.width - 10; height: 15
        text: root.title
        color: root.dark ? "#e5e5e5" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
