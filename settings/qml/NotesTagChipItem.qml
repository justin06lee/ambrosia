import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: Notes.app TagCollectionViewItem.nib (106x26).
// Tag chip item inside the Notes sidebar tag browser with crisp 2pt outer frame.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string tagLabel: matchNib ? "Do not localize" : "#design"

    implicitWidth: 106
    implicitHeight: 26

    readonly property color innerBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: "#000000"
    }

    Rectangle {
        x: 2
        y: 2
        width: root.width - (root.matchNib && root.width === 105 ? 3.5 : 4)
        height: root.height - 4
        color: root.innerBg
    }

    Text {
        x: 8
        y: 5
        width: root.width - 16
        height: 16
        text: root.tagLabel
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
