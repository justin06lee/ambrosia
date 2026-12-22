import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: Notes.app LearnMoreSmartFoldersFilterItem.nib (159x50).
// Smart Folder overview filter item pairing a leading 50pt icon slot with a 13pt title.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string filterTitle: matchNib ? "Do not localize" : "Tags"

    implicitWidth: 159
    implicitHeight: 50

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 61.5
        y: 17
        width: root.width - 66
        height: 16
        text: root.filterTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
