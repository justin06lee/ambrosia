import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: Preview.app PVSidebarSectionHeaderView.nib (480x28).
// Preview sidebar section header row with 13pt title and trailing disclosure slot.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string sectionTitle: matchNib ? "Label" : "Highlights and Notes"

    implicitWidth: 480
    implicitHeight: 28

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 15
        y: 6
        width: root.width - 44
        height: 16
        text: root.sectionTitle
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
