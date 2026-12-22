import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: Notes.app ICMInlinePopupButton.nib (92x17).
// Compact inline 11pt popup trigger button used in Notes Smart Folder filter rules.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string labelText: matchNib ? "Do not localize" : "Any Selected"

    implicitWidth: 92
    implicitHeight: 17

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 7
        y: 1
        width: root.width - 14
        height: 14
        text: root.labelText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
