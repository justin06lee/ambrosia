import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: Notes.app TagSelectionDetailHeaderCellView.nib (480x21).
// Tag selection detail header row displaying a 10pt secondary heading flush top-left.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string headerText: matchNib ? "Do not localize" : "Selected Tags"

    implicitWidth: 480
    implicitHeight: 21

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color secondaryInk: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 0
        y: 0
        width: root.width
        height: 13
        text: root.headerText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 10
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
