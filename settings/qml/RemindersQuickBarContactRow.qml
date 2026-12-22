import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: RemindersUICore.framework
// TTRMQuickBarContactSuggestionTableCellView_glass.nib (313x24).
// Compact 24pt Quick Bar contact suggestion row with 20pt leading avatar slot.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string contactName: matchNib ? "TITLE" : "Alex Morgan"

    implicitWidth: 313
    implicitHeight: 24

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 26
        y: 4.5
        width: root.width - 28
        height: 15
        text: root.contactName
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
