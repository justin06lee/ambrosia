import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: SpotlightUIInternal.framework
// ItemWithSubItemsPreviewView+Legacy.nib (351x379).
// Spotlight preview card header pairing a 64pt leading icon slot with 20pt title and 12pt subtitle.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string itemTitle: matchNib ? "Name" : "Applications"
    property string itemSubtitle: matchNib ? "sw vers" : "24 items"

    implicitWidth: 351
    implicitHeight: 379

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color titleInk: dark ? "#d2d2d2" : "#404040"
    readonly property color subInk: dark ? "#8d8c8c" : "#8c8c8c"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 104
        y: 31.5
        width: root.width - 124
        height: 24
        text: root.itemTitle
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 20
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 104
        y: 57.5
        width: root.width - 124
        height: 15
        text: root.itemSubtitle
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
