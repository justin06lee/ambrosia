import QtQuick
import Ambrosia

// Notes inline #tag / @mention autocomplete suggestion row, pixel-matched to
// macOS 26 Notes' ICAutoCompleteSuggestionsTableCellView.nib (452×74 pt).
Rectangle {
    id: root

    implicitWidth: 452
    implicitHeight: 74
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string primaryText: "Do not localize"
    property string secondaryText: "Do not localize"

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"

    Text {
        x: 0; y: 29; width: 200; height: 16
        text: root.primaryText
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: root.width - 200; y: 29; width: 200; height: 16
        text: root.secondaryText
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideLeft
    }
}
