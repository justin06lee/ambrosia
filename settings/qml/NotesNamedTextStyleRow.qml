import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: Notes.app ICMTextStylesNamedStyleCollectionViewItem.nib (480x16).
// Text styles palette list row showing a leading selection marker and named style title.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string markerGlyph: "-"
    property string styleTitle: matchNib ? "Do not localize" : "Title"

    implicitWidth: 480
    implicitHeight: 16

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 7
        y: 0
        width: 14
        height: 16
        text: root.markerGlyph
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 26
        y: 0
        width: root.width - 28
        height: 16
        text: root.styleTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
