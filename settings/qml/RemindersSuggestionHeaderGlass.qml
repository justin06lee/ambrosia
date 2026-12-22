import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: RemindersUICore.framework
// TTRMSuggestionTableHeaderView_glass.nib (323x24).
// Compact 24pt Liquid Glass suggestion table section header with 10pt secondary ink.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string sectionTitle: matchNib ? "Label" : "Suggestions"

    implicitWidth: 323
    implicitHeight: 24

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color secondaryInk: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 0
        y: 5.5
        width: root.width
        height: 13
        text: root.sectionTitle
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 10
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
