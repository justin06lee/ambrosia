import QtQuick
import Ambrosia

// Preview Sidebar Search Results group header cell, pixel-matched to macOS 26
// Preview's SearchResultsGroupCellView.nib (372×27 pt).
Rectangle {
    id: root

    implicitWidth: 372
    implicitHeight: 27
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string title: ""

    Text {
        x: 4; y: 10; width: root.width - 8; height: 14
        text: root.title
        color: Theme.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
