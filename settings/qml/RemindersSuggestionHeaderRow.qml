import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: RemindersUICore.framework
// TTRMSuggestionTableHeaderView.nib (323x98).
// Vertically centered suggestion table section header with 11pt muted tertiary ink.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string sectionTitle: matchNib ? "Label" : "Recent Locations"

    implicitWidth: 323
    implicitHeight: 98

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color tertiaryInk: dark ? "#828181" : "#8c8c8c"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 0
        y: 42
        width: root.width
        height: 14
        text: root.sectionTitle
        color: root.tertiaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
